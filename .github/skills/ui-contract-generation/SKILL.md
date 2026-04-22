---
name: ui-contract-generation
description: "Gunakan saat perlu menghasilkan UI contract: view model, interface bindings, error model, dan UI intent. Output harus machine-readable dan bisa dikonsumsi implementor tanpa ambiguitas. Trigger: UI contract, view model, interface binding, frontend contract, UI intent, error display model."
argument-hint: "Berikan state model dan transitions yang sudah dirancang, serta interface contract yang dikonsumsi. Skill ini mengubahnya menjadi contract yang bisa dikonsumsi implementor."
user-invocable: true
---
# UI Contract Generation

Hasilkan UI contract yang tidak ambigu — implementor harus bisa membaca contract ini dan langsung tahu: state apa yang dirender, event apa yang di-dispatch, binding ke endpoint apa, error ditampilkan bagaimana. Tidak ada yang perlu ditebak.

## Kapan Digunakan
- Setelah state model dan transitions selesai dirancang
- Saat mendefinisikan apa yang perlu dirender oleh setiap halaman/komponen
- Saat mapping state ke interface contract (endpoint/event)

## Prinsip UI Contract

### 1. View Model = Bridge antara State dan Render
View model bukan komponen — view model adalah spesifikasi *apa* yang dirender oleh sebuah halaman, *state* mana yang dikonsumsi, dan *event* apa yang bisa di-dispatch. Implementor yang menentukan komponen konkret.

```yaml
# ✅ BENAR — view model abstrak, implementation-agnostic
view_models:
  UserProfilePage:
    consumes_state: [user, profileForm]
    dispatches_events: [LOAD_USER, SUBMIT_PROFILE_FORM]
    ui_intent:
      pattern: detail_with_edit
      sections:
        - name: UserInfo
          bound_to: user.data
          components_hint: [Card, Avatar, Text]
        - name: EditForm
          bound_to: profileForm.values
          components_hint: [Form, Input, Button]

# ❌ SALAH — menyebut styling/library spesifik
view_models:
  UserProfilePage:
    uses: MUI Card with elevation=2, padding=16px
    button_color: primary
```

### 2. Interface Binding = Kontrak Antara State Machine dan Network
Setiap binding harus eksplisit: call apa, dari contract mana, sukses → event apa, error → event apa, dan response field mana yang di-map ke state mana.

```yaml
bindings:
  loadUser:
    type: sync
    contract_ref: api.user-service.get-user.v1.0
    endpoint: GET /v1/users/{userId}
    path_params:
      userId: user.currentUserId     # ← dari state mana
    maps_to:
      success: LOAD_USER_SUCCESS
      error: LOAD_USER_ERROR
    response_mapping:
      - response_field: id
        state_path: user.data.id
      - response_field: name
        state_path: user.data.name
      - response_field: email
        state_path: user.data.email
```

### 3. Error Model = Spesifikasi Tampilan Error per Resource
Bukan "tampilkan pesan error" — tapi: tampilkan di mana, bagaimana, apakah bisa retry.

```yaml
error_model:
  user:                        # resource name
    display: toast             # toast | inline | modal | banner | page
    position: top_right        # untuk toast
    retryable: true
    retry_label: "Coba lagi"
    auto_dismiss: true
    dismiss_after_ms: 5000
    messages:
      default: "Gagal memuat data pengguna. Silakan coba lagi."
      not_found: "Pengguna tidak ditemukan."
      forbidden: "Anda tidak memiliki akses ke halaman ini."
      server_error: "Terjadi kesalahan pada server. Tim kami sedang menangani masalah ini."
```

### 4. UI Intent = Komunikasi Pattern ke Implementor
UI intent bukan desain — ini komunikasi *pattern* yang digunakan agar implementor bisa memilih komponen yang tepat dari design system.

```yaml
ui_intent:
  pattern: form          # form | list | detail | dashboard | wizard | streaming | empty
  
  # Daftar pattern yang valid:
  # form: ada input fields + submit
  # list: daftar item, bisa paginated/infinite scroll
  # detail: tampilkan satu item secara lengkap
  # dashboard: aggregasi multiple data, banyak widgets
  # wizard: multi-step form/flow
  # streaming: data real-time yang terus update
  # empty: state kosong (no data yet)
  
  components_hint: [Input, Button, InlineError]  # hint saja, implementor yang putuskan
```

## Validasi Contract Completeness

Sebelum finalize, jalankan checklist ini:

### Untuk setiap binding:
- [ ] `contract_ref` merujuk ke contract yang ada (bukan fiktif)?
- [ ] Semua path params dan query params terdefinisi dari state mana asalnya?
- [ ] `maps_to.success` dan `maps_to.error` keduanya ada?
- [ ] `response_mapping` lengkap (semua field yang dipakai di state terdefinisi)?

### Untuk setiap view model:
- [ ] `consumes_state` mencantumkan semua state yang dirender?
- [ ] `dispatches_events` mencantumkan semua event yang bisa di-trigger dari halaman ini?
- [ ] `ui_intent.pattern` valid dan sesuai karakteristik halaman?
- [ ] `components_hint` tidak menyebut styling (warna, ukuran, spacing)?

### Untuk error model:
- [ ] Setiap resource yang bisa error memiliki entry di `error_model`?
- [ ] `display` terdefinisi (tidak hanya "tampilkan error")?
- [ ] `messages.default` ada untuk setiap resource?

## Format Contract File

```yaml
# contracts/ui.<system-id>.<nama>.v1.0.md

contract_id: ui.<system-id>.<nama>.v1.0
ui_contract_version: v1.0
created: YYYY-MM-DD
description: "<deskripsi singkat fitur yang di-cover contract ini>"

produced_by: frontend-system
consumed_by:
  - frontend-implementor
  - qa-payload

changelog:
  - version: v1.0
    date: YYYY-MM-DD
    changes: "Initial contract"

# --- State Summary ---
state_summary:
  resources: [user, form, ...]
  total_states: N
  total_transitions: N
  total_bindings: N

# --- View Models ---
view_models: [...]

# --- Bindings ---
bindings: [...]

# --- Async Strategy ---
async_strategy: [...]

# --- Error Model ---
error_model: [...]

# --- Open Questions ---
open_questions:
  - id: OTQ-UI-01
    question: "..."
    for: "Frontend implementor / Product"
    impact: "..."
```

## Guardrail

> ❌ JANGAN: Tulis `bound_to: "data lengkap user"` — ini tidak actionable.
> ✅ LAKUKAN: `bound_to: user.data` — referensi ke state path yang spesifik.

> ❌ JANGAN: Buat binding tanpa `response_mapping` — implementor tidak tahu field mana yang dipake.
> ✅ LAKUKAN: Setiap binding yang membaca data harus punya `response_mapping` lengkap.

> ❌ JANGAN: Error model hanya tulis "tampilkan pesan error ke user."
> ✅ LAKUKAN: Tentukan `display`, `retryable`, `messages` per error code yang relevan.

> ❌ JANGAN: `components_hint` berisi nama komponen yang spesifik library (`MuiButton`, `AntdTable`).
> ✅ LAKUKAN: `components_hint` berisi kategori komponen (`Button`, `Table`, `Input`) — library-agnostic.
