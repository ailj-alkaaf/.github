#!/bin/bash
# ai-memories-stop.sh
# Stop event: remind agent to write notulen before session ends
set -euo pipefail

MEMORY_FILE=".github/memory/memories.md"

# Find the next MEMORY-ID number
if [ -f "$MEMORY_FILE" ]; then
  LAST_ID=$(grep -oE 'MEMORY-ID-[0-9]+' "$MEMORY_FILE" | grep -oE '[0-9]+$' | sort -n | tail -1)
  NEXT_ID=$(printf "%03d" $(( ${LAST_ID:-0} + 1 )))
else
  NEXT_ID="001"
fi

NOW=$(date '+%Y-%m-%d %H:%M %Z')

python3 << PYEOF
import json

next_id = "MEMORY-ID-${NEXT_ID}"
now = "${NOW}"
msg = (
    "## ✍️ Notulen Wajib Sebelum Selesai\n\n"
    "Sebelum mengakhiri sesi ini, tulis ringkasan poin penting ke \`.github/memory/memories.md\`.\n\n"
    "Catat jika ada:\n"
    "- Keputusan baru yang diambil\n"
    "- Perubahan pada agent, hook, instruction, atau konfigurasi\n"
    "- Constraint atau konvensi baru yang ditetapkan\n"
    "- Konteks penting yang dibutuhkan sesi berikutnya\n\n"
    f"ID memory berikutnya: **{next_id}** | Timestamp: `{now}`\n\n"
    "Format entry:\n"
    "```\n"
    f"## {next_id} | [KATEGORI] Judul Singkat\n"
    f"**Created**: {now}  \n"
    "**Status**: ACTIVE  \n"
    "**Agent**: [nama agent atau 'general']\n\n"
    "- Poin 1\n"
    "- Poin 2\n"
    "```\n\n"
    "Gunakan format standar di \`.github/memory/memories.md\`. "
    "Jika tidak ada yang perlu dicatat, tulis konfirmasi singkat di chat."
)
print(json.dumps({"systemMessage": msg}))
PYEOF
