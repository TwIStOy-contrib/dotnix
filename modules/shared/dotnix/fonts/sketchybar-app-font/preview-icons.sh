#!/usr/bin/env python3
import os
import sys

USAGE = """\
Usage: preview-icons.sh
       START=100000 END=10026F preview-icons.sh

Print every sketchybar-app-font PUA glyph from START to END (hex, inclusive)."""

if "-h" in sys.argv or "--help" in sys.argv:
    print(USAGE)
    sys.exit(0)

start = int(os.environ.get("START", "100000"), 16)
end = int(os.environ.get("END", "10026F"), 16)
if end < start:
    sys.exit("START must be <= END")

count = end - start + 1
print(f"PUA range: U+{start:05X} .. U+{end:05X}")
print(f"codepoints: {count}")
print()
print(f"{'codepoint':<12} glyph")
print("-" * 30)
out = sys.stdout
for cp in range(start, end + 1):
    out.write(f"U+{cp:05X}      {chr(cp)} \n")
