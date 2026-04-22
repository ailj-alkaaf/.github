---
name: change-publication
description: "Gunakan setelah surgical change atau hotfix untuk menghasilkan audit trail lengkap: changelog, contract diff summary, decision/assumption sync, dan memory update yang menjaga sistem tetap traceable. Trigger: publish change, changelog generator, audit trail, memory sync, decision log update, change report."
argument-hint: "Berikan hasil patch, classification, blast radius, contract diff, dan regression plan yang sudah final."
user-invocable: true
---
# Change Publication

Perubahan belum selesai sampai jejak perubahannya dipublikasikan. Publish berarti sistem bisa menjawab: apa yang berubah, kenapa, risikonya apa, dan apa yang harus dicek ulang.

## Kapan Digunakan
- Setelah hotfix atau surgical change selesai diimplementasikan
- Saat contract berubah atau behavior user-observable berubah
- Saat notulen, decision log, atau assumption log perlu disinkronkan

## Artefak yang Wajib Dihasilkan
- changelog
- contract diff summary
- decision / assumption sync note
- memory sync note
- verification summary

## Prosedur

### Langkah 1 — Tulis Changelog

```yaml
changelog:
  - "fixed login validation bug"
  - "updated API response format"
```

### Langkah 2 — Sinkronkan Decision dan Assumption
Jika perubahan membatalkan asumsi lama atau mengubah keputusan sebelumnya, catat eksplisit.

### Langkah 3 — Sinkronkan Memory
Jika perubahan signifikan, update `.github/memory/memories.md` sesuai format repo.

### Langkah 4 — Hasilkan Publish Bundle

```yaml
publish_bundle:
  changelog:
    - "..."
  contract_diff_included: true | false
  decision_log_update_required: true | false
  memory_sync_required: true | false
  verification_summary:
    tests_run:
      - "..."
    tests_not_run:
      - "..."
```

## Guardrail

> ❌ JANGAN: Tutup pekerjaan tanpa changelog.
> ✅ LAKUKAN: Semua perubahan harus traceable.

> ❌ JANGAN: Biarkan memory dan decision log stale setelah behavior berubah.
> ✅ LAKUKAN: Publish bundle harus menandai artefak mana yang ikut disinkronkan.