---
name: backend-contract-generation
description: "Gunakan saat perlu mengompilasi interface contract backend menjadi artefak yang executable dan menjadi source of truth implementasi: OpenAPI untuk REST dan proto untuk gRPC. Trigger: OpenAPI generation, gRPC proto generation, backend API spec, executable backend contract, compile contract."
argument-hint: "Berikan interface contract yang sudah final, protokol yang dipilih, dan DB contract yang relevan untuk field mapping."
user-invocable: true
---
# Backend Contract Generation

Jangan biarkan implementor menebak bentuk API dari narasi. Contract backend harus bisa dikonsumsi langsung sebagai artefak implementasi.

## Kapan Digunakan
- Saat interface contract sudah ada dan perlu dikompilasi menjadi OpenAPI atau proto
- Saat backend team butuh source of truth yang executable
- Saat frontend, QA, dan implementor perlu spesifikasi wire-level yang konsisten

## Aturan Inti
- Interface contract harus sudah ada. Jika belum ada, STOP.
- Jangan membuat endpoint atau method baru di luar contract.
- Protokol mengikuti keputusan yang sudah ada: REST tetap OpenAPI, gRPC tetap proto.

## Prosedur

### Langkah 1 — Verifikasi Input
- pastikan `contracts/api.*.md` tersedia
- pastikan versi contract eksplisit
- pastikan request, response, error, auth, dan behavior lengkap

### Langkah 2 — Kompilasi per Protokol
- REST -> OpenAPI path, schema, responses, auth, examples
- gRPC -> service, rpc method, messages, field numbers, error mapping

### Langkah 3 — Kaitkan ke Data dan Behavior
- referensikan field penting ke DB contract jika relevan
- pertahankan timeout, idempotency, dan error semantics dari contract sumber

## Format Output

```yaml
backend_contract_artifacts:
  rest:
    - file: openapi.<system-id>.yaml
      source_contracts:
        - api.<system-id>.<name>.v1.0
  grpc:
    - file: <service>.proto
      source_contracts:
        - api.<system-id>.<name>.v1.0
```

## Guardrail

> ❌ JANGAN: Membuat OpenAPI atau proto dari asumsi tanpa contract sumber.
> ✅ LAKUKAN: Kompilasi hanya dari contract yang sudah final.

> ❌ JANGAN: Ubah semantics error atau auth saat mengubah format.
> ✅ LAKUKAN: Pertahankan source of truth yang sama.