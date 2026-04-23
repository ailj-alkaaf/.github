---
name: problem-framing
description: "Gunakan saat perlu memisahkan problem dari solusi, menghindari solution bias, menulis problem statement yang tajam, atau menentukan scope in/out-of-scope. Trigger: problem statement, scope, solution bias, feature creep, PRD mentah."
argument-hint: "Deskripsikan ide atau permintaan fitur mentah. Skill ini akan mengekstrak masalah sebenarnya."
user-invocable: true
---
# Problem Framing & Scoping

Pisahkan *masalah* dari *solusi*. Tentukan batas scope secara eksplisit sebelum apapun ditulis.

## Kapan Digunakan
- Input user langsung menyebut fitur atau solusi tanpa menjelaskan masalahnya
- PRD yang ada bias solusi (langsung ngomong "buat fitur X")
- Scope belum jelas dan berisiko feature creep

## Prosedur

1. Ekstrak pernyataan masalah dari input — buang semua referensi solusi atau fitur.
2. Uji dengan: *"Kalau masalah ini tidak diselesaikan, apa yang terjadi? Siapa paling terdampak?"*
3. Tulis **Problem Statement** dalam satu paragraf:
   - Siapa yang terdampak
   - Apa masalahnya
   - Seberapa besar dampaknya
   - Mengapa sekarang (urgensi)
4. Tentukan **In-Scope vs Out-of-Scope** secara eksplisit — ini kontrak pencegah scope creep.

## Guardrail

> ⚠️ Jika input menyebut fitur (mis. "buat fitur login SSO"), mundur dulu: *"Masalah apa yang diselesaikan fitur ini?"*

## Output

```
### Problem Statement
[Satu paragraf: siapa terdampak, masalah apa, dampak terukur, mengapa sekarang]

### Scope
**In-Scope**: [daftar eksplisit]
**Out-of-Scope**: [daftar eksplisit — ini krusial mencegah scope creep]
```
