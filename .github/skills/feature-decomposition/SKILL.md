---
name: feature-decomposition
description: "Gunakan saat perlu memecah fitur menjadi unit logika yang dapat dipahami semua tim, membuat jembatan ke service boundary, atau menghindari task yang terlalu teknis di level PRD. Trigger: breakdown fitur, capability, user action, service boundary, dekomposisi."
argument-hint: "Berikan nama fitur atau deskripsinya. Skill ini akan memecahnya menjadi Feature → Capability → User Action."
user-invocable: true
---
# Feature Decomposition (Conceptual)

Pecah fitur menjadi unit logika yang dipahami semua tim — bukan task teknis. Jembatan antara PRD dan service boundary milik System Architect.

## Kapan Digunakan
- Fitur terlalu besar dan ambigu untuk langsung diestimasi atau didesain
- System Architect butuh konteks logika sebelum menentukan service boundary
- User story sulit ditulis karena fitur belum cukup ter-breakdown

## Prosedur

1. Gunakan hierarki tiga level:
   ```
   Feature → Capability → User Action
   ```
2. **User Action** harus berupa kalimat aktif: *"User [melakukan X] untuk [mencapai Y]."*
3. Setiap User Action harus bisa berdiri sendiri sebagai unit yang dapat diuji.
4. Jangan masuk ke "bagaimana sistem melakukannya" — itu domain System Architect.

**Contoh:**
```
Manajemen Antrian
├── Daftar Antrian
│   └── User mendaftar nomor antrian untuk mendapatkan giliran layanan
├── Pantau Status
│   └── User melihat estimasi waktu tunggu agar bisa mengatur waktunya
└── Notifikasi Giliran
    └── User menerima alert saat giliran mendekati agar tidak terlewat
```

## Guardrail

> ⚠️ Jika decomposition mulai menyebut endpoint, tabel, komponen, atau library — **stop**. Itu terlalu dalam.
> ⚠️ Satu User Action = satu kalimat aktif. Jika butuh lebih dari satu kalimat, pecah lagi.

## Output

```
### Feature Decomposition: [Nama Fitur]

[Nama Fitur]
├── [Capability 1]
│   └── User Action: "[User melakukan X untuk mencapai Y]"
├── [Capability 2]
│   └── User Action: "..."
```
