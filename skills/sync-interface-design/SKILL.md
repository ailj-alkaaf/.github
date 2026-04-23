---
name: sync-interface-design
description: "Gunakan saat perlu mendefinisikan contract untuk komunikasi synchronous: REST dan gRPC. Mencakup endpoint definition, request/response schema, auth, error model, dan behavior. Trigger: REST contract, gRPC contract, endpoint definition, HTTP interface, sync communication."
argument-hint: "Berikan interaction flow (dari mana ke mana), protokol yang dipilih architect, dan DB contract yang relevan."
user-invocable: true
---
# Sync Interface Design

Definisikan contract komunikasi synchronous dengan presisi — setiap field, setiap error case, setiap behavior harus terdokumentasi. Consumer tidak boleh bertanya setelah membaca contract ini.

## Kapan Digunakan
- Saat mendefinisikan REST endpoint contract
- Saat mendefinisikan gRPC method contract
- Saat ada komunikasi request-response antar komponen

## Prinsip Desain Sync Interface

### 1. Protocol Selection
Keputusan REST vs gRPC **sudah dibuat oleh architect** — baca dari `architecture.md`. Jangan override tanpa justifikasi.

| Kondisi (dari architect) | Protocol |
|---|---|
| Internal service-to-service, high-frequency | Pertimbangkan gRPC |
| Public-facing atau browser consumer | REST |
| Streaming data | gRPC streaming |
| Simple CRUD operations | REST |

### 2. Resource Naming (REST)
```
# ✅ BENAR — noun, kebab-case, plural
POST   /v1/orders
GET    /v1/orders/{orderId}
PATCH  /v1/orders/{orderId}
DELETE /v1/orders/{orderId}
POST   /v1/orders/{orderId}/cancel   ← aksi non-CRUD

# ❌ SALAH
POST /v1/createOrder    ← verb di URL
POST /v1/order          ← singular
GET  /v1/getOrder/123   ← verb di URL
```

### 3. HTTP Method Semantics
| Method | Semantik | Idempotent? | Body? |
|--------|---------|-------------|-------|
| GET | Baca resource | ✅ Ya | Tidak |
| POST | Buat resource baru | ❌ Tidak (kecuali ada idempotency key) | Ya |
| PUT | Replace resource sepenuhnya | ✅ Ya | Ya |
| PATCH | Update partial | ❌ Tidak (umumnya) | Ya |
| DELETE | Hapus resource | ✅ Ya | Tidak |

### 4. Response Status Code yang Tepat
| Situasi | Code |
|---------|------|
| Resource berhasil dibuat | 201 Created |
| Operasi berhasil, ada body | 200 OK |
| Operasi berhasil, tidak ada body | 204 No Content |
| Request tidak valid (field salah, validasi gagal) | 400 Bad Request |
| Tidak terautentikasi | 401 Unauthorized |
| Terautentikasi tapi tidak punya akses | 403 Forbidden |
| Resource tidak ditemukan | 404 Not Found |
| Conflict (duplikat, state tidak sesuai) | 409 Conflict |
| Request terlalu besar | 413 Payload Too Large |
| Rate limit tercapai | 429 Too Many Requests |
| Server error | 500 Internal Server Error |
| Service dependency down | 503 Service Unavailable |

### 5. Error Response Format
Gunakan format konsisten untuk **semua** error response:

```json
{
  "error": {
    "code": "ORDER_NOT_FOUND",
    "message": "Order dengan ID yang diberikan tidak ditemukan",
    "details": {
      "order_id": "uuid-yang-diberikan"
    },
    "request_id": "uuid-untuk-tracing"
  }
}
```

Aturan:
- `code`: SCREAMING_SNAKE_CASE, spesifik bisnis (bukan `BAD_REQUEST`)
- `message`: human-readable, Bahasa Indonesia atau Inggris sesuai audience
- `details`: context tambahan yang membantu debugging
- `request_id`: wajib ada — untuk tracing di logs

### 6. Field Naming Convention
- REST JSON body: **camelCase** (`orderId`, `createdAt`)
- gRPC proto: **snake_case** (`order_id`, `created_at`)
- URL path params: **camelCase** (`/orders/{orderId}`)
- Query params: **snake_case** (`?sort_by=created_at`)

### 7. Pagination (jika ada list endpoint)
```yaml
request:
  - page: integer, default 1
  - page_size: integer, default 20, max 100

response:
  data: [...]
  pagination:
    current_page: integer
    page_size: integer
    total_items: integer
    total_pages: integer
```

## Prosedur

### Langkah 1 — Identifikasi Seluruh Interface yang Perlu Di-contract
List dari interaction flow:
- Semua pasangan (caller → callee) dengan protokol sync

### Langkah 2 — Per Interface: Tentukan Request Schema
Untuk setiap field di request:
1. Nama (ikuti convention di atas)
2. Tipe data (string, integer, uuid, number, boolean, array, object)
3. Required atau optional
4. Validasi yang berlaku (min/max length, format, enum values)
5. Semantik — apa artinya field ini secara bisnis

### Langkah 3 — Per Interface: Tentukan Response Schema
1. Success response: semua field yang dikembalikan + semantiknya
2. Error cases: **list semua kondisi error yang mungkin** — jangan hanya tulis 400/500

### Langkah 4 — Petakan ke DB Contract
Untuk setiap field di request/response yang berhubungan dengan data:
- Referensikan ke DB contract field yang sesuai
- Jika ada transformasi (misal: DB pakai snake_case, API pakai camelCase) — dokumentasikan

### Langkah 5 — Verifikasi Contract Completeness
- [ ] Semua field punya tipe dan deskripsi?
- [ ] Semua error case yang mungkin terdokumentasi?
- [ ] Auth requirement eksplisit?
- [ ] Behavior (idempotent, timeout) terdefinisi?
- [ ] DB field mapping tersedia?

## Guardrail

> ❌ JANGAN: Hanya dokumentasikan happy path — abaikan error cases.
> ✅ LAKUKAN: Setiap kondisi error yang mungkin harus ada di contract.

> ❌ JANGAN: Gunakan error code generik seperti `INVALID_REQUEST` untuk semua 400.
> ✅ LAKUKAN: Error code spesifik bisnis: `ORDER_ALREADY_CANCELLED`, `INSUFFICIENT_STOCK`.

> ❌ JANGAN: Buat endpoint yang melakukan lebih dari satu tanggung jawab bisnis.
> ✅ LAKUKAN: Satu endpoint = satu operasi bisnis yang kohesif.
