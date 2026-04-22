---
name: endpoint-service-design
description: "Gunakan saat perlu menerjemahkan backend flow dan contract menjadi struktur service, endpoint ownership, handler responsibility, validation boundary, dan error responsibility yang siap diimplementasikan. Trigger: endpoint design, service design, handler responsibility, backend blueprint, service structure, validation rule."
argument-hint: "Berikan backend payload, contract API/event, dan constraint arsitektur yang harus dijaga."
user-invocable: true
---
# Endpoint Service Design

Tujuannya bukan mendesain ulang arsitektur, tapi menyiapkan pembagian tanggung jawab yang cukup presisi agar implementor tidak perlu menebak flow.

## Kapan Digunakan
- Saat perlu menentukan service structure dan tanggung jawab handler
- Saat contract sudah ada tetapi implementasi boundary belum cukup konkret
- Saat perlu menentukan validation dan error handling per handler

## Prosedur

### Langkah 1 — Petakan Ownership
- endpoint dimiliki service mana
- handler melakukan apa
- apa yang tetap di service layer vs adapter

### Langkah 2 — Tentukan Responsibility

```yaml
service_structure:
  - service: auth_service
    handlers:
      - login_handler
    responsibility:
      - authenticate credentials
      - issue session token
```

### Langkah 3 — Kunci Validation dan Error Boundary
- input validation
- business rule check
- dependency error mapping

## Format Output

```yaml
service_structure:
  - service: <service>
    handlers: []
    responsibility: []

validation_rules:
  - handler: <handler>
    rules: []

error_handling:
  - handler: <handler>
    errors: []
```

## Guardrail

> ❌ JANGAN: Memindahkan keputusan arsitektur dari System Architect ke agent ini.
> ✅ LAKUKAN: Hanya konkretkan blueprint teknis backend di dalam boundary yang sudah ditetapkan.