---
name: accessibility-standards
description: "Gunakan saat perlu mendefinisikan standar accessibility untuk UI: contrast ratio, focus states, keyboard navigation, dan ARIA. Berdasarkan WCAG 2.1 AA. Trigger: accessibility, a11y, WCAG, contrast, focus, keyboard navigation, screen reader, ARIA."
argument-hint: "Gunakan saat mendefinisikan komponen atau token — setiap elemen interaktif harus memenuhi standar ini."
user-invocable: true
---
# Accessibility Standards

Accessibility bukan fitur tambahan — ini standar minimum. Setiap komponen dan token harus memenuhi standar WCAG 2.1 AA sebelum dianggap selesai.

## Kapan Digunakan
- Saat mendefinisikan color token — verifikasi contrast ratio
- Saat mendefinisikan komponen — pastikan semua state accessible
- Saat mendefinisikan layout — pastikan keyboard navigation logis

## WCAG 2.1 AA — Standar Minimum

### 1. Contrast Ratio

| Teks | Minimum Contrast | Target |
|------|-----------------|--------|
| Teks normal (< 18px regular, < 14px bold) | **4.5:1** | 7:1 (AAA) |
| Teks besar (≥ 18px regular, ≥ 14px bold) | **3:1** | 4.5:1 |
| UI components (border, icon informatif) | **3:1** | 4.5:1 |
| Logo, dekorasi | Tidak ada requirement | — |

**Cara verifikasi contrast:**
Formula contrast: `(L1 + 0.05) / (L2 + 0.05)` di mana L1 = luminance lebih terang.

Token yang sering bermasalah:
```yaml
# ❌ GAGAL contrast — warna terlalu terang di atas putih
neutral_400: "#9CA3AF"   # 2.97:1 di atas putih → GAGAL untuk teks normal
warning_500: "#F59E0B"   # 2.06:1 di atas putih → GAGAL untuk teks

# ✅ SOLUSI — gunakan warna lebih gelap untuk teks
warning_text: "#92400E"  # amber-800, 7.19:1 di atas putih → PASS
neutral_text: "#4B5563"  # neutral-600, 5.74:1 di atas putih → PASS
```

### 2. Focus States (Wajib Visible)

Setiap elemen yang bisa menerima keyboard focus **harus punya focus indicator yang visible**.

```yaml
focus_standard:
  style: "2px solid {colors.primary_500}"
  offset: "2px"              # jarak dari elemen
  outline_style: solid       # bukan dotted atau dashed

# ❌ JANGAN
button:focus { outline: none; }   # menghilangkan focus indicator

# ✅ LAKUKAN
button:focus-visible {
  outline: 2px solid {colors.border_focus};
  outline-offset: 2px;
}
# Gunakan :focus-visible (bukan :focus) agar hanya muncul saat keyboard, bukan mouse click
```

### 3. Keyboard Navigation

| Pattern | Requirement |
|---|---|
| Tombol interaktif | Tab untuk focus, Space/Enter untuk aktivasi |
| Link | Tab untuk focus, Enter untuk aktivasi |
| Dropdown / Select | Arrow keys untuk navigasi, Enter untuk pilih, Escape untuk tutup |
| Modal / Dialog | Focus trapped saat terbuka; Escape untuk tutup; focus kembali ke trigger saat tutup |
| Form | Tab untuk next field, Shift+Tab untuk previous |
| Tab component | Arrow keys untuk navigasi antar tab |
| Date picker | Arrow keys untuk navigasi kalender |

### 4. ARIA Requirements per Komponen

