---
name: value-mapping
description: "Gunakan saat perlu menghubungkan fitur ke outcome bisnis, menentukan fitur mana yang core vs opsional, atau menghindari over-engineering. Trigger: prioritas fitur, core value, outcome bisnis, MoSCoW, fitur yang harus ada."
argument-hint: "Berikan daftar fitur yang diusulkan. Skill ini akan memetakan setiap fitur ke nilai bisnis dan mengklasifikasikannya."
user-invocable: true
---
# Value Mapping (Core Value Extraction)

Hubungkan setiap fitur ke outcome bisnis nyata. Eliminasi fitur yang tidak bisa dijustifikasi.

## Kapan Digunakan
- Daftar fitur sudah ada tapi prioritasnya belum jelas
- Ada risiko over-engineering atau fitur yang tidak perlu
- Perlu rank fitur untuk MoSCoW atau roadmap

## Prosedur

1. Untuk setiap fitur, jawab: *"Kalau fitur ini tidak ada, apa yang hilang untuk bisnis?"*
2. Klasifikasikan:
   - **Core** (Must): tanpa ini produk tidak ada nilainya
   - **Supporting** (Should): memperkuat core, penting tapi bukan inti
   - **Optional** (Could): nice-to-have, bisa ditunda
   - **Won't**: tidak bisa dijawab pertanyaan di atas → eliminasi atau tandai won't
3. Untuk setiap fitur Core, tulis satu kalimat: *"Fitur ini ada karena [outcome bisnis spesifik]."*
4. Eliminasi atau tandai Won't pada fitur yang tidak bisa dijustifikasi.

## Guardrail

> ⚠️ Jangan rank berdasarkan kesukaan atau kemudahan implementasi.
> ⚠️ Rank berdasarkan dampak ke outcome bisnis yang terukur.

## Output

```
### Value Map

| Fitur | Outcome Bisnis | Klasifikasi | Justifikasi |
|-------|---------------|-------------|-------------|
| ...   | ...           | Core/Supporting/Optional/Won't | "Tanpa ini, [X] hilang" |
```
