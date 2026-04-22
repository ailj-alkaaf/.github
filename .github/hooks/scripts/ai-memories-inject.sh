#!/bin/bash
# ai-memories-inject.sh
# SessionStart + PreCompact: inject active memories as systemMessage context
set -euo pipefail

MEMORY_FILE=".github/memory/memories.md"

if [ ! -f "$MEMORY_FILE" ]; then
  exit 0
fi

python3 << 'PYEOF'
import sys, re, json

path = ".github/memory/memories.md"
try:
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
except Exception:
    sys.exit(0)

# Split on section dividers, keep entries with MEMORY-ID that are NOT deprecated
sections = re.split(r'\n---\n', content)
active = []
for s in sections:
    stripped = s.strip()
    if '## MEMORY-ID-' in stripped and '[DEPRECATED]' not in stripped:
        active.append(stripped)

if not active:
    sys.exit(0)

memories_text = '\n\n---\n\n'.join(active)
msg = (
    "## 🧠 Memory Aktif\n\n"
    "Notulen dan keputusan dari sesi sebelumnya. Jadikan referensi dalam setiap langkah.\n\n"
    + memories_text
)
print(json.dumps({"systemMessage": msg}))
PYEOF
