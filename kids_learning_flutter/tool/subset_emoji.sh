#!/usr/bin/env bash
# Rebuilds assets/fonts/KidsEmoji.ttf: a small subset of Noto Color Emoji
# (SIL OFL) containing only the emoji used in lib/. Used on web so pictures
# render identically offline. Run after adding new emoji to the content files.
#
#   pip install fonttools brotli
#   tool/subset_emoji.sh /path/to/NotoColorEmoji.ttf
#
# Source font: https://github.com/google/fonts/tree/main/ofl/notocoloremoji
set -euo pipefail
SRC="${1:?usage: tool/subset_emoji.sh NotoColorEmoji.ttf}"
cd "$(dirname "$0")/.."
UNICODES=$(python3 - <<'PY'
import re, pathlib
text = "".join(p.read_text(encoding="utf-8") for p in pathlib.Path("lib").rglob("*.dart"))
pat = re.compile("[\u2190-\u2bff\u2600-\u27bf\U0001F000-\U0001FAFF\u20e3\ufe0f\u200d]")
cps = sorted({ord(c) for c in pat.findall(text)} | {0x20e3, 0xfe0f, 0x200d} | set(range(0x30, 0x3a)))
print(",".join(f"U+{c:04X}" for c in cps))
PY
)
python3 -m fontTools.subset "$SRC" --unicodes="$UNICODES" --layout-features='*' --drop-tables+=SVG \
  --output-file=assets/fonts/KidsEmoji.ttf
ls -l assets/fonts/KidsEmoji.ttf
