---
name: constraint-awareness
description: "Gunakan saat perlu mengeksplisitkan batasan bisnis, teknis, atau regulasi agar tidak jadi asumsi diam-diam. Trigger: constraint, batasan, budget, timeline, regulasi, skala, infra existing, ketergantungan sistem."
argument-hint: "Deskripsikan konteks produk. Skill ini akan menggali dan mengeksplisitkan semua constraint dari berbagai kategori."
user-invocable: true
---
# Constraint Awareness

Eksplisitkan semua batasan sebelum desain apapun dimulai. Constraint yang tidak tertulis menjadi asumsi diam-diam yang menyebabkan rework.

## Kapan Digunakan
- Tim mulai desain tanpa mengetahui keterbatasan yang ada
- Architect overdesign karena tidak tahu budget/timeline/skala nyata
- Ada ketergantungan sistem yang belum dipetakan

## Prosedur

1. Gali constraint dari 5 kategori:
   - **Bisnis**: budget, timeline, go-to-market window, resource
   - **Teknis** (high-level): skala target, infra yang sudah ada, tech stack yang tidak bisa diubah
   - **Regulasi/Legal**: kepatuhan data (PDPA, GDPR), lisensi, wilayah hukum
   - **Kapasitas Tim**: ukuran tim, keahlian yang tersedia, bandwidth
   - **Ketergantungan**: sistem pihak ketiga, API eksternal, keputusan yang menggantung
2. Tulis setiap constraint: `[Kategori] [Constraint] — [Alasan/Sumber]`
3. Constraint belum dikonfirmasi → tandai `[ASUMSI]`
4. Beri tanda mana constraint yang **hard** (tidak bisa dinego) vs **soft** (bisa dinegosiasi).

## Guardrail

> ⚠️ Constraint teknis di sini hanya high-level. Detail desain teknis → ranah System Architect.
> ⚠️ Jangan skip kategori hanya karena tidak ada informasi — tulis "[ASUMSI] tidak ada constraint diketahui".

## Output

```
### Product Constraints

| Kategori | Constraint | Hard/Soft | Alasan/Sumber |
|----------|-----------|-----------|---------------|
| Bisnis   | ...       | Hard      | ...           |
| Teknis   | ...       | Soft      | [ASUMSI]      |
| Regulasi | ...       | Hard      | ...           |
| Tim      | ...       | Hard      | ...           |
| Dep.     | ...       | Soft      | ...           |
```
