#!/usr/bin/env python3
import json
import os
import re
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
BASELINE_PATH = os.path.join(ROOT, "scripts", "comment-ratchet.baseline.json")
HASH_NAMES = ("justfile", ".envrc", ".gitignore", "gitignore", "git-local-diff", "yabairc")
HEREDOC = re.compile(r"<<-?\s*(['\"]?)([A-Za-z_]\w*)\1")
LUA_LONG = re.compile(r"\[(=*)\[")


def is_scannable(rel):
    return (
        rel.endswith((".nix", ".lua", ".sh", ".py", ".yml", ".yaml"))
        or os.path.basename(rel) in HASH_NAMES
    )


EXCLUDED_PREFIXES = ("templates/", "shells/")
GENERATED_NAME = "hardware-configuration.nix"
TEMPLATE_PREFIX = ".vim-template:"


def is_excluded(rel):
    name = os.path.basename(rel)
    return (
        rel.startswith(EXCLUDED_PREFIXES)
        or name == GENERATED_NAME
        or name.startswith(TEMPLATE_PREFIX)
    )


def scan_nix(src):
    n = len(src)
    found = []
    stack = [["code", 0]]
    i = 0
    while i < n:
        mode = stack[-1][0]
        c = src[i]
        if mode == "code":
            if c == "#":
                j = src.find("\n", i)
                j = n if j < 0 else j
                found.append((i, j))
                i = j
                continue
            if c == "/" and src.startswith("/*", i):
                depth = 1
                j = i + 2
                while j < n and depth > 0:
                    if src.startswith("/*", j):
                        depth += 1
                        j += 2
                    elif src.startswith("*/", j):
                        depth -= 1
                        j += 2
                    else:
                        j += 1
                found.append((i, j))
                i = j
                continue
            if c == '"':
                stack.append(["dq", 0])
                i += 1
                continue
            if c == "'" and src.startswith("''", i):
                stack.append(["ind", 0])
                i += 2
                continue
            if c == "$" and src.startswith("${", i):
                stack.append(["code", 0])
                i += 2
                continue
            if c == "{":
                stack[-1][1] += 1
            elif c == "}" and len(stack) > 1:
                if stack[-1][1] == 0:
                    stack.pop()
                else:
                    stack[-1][1] -= 1
            i += 1
            continue
        if mode == "dq":
            if c == "\\":
                i += 2
                continue
            if c == '"':
                stack.pop()
                i += 1
                continue
            if c == "$" and src.startswith("${", i):
                stack.append(["code", 0])
                i += 2
                continue
            i += 1
            continue
        if src.startswith("''", i):
            nxt = src[i + 2 : i + 3]
            if nxt in ("$", "'"):
                i += 3
                continue
            if nxt == "\\":
                i += 4
                continue
            stack.pop()
            i += 2
            continue
        if c == "\\" and src.startswith("\\''", i):
            i += 3
            continue
        if c == "$" and src.startswith("${", i):
            stack.append(["code", 0])
            i += 2
            continue
        i += 1
    return found


BLOCK_SCALAR = re.compile(r"^\s*(?:[^#\s][^:]*?)\s*:\s*[|>][-+0-9]*\s*(?:#.*)?$")


def scan_yaml(src):
    n = len(src)
    found = []
    lines = src.split("\n")
    offset = 0
    scalar_indent = None
    for line in lines:
        if scalar_indent is not None:
            if line.strip() == "" or len(line) - len(line.lstrip(" ")) >= scalar_indent:
                offset += len(line) + 1
                continue
            scalar_indent = None
        stripped = line.lstrip(" ")
        indent = len(line) - len(stripped)
        if stripped.startswith("#"):
            found.append((offset, offset + len(line)))
            offset += len(line) + 1
            continue
        quote = ""
        k = 0
        while k < len(line):
            c = line[k]
            if quote:
                if c == quote and line[k - 1] != "\\":
                    if quote == "'" and line[k + 1 : k + 2] == "'":
                        k += 1
                    else:
                        quote = ""
            elif c in "'\"":
                quote = c
            elif c == "#" and k > 0 and line[k - 1] in " \t":
                found.append((offset + k, offset + len(line)))
                break
            k += 1
        if BLOCK_SCALAR.match(line) and " #" not in line:
            scalar_indent = indent + 1
        offset += len(line) + 1
    return found


def scan_hash(src):
    found = []
    offset = 0
    heredoc = None
    for li, line in enumerate(src.split("\n")):
        start = offset
        if heredoc is not None:
            if line.strip() == heredoc:
                heredoc = None
            offset += len(line) + 1
            continue
        if li == 0 and line.startswith("#!"):
            offset += len(line) + 1
            continue
        match = HEREDOC.search(line)
        quote = ""
        comment = -1
        k = 0
        while k < len(line):
            c = line[k]
            if quote:
                if c == "\\" and quote == '"':
                    k += 1
                elif c == quote:
                    quote = ""
            elif c in "'\"":
                quote = c
            elif c == "#":
                prev = "" if k == 0 else line[k - 1]
                if k == 0 or prev in "\t ;|&(":
                    comment = k
                    break
            k += 1
        if comment >= 0:
            found.append((start + comment, start + len(line)))
        elif match:
            heredoc = match.group(2)
        offset += len(line) + 1
    return found


