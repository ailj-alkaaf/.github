---
name: user-modeling
description: "Gunakan saat perlu mengidentifikasi user utama, membuat persona ringkas, membedakan use case antar persona, atau mapping persona ke fitur relevan. Trigger: persona, user segment, siapa user, use case, target pengguna."
argument-hint: "Deskripsikan produk dan konteks penggunanya. Skill ini akan menghasilkan persona ringkas yang actionable."
user-invocable: true
---
# User Modeling & Segmentation

Identifikasi siapa user sebenarnya. Buat persona ringkas yang actionable — bukan demografis.

## Kapan Digunakan
- User belum terdefinisi atau terlalu generik ("semua orang bisa pakai")
- Fitur terasa tidak fokus karena mencoba melayani semua orang
- System Architect butuh konteks nyata tentang siapa yang menggunakan sistem

## Prosedur

1. Identifikasi semua aktor: pengguna primer, sekunder, admin, sistem eksternal.
2. Untuk setiap persona utama, tulis:
   - **Goal**: apa yang ingin dicapai (bukan fitur yang diinginkan)
   - **Pain**: hambatan nyata yang dialami saat ini
   - **Behavior**: pola kerja, konteks pemakaian, frekuensi
3. Mapping: **persona → fitur relevan** (bukan sebaliknya).
4. Tandai asumsi persona yang belum divalidasi dengan `[ASUMSI]`.

## Guardrail

> ⚠️ Persona bukan demografis (usia, gender). Fokus pada goal dan pain.
> ⚠️ Jangan buat persona fiktif yang terlalu idealis — base pada konteks nyata yang diketahui.

## Output

```
### Persona: [Nama Role]
- **Goal**: ...
- **Pain**: ...
- **Behavior**: ...
- **Fitur Relevan**: [FR-01, FR-03, ...]
[ASUMSI] jika belum divalidasi
```
