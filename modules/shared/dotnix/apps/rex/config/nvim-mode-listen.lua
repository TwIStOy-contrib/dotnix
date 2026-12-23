local home = os.getenv("HOME")
local hs_bin = os.getenv("HS_BIN") or "hs"
local server = (rex.args or {}).server or "local"
local RECORD_ID = "nvim/mode"

local known = {}
local focused = nil

local INIT = "rexNvim=rexNvim or {blocks={},last={},sessions={}};"
  .. "local r=rexNvim;r.sessions=r.sessions or {};"
  .. "if rexNvimOnMode==nil then "
  .. "pcall(dofile,'" .. home .. "/.hammerspoon/rex-nvim-im.lua') end"

local function safe(v)
  return type(v) == "string" and v:match("^[%w:._+-]+$") ~= nil
end

local function hs_eval(expr)
  local r, err = rex.exec({ hs_bin, "-c", expr }, { timeout = 10 })
  if r == nil then
    rex.log("hs exec failed: " .. tostring(err))
    return false
  end
  if not r.ok then
    rex.log(string.format("hs rc=%d %s", r.code or -1,
      tostring(r.stderr):gsub("%s+$", "")))
    return false
  end
  return true
end

local function push(block, session, rec)
  local mode, state, ts = rec.msg, rec.state, rec.updated_at
  local pid = (rec.owner or {}).pid
  if not (safe(mode) and safe(state) and safe(ts) and safe(block)
          and safe(session)) or type(pid) ~= "number" then
    rex.log("skip record with unsafe fields: " .. block
      .. " mode=" .. tostring(mode))
    return
  end
  local entry = string.format(
    "{mode='%s',state='%s',updated_at='%s',pid=%d,session='%s',server='%s'}",
    mode, state, ts, pid, session, server)
  local ok = hs_eval(string.format(
    INIT .. ";" ..
    "r.blocks['%s']=%s;" ..
    "r.last={block='%s',mode='%s',state='%s',updated_at='%s'};" ..
    "if rexNvimOnMode then pcall(rexNvimOnMode,'%s','%s') end",
    block, entry, block, mode, state, ts, block, mode))
  if ok then
    known[block] = true
    rex.log(string.format("%s %s mode=%s", server, block, mode))
  end
end

local function drop(block)
  if not safe(block) then return end
  local ok = hs_eval(string.format(
    INIT .. ";" ..
    "rexNvim.blocks['%s']=nil;" ..
    "if rexNvim.last and rexNvim.last.block=='%s' then rexNvim.last={} end;" ..
    "if rexNvimOnGone then pcall(rexNvimOnGone,'%s') end",
    block, block, block))
  if ok then
    known[block] = nil
    rex.log(string.format("%s %s removed", server, block))
  end
end

local function now()
  return os.date("!%Y-%m-%dT%H:%M:%SZ")
end

local function push_focus(block, session)
  local ok = hs_eval(string.format(
    INIT .. ";" ..
    "r.focused='%s';" ..
    "r.sessions['%s']={focused_block='%s',updated_at='%s'};" ..
    "if rexNvimOnFocus then pcall(rexNvimOnFocus,'%s') end",
    block, session, block, now(), block))
  if ok then
    focused = block
    rex.log(string.format("%s focus=%s", server, block))
  end
end

local function recompute_focus(sid, view)
  view = view or rex.session.view{ session_id = sid }
  if view == nil then return end
  local block
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == view.active_window_id then
      block = w.focused_block_id
      break
    end
  end
  if block ~= nil and block ~= focused and safe(block) and safe(sid) then
    push_focus(block, sid)
  end
end

local function reconcile()
  local l = rex.call("session.list")
  local count = 0
  local sessions = (l or {}).sessions or {}
  if sessions[1] ~= nil then
    local _, err = rex.session.attach{session_id = sessions[1].session_id}
    if err ~= nil then
      rex.log("attach for reconcile: " .. tostring(err))
    end
  end
  for _, s in ipairs(sessions) do
    local sid = s.session_id
    local v = rex.session.view{ session_id = sid }
    if v ~= nil then
      recompute_focus(sid, v)
      for _, w in ipairs(v.windows or {}) do
        for _, ly in ipairs(w.layers or {}) do
          for _, b in ipairs(ly.blocks or {}) do
            local ps = rex.block.call("com.superlogical.terminal",
              "program_status",
              { block_id = b.block_id, session_id = sid })
            for _, rec in ipairs((ps or {}).records or {}) do
              if rec.id == RECORD_ID then
                push(b.block_id, sid, rec)
                count = count + 1
              end
            end
          end
        end
      end
    end
  end
  rex.log(string.format("reconcile: %d live nvim record(s)", count))
end

rex.on("terminal.program_status_changed", function(ctx, ev)
  if ev.id ~= RECORD_ID then return end
  if ev.state == "clear" then
    drop(ctx.block_id)
  else
    push(ctx.block_id, ctx.session_id, ev.record or {})
  end
end)

rex.on("terminal.program_status_removed", function(ctx, ev)
  for _, id in ipairs(ev.ids or {}) do
    if id == RECORD_ID then drop(ctx.block_id) return end
  end
end)

rex.on("block_closed", function(ctx, ev)
  local block = ev.block_id or ctx.block_id
  if known[block] then drop(block) end
  if block == focused then recompute_focus(ctx.session_id) end
end)

rex.on("active_window_changed", function(ctx, _)
  recompute_focus(ctx.session_id)
end)

rex.on("session_view_changed", function(ctx, _)
  recompute_focus(ctx.session_id)
end)

local tries = 0
while not hs_eval("rexNvim=rexNvim or {blocks={},last={},sessions={}}")
  and tries < 5 do
  tries = tries + 1
  rex.sleep(1)
end
if tries >= 5 then
  rex.log("hs channel unavailable after retries; proceeding anyway")
end

reconcile()
rex.log("hs channel: "
  .. (hs_eval("rexNvim=rexNvim or {blocks={},last={},sessions={}}")
    and "ok" or "FAILED"))
