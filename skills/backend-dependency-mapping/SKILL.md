---
name: backend-dependency-mapping
description: "Gunakan saat perlu memetakan dependency backend secara eksplisit: service ke DB, cache, external service, queue, worker, atau internal module agar implementasi dan testing tidak berjalan dengan asumsi tersembunyi. Trigger: backend dependency map, service to DB, service to external, backend dependency, integration dependency, server dependency mapping."
argument-hint: "Berikan service structure, DB contract, external integrations, dan async components yang digunakan backend."
user-invocable: true
---
# Backend Dependency Mapping

Dependency backend harus kelihatan jelas sebelum implementasi dimulai. Jika tidak, implementor akan menebak dan test akan timpang.

## Kapan Digunakan
- Saat backend blueprint perlu memetakan seluruh integration point
- Saat perlu membedakan dependency wajib vs opsional
- Saat perlu menyiapkan test strategy berbasis dependency

## Prosedur

### Langkah 1 — Petakan Service ke Dependency
- DB / repository
- cache
- external API / provider
- queue / topic
- worker / scheduler

### Langkah 2 — Nyatakan Direction dan Risk

```yaml
dependency_map:
  - service: auth_service
    depends_on:
      - type: database
        target: db.auth-service.users.v1.0
      - type: external
        target: notification-provider
```

### Langkah 3 — Kaitkan ke Testing
Setiap dependency harus punya implikasi test:
- mock/stub
- integration test
- failure path

## Format Output

```yaml
dependency_map:
  - service: <service>
    depends_on: []
    test_implications: []
```

## Guardrail

> ❌ JANGAN: Menyembunyikan dependency penting di bawah istilah generik seperti "helper" atau "utils".
> ✅ LAKUKAN: Nyatakan target dependency dan tipe integrasinya secara eksplisit.