def scan_lua(src):
    n = len(src)
    found = []
    i = 0
    while i < n:
        c = src[i]
        long = LUA_LONG.match(src, i)
        if src.startswith("--", i):
            opener = LUA_LONG.match(src, i + 2)
            if opener and opener.start() == i + 2:
                close = "]" + opener.group(1) + "]"
                j = src.find(close, opener.end())
                j = n if j < 0 else j + len(close)
                found.append((i, j))
                i = j
                continue
            j = src.find("\n", i)
            j = n if j < 0 else j
            found.append((i, j))
            i = j
            continue
        if i == 0 and src.startswith("#!", i):
            i = src.find("\n") if "\n" in src else n
            continue
        if c in "'\"":
            quote = c
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == quote or src[i] == "\n":
                    i += 1
                    break
                i += 1
            continue
        if long and long.start() == i:
            close = "]" + long.group(1) + "]"
            j = src.find(close, long.end())
            j = n if j < 0 else j + len(close)
            i = max(j, i + 2)
            continue
        i += 1
    return found


def collect(root):
    listing = subprocess.run(
        ["git", "ls-files", "-z"], cwd=root, check=True, capture_output=True
    ).stdout.decode("utf-8")
    comments = []
    for rel in sorted(p for p in listing.split("\0") if p):
        if is_excluded(rel) or not is_scannable(rel):
            continue
        path = os.path.join(root, rel)
        if not os.path.isfile(path):
            continue
        src = open(path, encoding="utf-8").read()
        if rel.endswith(".nix"):
            spans = scan_nix(src)
        elif rel.endswith(".lua"):
            spans = scan_lua(src)
        elif rel.endswith((".yml", ".yaml")):
            spans = scan_yaml(src)
        else:
            spans = scan_hash(src)
        for start, end in spans:
            line = src.count("\n", 0, start) + 1
            end_line = src.count("\n", 0, max(start, end - 1)) + 1
            comments.append(
                {"file": rel, "start": start, "end": end, "line": line, "endLine": end_line}
            )
    return comments


def line_counts(comments):
    counts = {}
    lines_by_file = {}
    for comment in comments:
        lines = lines_by_file.setdefault(comment["file"], set())
        for line in range(comment["line"], comment["endLine"] + 1):
            lines.add(line)
    for rel, lines in sorted(lines_by_file.items()):
        counts[rel] = len(lines)
    return counts


def findings(counts, baseline):
    found = []
    for rel, count in counts.items():
        allowed = baseline.get(rel, 0)
        if count > allowed:
            found.append({"file": rel, "kind": "excess", "count": count, "allowed": allowed})
    for rel, allowed in baseline.items():
        count = counts.get(rel, 0)
        if count < allowed:
            found.append({"file": rel, "kind": "stale", "count": count, "allowed": allowed})
    return found


def read_baseline():
    try:
        with open(BASELINE_PATH, encoding="utf-8") as handle:
            return json.load(handle)
    except (OSError, ValueError):
        return {}


def report(problem, comments):
    if problem["kind"] == "excess":
        lines = ", ".join(
            f"line {comment['line']}" for comment in comments if comment["file"] == problem["file"]
        )
        return (
            f"{problem['file']}: {problem['count']} comment line(s), {problem['allowed']}"
            f" allowed by scripts/comment-ratchet.baseline.json: {lines}."
            " Delete the comments; comments are banned."
        )
    return (
        f"{problem['file']}: baseline allows {problem['allowed']} comment line(s) but only"
        f" {problem['count']} remain. Run `python3 scripts/comment-ratchet.py --update-baseline`"
        " to lower it."
    )


def main():
    args = sys.argv[1:]
    comments = collect(ROOT)
    if "--update-baseline" in args:
        counts = line_counts(comments)
        with open(BASELINE_PATH, "w", encoding="utf-8") as handle:
            handle.write(json.dumps(counts, indent=2) + "\n")
        print(f"Wrote {BASELINE_PATH} with {len(counts)} file(s).")
    elif "--list" in args:
        for comment in comments:
            print(f"{comment['file']}:{comment['line']} [{comment['endLine']}]")
    else:
        problems = findings(line_counts(comments), read_baseline())
        for problem in problems:
            print(report(problem, comments), file=sys.stderr)
        if problems:
            sys.exit(1)
        print("comment-ratchet: no findings")


if __name__ == "__main__":
    main()