```yaml
# Form Input
input:
  required_aria:
    - id yang terasosiasi dengan label via htmlFor
    - aria-required="true" jika field wajib
    - aria-invalid="true" jika ada error
    - aria-describedby pointing ke error message (jika error)
  example:
    '<label for="email">Email</label>'
    '<input id="email" aria-required="true" aria-invalid="true" aria-describedby="email-error" />'
    '<span id="email-error">Format email tidak valid</span>'

# Button
button:
  required_aria:
    - Label yang deskriptif (konten teks atau aria-label)
    - aria-busy="true" saat loading
    - aria-disabled="true" (bukan hanya disabled attribute) untuk screen reader
  icon_only_button:
    - Wajib: aria-label yang deskriptif
    - '<button aria-label="Hapus item">🗑</button>'

# Modal / Dialog
modal:
  required_aria:
    - role="dialog"
    - aria-modal="true"
    - aria-labelledby pointing ke heading modal
    - aria-describedby pointing ke deskripsi modal (jika ada)
  required_behavior:
    - Focus pindah ke modal saat terbuka
    - Focus trap di dalam modal
    - Focus kembali ke trigger saat modal ditutup
    - Escape menutup modal

# Alert / Notification
alert:
  success_info: 'role="status" aria-live="polite"'    # tidak interrupt
  error_warning: 'role="alert" aria-live="assertive"' # langsung di-announce

# Loading State
loading:
  spinner: 'aria-label="Memuat..." aria-busy="true"'
  skeleton: 'aria-hidden="true"'    # skeleton adalah visual, bukan konten
  button_loading: 'aria-busy="true" aria-label="Menyimpan..."'
```

### 5. Images

```yaml
images:
  informative:
    requirement: "alt text yang deskriptif"
    example: 'alt="Grafik penjualan bulan April 2026 — naik 23%"'
    bad_example: 'alt="chart"'

  decorative:
    requirement: 'alt="" (empty alt, bukan tanpa alt)'
    note: "Tanpa alt attribute = screen reader baca URL/filename"

  icon:
    if_standalone: 'aria-label pada parent button/link'
    if_with_text: 'aria-hidden="true" pada icon (teks sudah cukup)'
```

### 6. Color Alone vs. Information
Informasi tidak boleh disampaikan **hanya** melalui warna:

```yaml
# ❌ SALAH — hanya warna yang membedakan
error_field:
  visual: "border merah"          # color blind user tidak tahu ini error

# ✅ BENAR — warna + indikator lain
error_field:
  visual: "border merah + icon error + teks error message"
```

### 7. Motion & Animation

```yaml
motion:
  rule: "Hormati prefers-reduced-motion"
  implementation: |
    @media (prefers-reduced-motion: reduce) {
      * { animation-duration: 0.01ms !important; transition-duration: 0.01ms !important; }
    }
  note: "Animasi boleh ada, tapi tidak boleh memaksa pengguna yang sensitif terhadap motion"
```

## Accessibility Checklist per Komponen

Sebelum komponen dianggap selesai:

- [ ] Semua teks memenuhi contrast ratio WCAG AA?
- [ ] Focus state visible dengan outline minimum 2px?
- [ ] Dapat digunakan hanya dengan keyboard?
- [ ] Semua form input punya label yang terasosiasi?
- [ ] Error message dihubungkan ke input via aria-describedby?
- [ ] Loading state di-announce ke screen reader?
- [ ] Tidak ada informasi yang disampaikan hanya melalui warna?
- [ ] Modal trap focus dan kembalikan focus saat ditutup?

## Guardrail

> ❌ JANGAN: `outline: none` tanpa alternatif focus indicator.
> ✅ LAKUKAN: `:focus-visible` dengan outline yang visible dan kontras.

> ❌ JANGAN: Icon-only button tanpa aria-label.
> ✅ LAKUKAN: Setiap button harus punya teks yang bermakna — via konten atau aria-label.

> ❌ JANGAN: Warna error hanya merah tanpa icon atau teks.
> ✅ LAKUKAN: Error selalu kombinasi: warna + icon + teks pesan.

> ⚠️ Accessibility yang ditunda hampir tidak pernah dikerjakan. Buat benar dari awal.
