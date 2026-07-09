#!/usr/bin/env python3
"""Headless helper to invoke Love2D lua modules (when love is available)."""
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOVE = os.environ.get("LOVE_BIN", "")
if not LOVE:
    for candidate in ["love", "/Applications/love.app/Contents/MacOS/love"]:
        if os.path.isfile(candidate) or subprocess.run(
            ["which", candidate.split("/")[-1]], capture_output=True
        ).returncode == 0:
            LOVE = candidate if "/" in candidate else "love"
            break

ACTION = sys.argv[1] if len(sys.argv) > 1 else "help"

if ACTION == "generate_sprites":
    lua = f'''
package.path = package.path .. ";{ROOT}/?.lua;{ROOT}/?/init.lua"
if not love then
  love = {{}}
  love.filesystem = {{
    write = function(p, d) local f=io.open("{ROOT}/"..p,"wb"); f:write(d); f:close() end,
    getInfo = function(p) local f=io.open("{ROOT}/"..p); if f then f:close(); return {{}} end end,
    newFile = function() return {{}} end,
  }}
  love.image = {{
    newImageData = function(w,h) return {{
      getWidth=function() return w end, getHeight=function() return h end,
      setPixel=function() end, getPixel=function() return 0,0,0,0 end,
      paste=function() end, encode=function() return "" end,
    }} end,
  }}
  love.graphics = {{ newImage=function() return {{}} end }}
end
local G = require("tools.generate_sprites")
G.generateAll()
print("done")
'''
    # Love2D required for real generation — fall back message
    if not LOVE:
        print("love not installed; use: love . then press G in sprite viewer", file=sys.stderr)
        sys.exit(1)
    subprocess.run([LOVE, str(ROOT), "sprite_viewer"], check=False)
