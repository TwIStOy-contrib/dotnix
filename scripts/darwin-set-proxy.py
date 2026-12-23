"""
Set proxy for nix-daemon to speed up downloads
You can safely ignore this file if you don't need a proxy.

https://github.com/NixOS/nix/issues/1472#issuecomment-1532955973
"""

import os
import plistlib
import shlex
import subprocess
from pathlib import Path


NIX_DAEMON_PLIST = Path("/Library/LaunchDaemons/org.nixos.nix-daemon.plist")
NIX_DAEMON_NAME = "org.nixos.nix-daemon"
HTTP_PROXY = "http://127.0.0.1:7897"

pl = plistlib.loads(NIX_DAEMON_PLIST.read_bytes())

pl["EnvironmentVariables"]["http_proxy"] = HTTP_PROXY
pl["EnvironmentVariables"]["https_proxy"] = HTTP_PROXY

os.chmod(NIX_DAEMON_PLIST, 0o644)
NIX_DAEMON_PLIST.write_bytes(plistlib.dumps(pl))
os.chmod(NIX_DAEMON_PLIST, 0o444)

for cmd in (
    f"launchctl unload {NIX_DAEMON_PLIST}",
    f"launchctl load {NIX_DAEMON_PLIST}",
):
    print(cmd)
    subprocess.run(shlex.split(cmd), capture_output=False)
