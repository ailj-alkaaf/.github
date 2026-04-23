---
name: design-token-system
description: "Gunakan saat perlu mendefinisikan design tokens: warna, spacing, tipografi, shadow, dan border radius. Semua nilai visual harus berasal dari token — tidak ada magic number. Trigger: design token, warna, spacing, tipografi, color palette, token system."
argument-hint: "Berikan tipe produk (enterprise/consumer), brand color jika ada, dan constraint platform."
user-invocable: true
---
# Design Token System

Semua nilai visual harus berasal dari token. Tidak ada magic number di kode. Token adalah single source of truth untuk seluruh visual language produk.

## Kapan Digunakan
- Saat mendefinisikan color palette, spacing scale, atau typography scale
- Saat perlu memilih token default yang tepat berdasarkan tipe produk
- Saat ada brand guideline yang perlu dikonversi ke token system

## Prinsip Token System

### 1. Token Hierarchy
```
Global Token → Semantic Token → Component Token

Global:    colors.blue_500 = "#3B82F6"
Semantic:  colors.primary = colors.blue_500
Component: button.background.primary = colors.primary
```

Implementor **hanya boleh pakai semantic token atau component token** — tidak boleh pakai global token langsung di komponen.

### 2. Color Palette Design

#### Untuk produk tanpa brand color:
Gunakan skala netral dan primary biru — universal, professional, dan accessible.

#### Untuk produk dengan brand color:
1. Ambil brand color sebagai `primary_500`.
2. Generate lighter (10-50) dan darker (600-900) dari brand color.
3. Pastikan contrast ratio WCAG AA terpenuhi.

#### Semantic color yang wajib ada:
```yaml
semantic_colors:
  # Status
  success: "#22C55E"    # green
  warning: "#F59E0B"    # amber
  error:   "#EF4444"    # red
  info:    "#3B82F6"    # blue

  # Text
  text_primary:   neutral_900    # body text
  text_secondary: neutral_600    # secondary / hint text
  text_disabled:  neutral_400    # disabled text
  text_inverse:   neutral_0      # text di atas background gelap

  # Background
  bg_default:  neutral_0         # putih
  bg_subtle:   neutral_50        # background halaman
  bg_muted:    neutral_100       # background card/section
  bg_overlay:  "rgba(0,0,0,0.5)" # overlay modal

  # Border
  border_default: neutral_200
  border_strong:  neutral_400
  border_focus:   primary_500
  border_error:   error_500
```

### 3. Spacing Scale

Gunakan basis **4px** — semua nilai kelipatan 4:

```
xs:   4px    → padding kecil, icon gap
sm:   8px    → padding komponen kecil
md:   16px   → padding default, gap antar elemen
lg:   24px   → gap antar section kecil
xl:   32px   → gap antar section
2xl:  48px   → gap antar block besar
3xl:  64px   → padding halaman (top/bottom)
```

**Aturan spacing:**
- Tidak ada nilai spacing yang bukan dari skala ini.
- Jika butuh nilai di antara (misal 12px) → gunakan yang terdekat atau review apakah benar perlu.

### 4. Typography Scale

#### Font size scale (berbasis 4px grid):
```
xs:   12px   → caption, helper text
sm:   14px   → body small, label
md:   16px   → body default (base)
lg:   18px   → body large
xl:   20px   → heading small
2xl:  24px   → heading medium
3xl:  30px   → heading large
4xl:  36px   → display small
```

#### Line height:
```
tight:   1.25  → heading (lebih compact)
normal:  1.5   → body (readability optimal)
relaxed: 1.75  → long-form text
```

#### Font weight:
```
regular:  400  → body text
medium:   500  → emphasis, label
semibold: 600  → heading kecil, sub-heading
bold:     700  → heading utama
```

### 5. Border Radius
Pilih satu pendekatan konsisten:

| Produk | Rekomendasi | Karakteristik |
|---|---|---|
| Enterprise / B2B | `sm: 4px, md: 6px` | Lebih serius, angular |
| Consumer / B2C | `md: 8px, lg: 12px` | Lebih friendly |
| SaaS Dashboard | `sm: 4px, md: 8px` | Balanced |

### 6. Shadow Scale
```
sm:  "0 1px 2px rgba(0,0,0,0.05)"     → hover state ringan
md:  "0 4px 6px rgba(0,0,0,0.07)"     → card default
lg:  "0 10px 15px rgba(0,0,0,0.10)"   → dropdown, popover
xl:  "0 20px 25px rgba(0,0,0,0.10)"   → modal
```

## Prosedur

### Langkah 1 — Tentukan Primary Color
1. Jika ada brand color → gunakan sebagai `primary_500`.
2. Jika tidak ada → default ke biru (`#3B82F6`).
3. Generate scale 50-900 dari primary color.
4. Verify contrast: `primary_500` di atas putih harus ≥ 4.5:1.

### Langkah 2 — Tentukan Neutral Scale
Neutral scale adalah tulang punggung UI — warna text, background, border.
Gunakan skala abu-abu netral: 50 (hampir putih) → 900 (hampir hitam).

### Langkah 3 — Tentukan Semantic Colors
Map semantic colors ke global palette yang sudah dibuat. Setiap semantic color harus:
- Punya contrast ratio yang memadai.
- Punya varian background (misal `error` dan `error_50` untuk background).

### Langkah 4 — Tentukan Spacing berdasarkan Density
```
Compact (enterprise): xs=4, sm=6, md=12, lg=20
Standard (default):   xs=4, sm=8, md=16, lg=24
Spacious (consumer):  xs=4, sm=8, md=20, lg=32
```

### Langkah 5 — Verifikasi Token Completeness
- [ ] Primary scale lengkap (50-900)?
- [ ] Neutral scale lengkap (0-900)?
- [ ] Semantic colors semua ada (success, warning, error, info)?
- [ ] Text semantic colors ada (primary, secondary, disabled, inverse)?
- [ ] Background semantic ada (default, subtle, muted, overlay)?
- [ ] Border semantic ada (default, strong, focus, error)?
- [ ] Spacing scale 6+ level?
- [ ] Typography: size, weight, line_height semua ada?

## Guardrail

> ❌ JANGAN: Gunakan hex code langsung di komponen (`background: "#2563EB"`).
> ✅ LAKUKAN: Gunakan semantic token (`background: colors.primary`).

> ❌ JANGAN: Buat spacing yang tidak ada di skala (misal `padding: 10px`).
> ✅ LAKUKAN: Gunakan token terdekat atau review apakah spacing baru benar-benar perlu.

> ❌ JANGAN: Buat semantic color tanpa memverifikasi contrast ratio.
> ✅ LAKUKAN: Selalu verifikasi contrast text di atas background baru.
