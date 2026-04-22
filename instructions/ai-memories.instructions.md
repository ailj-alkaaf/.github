---
applyTo: "**"
---
# AI Memories — Panduan Notulen untuk Semua Agent

## Kewajiban Notulen

Setiap kali sesi berakhir atau terjadi perubahan signifikan, agent **wajib** mencatat ke `.github/memory/memories.md`.

Catat jika:
- Keputusan baru diambil (bisnis, teknis, produk, desain)
- Agent, hook, instruction, atau konfigurasi diubah
- Constraint atau konvensi baru ditetapkan
- Konteks penting yang akan dibutuhkan sesi berikutnya

Tidak perlu catat jika:
- Percakapan informatif tanpa keputusan atau perubahan
- Pertanyaan klarifikasi yang tidak menghasilkan perubahan

## Format Entry

```
## MEMORY-ID-XXX | [KATEGORI] Judul Singkat
**Created**: YYYY-MM-DD HH:MM TZ  
**Status**: ACTIVE  
**Agent**: [nama agent | 'general']

- Poin singkat dan padat
- Gunakan bullet; hindari paragraf panjang
```

ID: increment dari ID terakhir di file. Cek ID tertinggi sebelum menulis.

## Kategori

| Tag | Kapan Dipakai |
|-----|--------------|
| `[SETUP]` | Inisialisasi, onboarding, konfigurasi awal |
| `[AGENT]` | Perubahan atau keputusan tentang agent file |
| `[HOOK]` | Perubahan atau keputusan tentang hook |
| `[KONVENSI]` | Aturan, pola, atau standar yang disepakati |
| `[KEPUTUSAN]` | Keputusan bisnis/produk dari sesi klarifikasi |
| `[CONSTRAINT]` | Batasan baru yang harus dipatuhi |
| `[CATATAN]` | Konteks umum yang tidak masuk kategori lain |

## Manajemen Memory Usang

Jika memory lama sudah tidak relevan karena digantikan yang baru:

1. Ubah entry lama:
   - Tambahkan `[DEPRECATED]` di judul
   - Ubah `**Status**` menjadi `DEPRECATED — replaced by [MEMORY-ID-YYY]`
   - Tambahkan baris `**Deprecated**: YYYY-MM-DD HH:MM TZ`
   - **Jangan hapus kontennya** — tetap simpan sebagai audit trail

2. Tulis entry baru dengan ID berikutnya yang berisi informasi terbaru.

## Gaya Penulisan

- **Singkat dan padat** — satu poin = satu baris bullet.
- Hindari kalimat pengantar seperti "Dalam sesi ini..." atau "Kami telah memutuskan bahwa...".
- Tulis langsung faktanya: "Output: `docs/product/<fitur>/prd.md`".
- Gunakan format `YYYY-MM-DD HH:MM TZ` untuk semua timestamp (contoh: `2026-04-21 14:30 WIB`).
