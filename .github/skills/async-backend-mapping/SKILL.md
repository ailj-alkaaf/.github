---
name: async-backend-mapping
description: "Gunakan saat perlu memetakan seluruh eksekusi backend yang tidak berhenti di request-response: job queue, worker, cron, scheduler, event listener, dan background service. Trigger: backend async mapping, worker mapping, cronjob design, background service, queue job, event listener, server-side async."
argument-hint: "Berikan backend flow, async decision dari architecture, dan interface/event contract yang relevan."
user-invocable: true
---
# Async Backend Mapping

Backend bukan hanya API. Backend juga mencakup worker, queue, scheduler, cronjob, dan background service yang menjalankan logic di server side.

## Kapan Digunakan
- Saat perlu memetakan proses sync vs async di backend
- Saat perlu menetapkan owner, trigger, retry, dan idempotency untuk job/background task
- Saat implementor butuh daftar worker dan scheduled task yang harus ada

## Prosedur

### Langkah 1 — Inventarisasi Semua Proses Server-Side
- request/response handlers
- worker jobs
- event listeners
- cron/scheduler
- background service

### Langkah 2 — Klasifikasikan

```yaml
async_tasks:
  - name: send_email_job
    type: queue_job
    trigger: user_registered
    retry: 3x exponential_backoff
    idempotent: true
```

### Langkah 3 — Kunci Kontrak Eksekusi
- trigger
- payload minimum
- retry / dead letter expectation
- idempotency
- owner service

## Format Output

```yaml
async_strategy:
  sync_flows: []
  async_tasks: []
  scheduled_tasks: []
  background_services: []
```

## Guardrail

> ❌ JANGAN: Menganggap backend hanya API request/response.
> ✅ LAKUKAN: Masukkan worker, cronjob, scheduler, dan background service ke blueprint backend.