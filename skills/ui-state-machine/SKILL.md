---
name: ui-state-machine
description: "Gunakan saat perlu merancang state model dan state transitions untuk UI. Mencakup state design per resource, event naming, transition mapping, dan race condition prevention. Trigger: state model, state machine, UI state, state transition, event dispatch, UI behavior."
argument-hint: "Berikan user flow dan interface contract yang akan di-model. Skill ini mengubah flow menjadi state machine yang deterministik."
user-invocable: true
---
# UI State Machine

Rancang state model dan transitions yang deterministik — setiap state punya initial value, setiap event punya handler, setiap error punya path. Tidak ada perilaku implisit.

## Kapan Digunakan
- Saat merancang state model untuk fitur atau halaman
- Saat mendefinisikan apa yang terjadi saat user melakukan aksi
- Saat perlu mencegah race condition dan double submit

## Prinsip State Machine untuk UI

### 1. State per Resource, Bukan State Global
```yaml
# ✅ BENAR — per resource
states:
  user:
    data: User | null
    loading: boolean
    error: string | null
  orderList:
    data: Order[]
    loading: boolean
    error: string | null

# ❌ SALAH — state global yang tidak bisa di-isolasi
states:
  isLoading: boolean    # loading apa? semua sekaligus?
  data: any             # data apa? dari mana?
  error: string | null  # error dari operasi mana?
```

### 2. Setiap State Harus Punya Initial Value
Tidak ada state yang "undefined" — semua punya nilai awal yang eksplisit:

```yaml
# ✅ BENAR
user:
  data: null            # null = belum dimuat, bukan undefined
  loading: false        # false = tidak sedang loading
  error: null           # null = tidak ada error

# ❌ SALAH
user:
  data: User            # initial value tidak jelas
  loading: boolean      # boolean apa? true atau false?
```

### 3. Event Naming Convention
Format: `SCREAMING_SNAKE_CASE`, past-tense untuk hasil, imperative untuk trigger:

```
# Trigger events (user action atau system init)
LOAD_USER           # mulai fetch user
SUBMIT_FORM         # mulai submit form
RESET_FORM          # reset form ke initial state

# Result events (dari async operation)
LOAD_USER_SUCCESS   # fetch berhasil
LOAD_USER_ERROR     # fetch gagal
SUBMIT_FORM_SUCCESS
SUBMIT_FORM_ERROR

# Domain events (dari async push / websocket / event stream)
ORDER_CREATED       # event dari backend
PAYMENT_CONFIRMED
```

### 4. Setiap Transition Harus Deterministik
Dari state yang sama + event yang sama → selalu efek yang sama:

```yaml
# ✅ BENAR — deterministik
transitions:
  - event: LOAD_USER
    effects:
      - set user.loading = true
      - set user.error = null    # ← reset error sebelumnya
      - call loadUser

  - event: LOAD_USER_SUCCESS
    effects:
      - set user.data = payload.user
      - set user.loading = false

  - event: LOAD_USER_ERROR
    effects:
      - set user.error = payload.message
      - set user.loading = false
      - set user.data = null     # ← state jelas saat error
```

### 5. Race Condition Prevention

#### Double Submit
```yaml
# Guard: jangan allow SUBMIT saat sudah submitting
transitions:
  - event: SUBMIT_FORM
    guard: form.submitting == false   # ← hanya bisa trigger jika tidak sedang submit
    effects:
      - set form.submitting = true
      - call submitForm

  - event: SUBMIT_FORM_SUCCESS
    effects:
      - set form.submitting = false
      - dispatch FORM_SUBMITTED

  - event: SUBMIT_FORM_ERROR
    effects:
      - set form.submitting = false
      - set form.error = payload.message
```

#### Stale Request (jika user trigger load ulang sebelum request selesai)
```yaml
async_strategy:
  dedupe:
    enabled: true
    strategy: cancel_in_flight    # cancel request lama, proses yang terbaru
```

### 6. Form State Model
```yaml
states:
  <formName>:
    values:
      <fieldName>: <type>     # initial: "" untuk string, null untuk optional
    touched:                  # apakah user sudah interact dengan field
      <fieldName>: boolean    # initial: false
    validation_errors:        # per-field validation error
      <fieldName>: string | null   # initial: null
    submitting: boolean       # initial: false
    submit_error: string | null  # initial: null
    submit_success: boolean   # initial: false
```

## Prosedur

### Langkah 1 — Identifikasi Resource yang Perlu State
Dari user flow dan interface contract, list semua resource yang UI perlu track:
- Data yang di-fetch dari API
- Form yang perlu di-submit
- Stream/event yang diterima secara async

### Langkah 2 — Per Resource: Definisikan State Fields
1. Data field: apa yang disimpan, tipe datanya, nullable atau tidak.
2. `loading: boolean` — default: false.
3. `error: string | null` — default: null.
4. Field tambahan spesifik resource (contoh: `submitting`, `touched`, `pagination`).

### Langkah 3 — Identifikasi Semua Events
Dari setiap aksi user dan setiap async operation:
- Trigger event (user action → mulai operasi)
- Success event (operasi berhasil)
- Error event (operasi gagal)
- Domain event (push dari backend)

### Langkah 4 — Definisikan Semua Transitions
Untuk setiap event:
1. Apa guard condition-nya (jika ada)?
2. Apa efeknya terhadap state?
3. Apakah ada side effect (call binding, dispatch event lain)?

### Langkah 5 — Verifikasi Completeness
- [ ] Setiap resource memiliki success + error transition untuk setiap operasi async?
- [ ] Setiap form memiliki guard untuk double submit?
- [ ] Semua state memiliki initial value eksplisit?
- [ ] Tidak ada "atau nanti di-handle" — semua event punya handler?

## Guardrail

> ❌ JANGAN: Gunakan single global `isLoading` untuk semua operasi async.
> ✅ LAKUKAN: `loading` per resource — user bisa lihat mana yang loading mana yang tidak.

> ❌ JANGAN: Biarkan state `undefined` atau tanpa initial value.
> ✅ LAKUKAN: Semua state punya initial value — null, false, "", [], 0 sesuai tipe.

> ❌ JANGAN: Buat transition yang efeknya bergantung pada state lain yang tidak eksplisit.
> ✅ LAKUKAN: Setiap transition self-contained — efeknya bisa diprediksi hanya dari event + state saat ini.
