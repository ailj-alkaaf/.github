---
name: component-api-design
description: "Gunakan saat perlu mendefinisikan API komponen UI: props, states, token usage, dan usage rules. Setiap komponen harus punya API yang jelas sehingga dipakai secara konsisten oleh semua implementor. Trigger: komponen, props, component API, button, input, modal, component states, component catalog."
argument-hint: "Berikan nama komponen yang perlu didefinisikan dan konteks penggunaan dari frontend-system hints."
user-invocable: true
---
# Component API Design

Setiap komponen harus punya API yang terdefinisi — props, states, token usage, dan usage rules. Komponen tanpa API yang jelas akan dipakai dengan cara berbeda-beda oleh tiap developer, menghasilkan UI yang inkonsisten.

## Kapan Digunakan
- Saat mendefinisikan komponen baru dalam catalog
- Saat perlu memastikan komponen yang ada punya API yang tidak ambigu
- Saat menentukan kapan membuat komponen baru vs extend yang sudah ada

## Prinsip Component API

### 1. Props yang Jelas > Komponen yang Banyak
Lebih baik satu `Button` dengan props `variant`, `size`, `loading`, `disabled` daripada empat komponen: `PrimaryButton`, `SecondaryButton`, `LoadingButton`, `DisabledButton`.

```yaml
# ✅ BENAR — satu komponen, banyak varian via props
Button:
  props:
    variant: [primary, secondary, ghost, danger]
    size: [sm, md, lg]
    loading: boolean
    disabled: boolean

# ❌ SALAH — explosion of components
PrimaryButton
SecondaryButton
SmallPrimaryButton
LoadingPrimaryButton
```

### 2. State Lengkap — Tidak Ada State yang Hilang
Setiap komponen interaktif harus punya semua state:

| State | Kapan | Wajib? |
|---|---|---|
| default | Normal, tidak ada interaksi | ✅ Selalu |
| hover | Mouse di atas komponen | ✅ Untuk semua yang interaktif |
| active | Saat diklik/dipress | ✅ Untuk button dan link |
| focus | Keyboard focus atau click focus | ✅ Wajib untuk a11y |
| disabled | Komponen tidak bisa diinteraksi | ✅ Jika ada prop disabled |
| loading | Sedang memproses | ✅ Jika ada prop loading |
| error | State error (form inputs) | ✅ Untuk form elements |
| empty | Tidak ada data (list, select) | ✅ Untuk container components |

### 3. Prop Naming Convention
```yaml
# ✅ BENAR — konsisten dan predictable
variant:    [primary, secondary, ghost]    # varian visual
size:       [sm, md, lg]                   # ukuran
disabled:   boolean                        # bisa diinteraksi atau tidak
loading:    boolean                        # sedang proses
error:      boolean | string               # ada error atau tidak, atau pesan errornya
onChange:   function                       # handler event perubahan nilai
onSubmit:   function                       # handler event submit
value:      string | number               # nilai saat ini
placeholder: string                        # teks placeholder

# ❌ SALAH — tidak konsisten
isDisabled:  boolean   # gunakan "disabled", bukan "isDisabled"
btnSize:     string    # gunakan "size", bukan "btnSize"
clickHandler: function # gunakan "onClick", bukan "clickHandler"
```

### 4. Prop Types yang Tepat
```yaml
# Untuk enum: gunakan array of allowed values
variant:
  type: enum
  values: [primary, secondary, ghost, danger]
  default: primary

# Untuk boolean:
disabled:
  type: boolean
  default: false

# Untuk string yang bisa null:
label:
  type: string | null
  default: null
  description: "null = tidak ada label"

# Untuk function/callback:
onChange:
  type: function
  signature: "(value: string) => void"
  required: false
```

## Format Komponen

```yaml
component: <NamaKomponen>
description: "<satu kalimat — apa komponen ini dan kapan digunakan>"
category: <input | display | layout | feedback | navigation | overlay>
design_system_version: v1.0

props:
  <nama_prop>:
    type: <tipe>
    values: [...]     # jika enum
    default: <nilai>
    required: <true|false>
    description: "<semantik prop ini — bukan nama diulang>"

states:
  default:   "<deskripsi visual state default>"
  hover:     "<deskripsi visual saat hover — warna apa yang berubah>"
  active:    "<deskripsi visual saat active/pressed>"
  focus:     "<deskripsi focus ring — warna, width, offset>"
  disabled:  "<deskripsi visual disabled — opacity, cursor>"
  loading:   "<deskripsi visual loading — spinner di mana>"    # jika ada
  error:     "<deskripsi visual error — border warna apa>"     # jika form input

token_usage:
  <state_atau_variant>:
    <properti_visual>: <nama_token>
    # Contoh:
    background:       colors.primary_500
    background_hover: colors.primary_600
    text_color:       colors.neutral_0
    padding:          "spacing.sm spacing.md"
    border_radius:    border_radius.md
    focus_ring:       "2px solid colors.primary_500"

accessibility:
  keyboard:      "<tombol keyboard yang berlaku>"
  aria_required: "<aria attributes yang wajib>"
  focus_visible: "<apakah wajib visible>"
  screen_reader: "<bagaimana screen reader membaca komponen ini>"

usage_rules:
  - "<rule konkret — kapan pakai, kapan tidak>"
  - "<anti-pattern yang harus dihindari>"

variants_example:
  - variant: primary
    use_case: "Aksi utama per section — submit form, konfirmasi"
  - variant: secondary
    use_case: "Aksi alternatif — cancel, back, view detail"
```

## Komponen Fondasi yang Selalu Ada

Setiap design system harus punya komponen ini sebelum komponen lain:

| Komponen | Category | Keterangan |
|---|---|---|
| Button | input | Trigger aksi |
| Input | input | Text input single line |
| Textarea | input | Text input multi line |
| Select | input | Dropdown pilihan |
| Checkbox | input | Pilihan boolean |
| RadioGroup | input | Pilihan eksklusif dari list |
| FormLabel | display | Label untuk form input |
| InlineError | feedback | Error message di bawah input |
| FormHelperText | display | Hint text di bawah input |
| Badge | display | Label status atau kategori |
| Card | layout | Container dengan border/shadow |
| Modal | overlay | Dialog overlay |
| Alert | feedback | Pesan informasi/warning/error |
| Skeleton | feedback | Placeholder saat loading |
| EmptyState | feedback | State saat tidak ada data |
| Spinner | feedback | Loading indicator circular |

## Decision: Buat Komponen Baru atau Extend?

```
Apakah sudah ada komponen yang mirip?
├── Ya → Apakah kebutuhan bisa dipenuhi dengan prop baru?
│         ├── Ya → Tambahkan prop ke komponen existing (bump minor version)
│         └── Tidak (berbeda secara fundamental) → Buat komponen baru
└── Tidak → Buat komponen baru
```

**Kapan berbeda secara fundamental?**
- Struktur DOM/render yang berbeda
- Behavior yang tidak bisa di-model dengan props
- Accessibility pattern yang berbeda

## Guardrail

> ❌ JANGAN: Buat komponen `PrimarySubmitButton` — ini bukan komponen, ini konfigurasi.
> ✅ LAKUKAN: `Button variant="primary" type="submit"`.

> ❌ JANGAN: Hardcode token value di komponen (`background: "#2563EB"`).
> ✅ LAKUKAN: Referensikan token (`background: colors.primary_500`).

> ❌ JANGAN: Buat komponen tanpa state `disabled` dan `focus`.
> ✅ LAKUKAN: Setiap komponen interaktif wajib punya state disabled dan focus visible.
