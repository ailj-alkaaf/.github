---
name: success-metrics
description: "Gunakan saat perlu mendefinisikan KPI yang meaningful, menentukan guardrail metrics, atau memberi tim arah evaluasi yang jelas. Trigger: KPI, success metric, guardrail, target performa, cara ukur, conversion rate, error rate."
argument-hint: "Deskripsikan tujuan produk dan konteks bisnis. Skill ini akan menghasilkan primary metric, secondary metrics, dan guardrails."
user-invocable: true
---
# Success Metric Definition

Tentukan KPI yang bermakna — bukan vanity metric. Beri tim arah evaluasi yang konkret.

## Kapan Digunakan
- Success criteria produk belum terdefinisi atau terlalu subjektif
- Tim tidak tahu kapan produk "berhasil"
- QA dan backend butuh target performa yang jelas

## Prosedur

1. Tentukan **primary success metric**: satu angka yang paling merepresentasikan keberhasilan.
2. Tentukan **secondary metrics**: 2–3 metrik pendukung yang menunjukkan health produk.
3. Tentukan **guardrail metrics**: batas yang tidak boleh dilanggar meski primary metric naik.
   - Contoh: error rate < 1%, p95 latency < 500ms, churn tidak naik > 5%
4. Untuk setiap metrik, isi:
   - Baseline saat ini (atau `[ASUMSI]` jika tidak ada data)
   - Target (dengan timeframe)
   - Cara ukur (tool, event, query)

## Guardrail

> ⚠️ Hindari metrik yang tidak bisa diukur: "user puas", "sistem scalable".
> ⚠️ Setiap metrik harus punya angka dan timeframe.
> ⚠️ Guardrail wajib ada — tanpa ini, optimasi primary metric bisa merusak hal lain.

## Output

```
### Success Metrics

**Primary**: [Metrik] — Baseline: [X] → Target: [Y] dalam [Z bulan] — Diukur via: [cara]

**Secondary**:
- [Metrik 2]: Baseline → Target — Diukur via: ...
- [Metrik 3]: Baseline → Target — Diukur via: ...

**Guardrails**:
- [Metrik]: tidak boleh > / < [threshold]
```
