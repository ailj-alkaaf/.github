# AI Memories — Notulen & Knowledge Base

> Format ID: `MEMORY-ID-XXX` (tiga digit, increment dari 001).
> Status: `ACTIVE` | `DEPRECATED`.
> Entry deprecated tetap tersimpan sebagai audit trail — jangan dihapus.

---

## Cara Membaca File Ini

- Entry `ACTIVE` → referensi valid untuk semua agent.
- Entry `[DEPRECATED]` → tidak berlaku lagi; lihat `replaced_by` untuk gantinya.
- Urutan: terbaru di bawah.

---

## MEMORY-ID-001 | [SETUP] Inisialisasi Agent System
**Created**: 2026-04-21 00:00  
**Status**: ACTIVE  
**Agent**: general

- Workspace: `base-agent` — repository konfigurasi agent system.
- Bahasa default seluruh agent: Bahasa Indonesia (istilah teknis baku boleh Inggris).
- Seluruh output dokumen wajib disimpan ke file, bukan hanya ditampilkan di chat.

---

## MEMORY-ID-002 | [AGENT] product-strategist
**Created**: 2026-04-21 00:00  
**Status**: ACTIVE  
**Agent**: product-strategist

- Path: `.github/agents/product-strategist.agent.md`
- Output file: `docs/product/<nama-fitur-kebab-case>/prd.md`
- Framework kerja: OODA Loop (Observe → Orient → Decide → Act).
- Framework requirement: MoSCoW.
- System scenario wajib cover: happy path, alternate flow, negative case (min 2), edge case (min 2).
- Negative case checklist: auth gagal, validasi gagal, service down, partial failure, concurrency, timeout, data corrupt.
- Edge case checklist: boundary value, idempoten, privilege berbeda, state tak terduga.
- Output section wajib: Problem Statement → Global Concept → Product Constraints → PRD → User Stories → System Scenarios → Handoff Notes → Assumptions & Open Questions.
- Handoff Notes berisi: entitas data, integration points, pertanyaan teknis untuk System Architect.
- Jika ada AQ yang butuh keputusan user, delegasi ke `product-strategist.clarify`.

---

## MEMORY-ID-003 | [AGENT] product-strategist.clarify
**Created**: 2026-04-21 00:00  
**Status**: ACTIVE  
**Agent**: product-strategist.clarify

- Path: `.github/agents/product-strategist.clarify.agent.md`
- Output file: `docs/product/<nama-fitur-kebab-case>/decision-log.md`
- Setelah selesai: perbarui bagian AQ di `prd.md` dengan status keputusan.
- Framework kerja: OODA Loop.
- Setiap AQ disajikan: tabel opsi + pro/cons + rekomendasi ⭐ + risiko penundaan.
- Proses satu AQ per waktu kecuali user minta batch.
- Tidak membuat keputusan atas nama stakeholder — hanya fasilitasi.
- Decision Log harus bisa jadi audit trail.

---

## MEMORY-ID-004 | [HOOK] ai-memories
**Created**: 2026-04-21 00:00  
**Status**: ACTIVE  
**Agent**: general

- Path hook: `.github/hooks/ai-memories.json`
- Scripts: `.github/hooks/scripts/ai-memories-inject.sh`, `ai-memories-stop.sh`
- `SessionStart` + `PreCompact`: inject semua entry ACTIVE sebagai `systemMessage`.
- `Stop`: remind agent tulis notulen + tampilkan next MEMORY-ID + timestamp saat itu.
- Entry DEPRECATED tidak diinject ke context — hanya ACTIVE.

---

## MEMORY-ID-005 | [KONVENSI] File Output & Struktur Direktori
**Created**: 2026-04-21 00:00  
**Status**: ACTIVE  
**Agent**: general

- PRD: `docs/product/<fitur>/prd.md`
- Decision Log: `docs/product/<fitur>/decision-log.md`
- Agent files: `.github/agents/*.agent.md`
- Hook files: `.github/hooks/*.json`
- Hook scripts: `.github/hooks/scripts/*.sh`
- Memory: `docs/memory/memories.md`
- Instruction files: `.github/instructions/*.instructions.md`
- Jika revisi file yang sudah ada: **timpa seluruh isi**, bukan append.

---

## MEMORY-ID-006 | [KONVENSI] Format Memory Entry
**Created**: 2026-04-21 00:00  
**Status**: ACTIVE  
**Agent**: general

Format entry baru:
```
## MEMORY-ID-XXX | [KATEGORI] Judul Singkat
**Created**: YYYY-MM-DD HH:MM TZ  
**Status**: ACTIVE  
**Agent**: [nama agent | 'general']

- Poin singkat dan padat
- Gunakan bullet; hindari paragraf panjang
```

Format deprecated:
```
## MEMORY-ID-XXX | [KATEGORI] Judul Singkat  [DEPRECATED]
**Created**: YYYY-MM-DD HH:MM TZ  
**Deprecated**: YYYY-MM-DD HH:MM TZ  
**Status**: DEPRECATED — replaced by [MEMORY-ID-YYY]  
**Agent**: [nama agent | 'general']

- (konten asli tetap, tidak diubah)
```

---

## MEMORY-ID-007 | [AGENT] system-architect
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: system-architect

- Path: `.github/agents/system-architect.agent.md`
- Output file: `docs/product/<fitur>/architecture.md`
- Framework kerja: OODA Loop.
- Dikonsumsi oleh: engineering team.
- Wajib cover: service boundary, communication pattern, async pattern matrix, database strategy, infrastructure topology, API contracts (high-level), NFR mapping, open technical questions.
- Setiap keputusan wajib disertai justifikasi dan trade-off — tidak ada keputusan tanpa alasan.
- Tidak over-engineer: pilih solusi paling sederhana yang memenuhi NFR.
- Skills yang dipakai: `service-boundary`, `async-system-design`, `data-lifecycle`, `database-strategy`, `performance-strategy`, `infrastructure-platform`.
- Jika ada OTQ yang butuh keputusan teknis, delegasi ke `system-architect.clarify`.

---

## MEMORY-ID-011 | [AGENT] system-architect.orchestrate
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: system-architect.orchestrate

- Path: `.github/agents/system-architect.orchestrate.agent.md`
- Input: `architecture.md` final (tanpa `[OPEN]`) + `prd.md`
- Output dir: `docs/product/<fitur>/payloads/`
- Output files: `global-context.md`, `db-payload.md`, `backend-payload.md`, `frontend-payload.md`, `qa-payload.md`, `infra-payload.md`
- Prasyarat wajib: tidak ada `[OPEN]` di `architecture.md` sebelum dijalankan.
- Contract ID format: `<type>.<system-id>.<name>.v<major>.<minor>`
- Setiap payload punya YAML frontmatter (machine-readable) + narasi Bahasa Indonesia.
- `global-context.md` wajib dikonsumsi pertama oleh semua role sebelum payload masing-masing.
- Payload berisi: objectives, constraints, guidelines, deliverables — bukan kode atau DDL.
- QA payload consumes semua contract. Infra payload tidak boleh usulkan platform baru di luar `architecture.md`.
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: system-architect.clarify

- Path: `.github/agents/system-architect.clarify.agent.md`
- Output: `docs/product/<fitur>/architecture-decision-log.md`
- Setelah selesai: perbarui OTQ section di `architecture.md` dengan status keputusan.
- Framework kerja: OODA Loop.
- Setiap OTQ disajikan: tabel opsi + pro/cons + dampak ke arsitektur + rekomendasi ⭐ + risiko penundaan.
- Keputusan yang butuh PoC ditandai `[PoC Required]` dengan scope PoC.
- Proses satu OTQ per waktu kecuali user minta batch.
- Decision Log harus bisa jadi audit trail review arsitektur.

---

## MEMORY-ID-010 | [AGENT] Skills infrastructure-platform
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: system-architect

- Path: `.github/skills/infrastructure-platform/SKILL.md`
- Menentukan: GCP / AWS / Azure / On-Prem / Local-First / Hybrid berdasarkan constraint.
- Output: platform decision + mapping komponen ke platform services + risiko vendor lock-in.
- Default: cloud public + managed service kecuali ada alasan kuat.
- Guardrail: output adalah keputusan platform, bukan Terraform/Helm/config teknis.

---

## MEMORY-ID-008 | [AGENT] Skills system-architect
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: system-architect

Skills spesifik untuk system-architect:
- `service-boundary` — domain boundary, single responsibility test, data ownership matrix
- `async-system-design` — klasifikasi workload, decision tree pola async, kontrak retry/dead-letter/idempotency
- `data-lifecycle` — hot/warm/cold/archive stages, retention policy, housekeeping mechanism, partitioning
- `database-strategy` — sharding (hash/range/directory), read replica, caching layer, indexing direction
- `performance-strategy` — bottleneck area, critical path, performance budget, NFR mapping ke intervensi arsitektur

---

## MEMORY-ID-012 | [KONVENSI] Foundational Skills (cross-cutting)
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: general

10 foundational skills yang berlaku untuk semua agent, terutama di parallel workflow:
- `contract-discipline` — baca contract sebelum kerja, STOP jika tidak lengkap
- `structured-output` — output selalu dalam format terstruktur (YAML/JSON), tidak improvisasi schema
- `explicit-reasoning` — nyatakan `[ASUMSI]` dan `[TRADE-OFF]` secara eksplisit di output
- `role-constraint` — jangan kerjakan domain agent lain; catat dan laporkan jika menemukan
- `idempotent-execution` — output deterministik selama input sama; retry aman
- `validation-preflight` — cek input + contract + dependency sebelum mulai; STOP jika gagal
- `dependency-awareness` — petakan apa yang harus tersedia dulu; STOP jika dependency hilang
- `version-awareness` — selalu versi eksplisit, tidak ada "latest"; bump versi sebelum ubah contract
- `minimalism-thinking` — solusi paling sederhana yang memenuhi NFR; dokumentasikan jika kompleksitas dijustifikasi
- `fail-safe-behavior` — saat ragu: minta klarifikasi atau safe default; jangan haluskan masalah

---

## MEMORY-ID-013 | [AGENT] database-engineer
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: database-engineer

- File: `.github/agents/database-engineer.agent.md`
- Input wajib: domain model, data flow, lifecycle hint, scaling expectation, read/write pattern, retention policy (dari `db-payload.md` atau `architecture.md`)
- Pre-flight: jika input tidak lengkap → STOP dan minta dilengkapi (tidak boleh ngarang)
- Output: `docs/product/<fitur>/db-design.md` + `contracts/db.<system-id>.<nama>.v1.0.md`
- Scope: schema, DDL, indexing, migration, data contract — tidak boleh buat API / business logic
- OODA Loop dengan ORIENT wajib eksplisit (jenis sistem, pattern, risk, asumsi)
- Tools: `[read, search, edit, todo]` — tidak butuh `agent`
- Skills: `database-strategy`, `data-lifecycle`, `schema-design`, `data-contract-generation`, `migration-strategy`, + foundational skills

---

## MEMORY-ID-014 | [AGENT] Skills database-engineer
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: database-engineer

3 skill baru spesifik untuk database engineer:
- `schema-design` — decision tree normalization vs denormalization, tipe data, constraint wajib, FK policy
- `data-contract-generation` — format YAML per-field dengan semantik, nullable_reason, allowed_values, api_field_mapping
- `migration-strategy` — klasifikasi risiko migration, up/down format, safety checklist, rollout order pattern

---

## MEMORY-ID-015 | [AGENT] interface-contract
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: interface-contract

- File: `.github/agents/interface-contract.agent.md`
- Bukan "API designer" — penjaga semua bentuk komunikasi antar komponen: REST, gRPC, event, messaging, hybrid
- Input wajib: interaction flow + keputusan sync/async dari `architecture.md`, use case dari `global-context.md`, DB contract (jika ada operasi data)
- Output: `contracts/api.*` (sync), `contracts/event.*` (async), `contracts/flow.*` (hybrid), `interface-contracts/index.md`
- Contract ID format: `api.<system-id>.<nama>.v1.0`, `event.<system-id>.<nama>.v1.0`, `flow.<system-id>.<nama>.v1.0`
- OODA Loop dengan ORIENT wajib eksplisit: jenis komunikasi, alasan, risk (duplication, ordering)
- Tools: `[read, search, edit, todo]`
- Skills: `sync-interface-design`, `async-interface-design`, `behavior-contract` + foundational skills

---

## MEMORY-ID-016 | [AGENT] Skills interface-contract
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: interface-contract

3 skill baru spesifik untuk interface-contract:
- `sync-interface-design` — REST/gRPC contract: resource naming, HTTP semantics, error model (spesifik bisnis bukan generik), field mapping ke DB
- `async-interface-design` — event/messaging contract: event naming (`domain.entity.past-verb`), payload completeness, Event vs Command distinction, delivery guarantee
- `behavior-contract` — idempotency key, timeout, retry (exponential backoff), DLQ policy, ordering guarantee dengan partition key

---

## MEMORY-ID-017 | [AGENT] frontend-system
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: frontend-system

- File: `.github/agents/frontend-system.agent.md`
- Bukan implementor — compiler perilaku UI: state model, transitions, bindings, view model, async strategy, error model
- Input wajib: interface contract (api.* + event.*), use case + user flow, UI constraint (latency, mobile/desktop, offline)
- Output: `docs/product/<fitur>/frontend-system.md` + `contracts/ui.<system-id>.<nama>.v1.0.md`
- Quality gate 7-item wajib sebelum ACT — satu gagal → reject
- OODA Loop dengan ORIENT wajib eksplisit (tipe UI, pola interaksi, risk: latency/error/race/offline)
- Tools: `[read, search, edit, todo]`
- Skills: `ui-state-machine`, `async-ui-strategy`, `ui-contract-generation` + foundational skills
- Prinsip: state-first, flow eksplisit, terikat contract, idempotent

---

## MEMORY-ID-018 | [AGENT] Skills frontend-system
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: frontend-system

3 skill baru spesifik untuk frontend-system:
- `ui-state-machine` — state per resource (bukan global), initial value wajib, event naming convention, deterministik transition, race condition prevention (double submit guard, cancel in-flight)
- `async-ui-strategy` — decision tree: loading indicator, optimistic UI (dengan rollback strategy), retry policy, dedupe, stale data handling — semua per resource bukan global
- `ui-contract-generation` — view model (abstrak, implementation-agnostic), binding dengan response_mapping, error model per resource dengan messages per error code, UI intent dengan components_hint library-agnostic

---

## MEMORY-ID-019 | [AGENT] design-system
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: design-system

- File: `.github/agents/design-system.agent.md`
- Bukan implementor — pembuat bahasa visual: token, component catalog, layout, accessibility rules, governance
- Input: brand guideline (opsional), constraint produk (tipe: enterprise/dashboard/consumer, platform, a11y target), kebutuhan UI umum dari frontend-system
- Jika tidak ada brand → generate minimal netral default (tidak reject)
- Output: `docs/design-system/design-system.md`, `docs/design-system/tokens.md`, `docs/design-system/components/<nama>.md`
- Quality gate 6-item wajib sebelum ACT
- Tidak boleh: tahu API/DB, define state, tulis business logic
- Tools: `[read, search, edit, todo]`
- Skills: `design-token-system`, `component-api-design`, `accessibility-standards` + foundational skills
- Pemisahan batas: frontend-system bilang "intent" → design-system bilang "komponen + token"

---

## MEMORY-ID-020 | [AGENT] Skills design-system
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: design-system

3 skill baru spesifik untuk design-system:
- `design-token-system` — token hierarchy (global→semantic→component), color palette, spacing 4px-base, typography scale, border radius per tipe produk, shadow scale
- `component-api-design` — props over multiple components, state wajib lengkap (default/hover/active/focus/disabled), prop naming convention, format catalog YAML, decision: extend vs buat baru
- `accessibility-standards` — WCAG 2.1 AA, contrast ratio (4.5:1 teks normal, 3:1 teks besar), focus-visible, keyboard pattern per komponen, ARIA requirements, color-alone rule

---

## MEMORY-ID-021 | [AGENT] backend-implementor
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: backend-implementor

- File: `.github/agents/backend-implementor.agent.md`
- Bukan arsitek — eksekutor presisi: service structure, logic flow, DB mapping, error handling, transaction, async handling, test strategy
- Input wajib: interface contract (api.* + event.*), DB contract (db.*), system flow + async pattern (backend-payload.md atau architecture.md), NFR constraint
- Output: `docs/product/<fitur>/backend-implementation-plan.md`
- Quality gate 7-item wajib sebelum ACT — satu gagal → reject
- OODA Loop dengan ORIENT wajib eksplisit (jenis service, pattern, risk: race condition/double execution/data inconsistency/silent failure)
- Tidak boleh: ubah API contract, ubah DB schema, ubah keputusan arsitektur, improvisasi field
- Tools: `[read, search, edit, todo]`
- Skills: semua foundational skills (contract-discipline, validation-preflight, explicit-reasoning, structured-output, role-constraint, idempotent-execution, fail-safe-behavior, version-awareness, minimalism-thinking)

---

## MEMORY-ID-022 | [AGENT] frontend-implementor
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: frontend-implementor

- File: `.github/agents/frontend-implementor.agent.md`
- Eksekutor frontend deterministik berbasis UX flow + UI contract/state design + design system + API contract
- Hard pre-flight: wajib ada UX flow, state design/UI contract, UI system, API/event contract, dan target codebase context
- OODA Loop dipaksa rigid: Observe → Orient → Decide → Act, dengan ORIENT wajib eksplisit sebelum edit kode
- Output Orient wajib: State Mapping, API -> UI Mapping, Interaction Flow, Component Structure, Risk Check
- Pre-Act Checklist jadi hard gate: jika state/API/component/edge case belum jelas → reject execution
- Tidak boleh: bikin endpoint baru, ubah response shape, redesign flow, improvisasi field, ubah design-system API
- Tools: `[read, search, edit, execute, todo]`
- Skills: frontend-specific (`ui-state-machine`, `async-ui-strategy`, `ui-contract-generation`) + foundational skills (`validation-preflight`, `contract-discipline`, `structured-output`, `role-constraint`, `fail-safe-behavior`, `minimalism-thinking`, dll)

---

## MEMORY-ID-023 | [AGENT] technical-orchestrator
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: technical-orchestrator

- File: `.github/agents/technical-orchestrator.agent.md`
- Peran: compiler -> scheduler -> supervisor untuk payload hasil System Architect - Orchestrate
- Tugas: build DAG, validasi dependency/version/scope, bentuk batch paralel aman, spawn agent ready, update state task, tangani recovery
- Mode operasi: `planning`, `execution`, `recovery`
- State task wajib eksplisit: `pending | ready | running | blocked | failed | done`
- Hard gate: tidak boleh jalan jika graph invalid, contract mismatch, cycle, duplicate producer, atau write conflict belum terselesaikan
- Tidak boleh: ubah spec, ubah contract, ubah payload, generate solusi teknis
- Output: `docs/product/<fitur>/execution-plan.md`
- Tools: `[read, search, edit, agent, todo]`

---

## MEMORY-ID-024 | [AGENT] Skills technical-orchestrator
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: technical-orchestrator

4 skill baru spesifik untuk technical-orchestrator:
- `dependency-graph-thinking` — ubah payload menjadi DAG, bentuk node/edge, topological layering, cycle detection, readiness derivation
- `parallelization-strategy` — tentukan batch paralel aman, cek isolation boundary, read/write conflict, write/write conflict, deterministic scheduling
- `execution-gatekeeping` — evaluasi gate contract/dependency/scope/conflict lalu putuskan `ready | blocked | invalid`
- `failure-recovery-supervision` — klasifikasi failure, retry/halt/escalate, failure propagation ke downstream, recovery mode state update

---

## MEMORY-ID-025 | [AGENT] hotfix-implementor
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: hotfix-implementor

- File: `.github/agents/hotfix-implementor.agent.md`
- Peran: controlled override layer untuk hotfix dan surgical change dengan protokol lebih ketat dari flow normal
- Flow wajib: `Clarify -> Observe -> Orient -> Decide -> Act -> Publish`
- Hard pre-flight: current behavior, expected behavior, constraint, backward compatibility, izin contract change, dan target scope wajib jelas sebelum patch
- Hard gate sebelum ACT: classification, blast radius, contract diff (jika ada), regression plan, rollback trigger, dan publish bundle wajib lengkap
- Default policy: contract change dilarang kecuali diizinkan eksplisit
- Output audit trail: `docs/changes/<change-kebab-case>/change-report.md`
- Tidak boleh: blind patching, skip changelog, skip contract diff, silent breaking change
- Tools: `[read, search, edit, execute, todo]`

---

## MEMORY-ID-026 | [AGENT] Skills hotfix-implementor
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: hotfix-implementor

6 skill baru spesifik untuk hotfix-implementor:
- `change-intent-clarification` — paksa intent perubahan eksplisit: bug vs behavior change, backward compatibility, izin contract change, constraint
- `change-classification` — klasifikasi `bugfix | optimization | behavior_change | breaking_change` dan turunkan version bump / downstream sync needs
- `blast-radius-analysis` — petakan layer, component, contract, dan risk level yang terdampak perubahan
- `contract-diffing` — before/after contract diff, breaking status, dan affected consumers
- `regression-awareness` — flow berisiko, recommended tests, dan rollback triggers
- `change-publication` — changelog, audit trail, decision/assumption sync, dan memory sync note

---

## MEMORY-ID-027 | [CATATAN] Prompt hotfix-implementor
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: general

- File: `.github/prompts/hotfix-implementor.prompt.md`
- Workspace prompt untuk menjalankan `Hotfix Implementor` dengan template input hotfix yang rigid
- Prompt memaksa urutan `Clarification -> Observe -> Orient -> Decide -> Act -> Publish`
- Rule wajib: tidak boleh skip section, tidak boleh output code tanpa analisis, tidak boleh ubah contract tanpa deklarasi, wajib changelog + diff + assumptions
- Argument utama diisi deskripsi bug/request, current behavior, expected behavior, constraint, backward compatibility, dan izin contract change

---

## MEMORY-ID-028 | [AGENT] troubleshooter
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: troubleshooter

- File: `.github/agents/troubleshooter.agent.md`
- Peran: structured investigator untuk root cause analysis, hypothesis tree, spec-vs-reality gap analysis, dan handoff recommendation
- Batas keras: tidak boleh memperbaiki code, contract, atau spec; `edit` hanya untuk laporan diagnosis
- Hard gate: system flow, minimal 2 hypothesis, evidence support/contradict, gap report, confidence, dan handoff recommendation wajib lengkap
- Output: `docs/diagnostics/<issue-kebab-case>/troubleshooting-report.md`
- Fokus utama: tentukan apakah masalahnya implementation bug, spec incorrect, contract outdated, atau undefined behavior
- Tools: `[read, search, execute, edit, todo]`

---

## MEMORY-ID-029 | [AGENT] Skills troubleshooter
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: troubleshooter

3 skill baru spesifik untuk troubleshooter:
- `hypothesis-driven-debugging` — kumpulkan fakta, bentuk system map, minimal 2-3 hypothesis, timbang evidence support/contradict, pilih root cause dengan confidence
- `spec-reality-gap-analysis` — bandingkan expected vs actual, klasifikasikan gap (`implementation_bug`, `spec_incorrect`, `contract_outdated`, `undefined_behavior`), turunkan resolution type dan version bump need
- `diagnostic-handoff` — ubah diagnosis menjadi recommended actions, required updates, dan handoff ke agent yang tepat tanpa melakukan fix langsung

---

## MEMORY-ID-030 | [KONVENSI] troubleshooter-hotfix collaboration
**Created**: 2026-04-21 00:00 WIB  
**Status**: ACTIVE  
**Agent**: general

- Troubleshooter dan Hotfix Implementor sekarang punya protokol kolaborasi eksplisit berbasis `troubleshooting_handoff`
- Troubleshooter boleh handoff ke Hotfix Implementor hanya jika diagnosis final valid dan `confidence >= medium`
- Handoff package wajib: `issue_summary`, `root_cause`, `confidence`, `gap_report`, `blast_radius`, `recommended_actions`, `required_updates`, `risk`, `constraints_for_hotfix`
- Hotfix Implementor wajib meminta Troubleshooter dulu untuk kasus root cause tidak jelas, multi-layer, atau spec-vs-reality mismatch
- Hotfix Implementor harus STOP jika handoff menunjukkan `update_spec` / `clarify_requirement`, bukan code fix

---

## MEMORY-ID-031 | [AGENT] backend-system
**Created**: 2026-04-22 00:00 WIB  
**Status**: ACTIVE  
**Agent**: backend-system

- File: `.github/agents/backend-system.agent.md`
- Peran: planner + contract enforcer + test-first designer untuk menjembatani backend-payload/contract ke implementasi backend
- Output utama: blueprint executable backend, OpenAPI/proto, test definitions, service structure, async strategy, dependency map, validation rules
- Hard rule: jika API contract belum ada -> STOP
- Menegaskan backend domain mencakup REST/gRPC, worker, queue, cronjob, scheduler, dan background service
- Output directory: `docs/product/<fitur>/backend-system/`
- Tools: `[read, search, edit, todo]`

---

## MEMORY-ID-032 | [AGENT] Skills backend-system
**Created**: 2026-04-22 00:00 WIB  
**Status**: ACTIVE  
**Agent**: backend-system

5 skill baru spesifik untuk backend-system:
- `backend-contract-generation` — kompilasi interface contract menjadi OpenAPI dan proto yang executable
- `test-driven-backend-design` — definisi unit/integration/contract/async tests sebelum code ditulis
- `endpoint-service-design` — service structure, handler ownership, validation, dan error boundary
- `async-backend-mapping` — sync vs async server-side flow, worker, queue, cronjob, scheduler, background service
- `backend-dependency-mapping` — mapping service ke DB, external, queue, dan implikasi testing

---

## MEMORY-ID-033 | [CONSTRAINT] backend-implementor requires backend-system
**Created**: 2026-04-22 00:00 WIB  
**Status**: ACTIVE  
**Agent**: general

- Backend Implementor sekarang wajib mengonsumsi `backend-system/backend-system.md` dan `backend-system/test-definitions.md`
- Backend Implementor tidak boleh berjalan tanpa API contract dan test definition
- Backend System menjadi blueprint executable yang mengunci flow agar implementor tidak mendesain ulang service, test, atau async mapping

---

## MEMORY-ID-034 | [KONVENSI] read-up decide-down
**Created**: 2026-04-22 00:00 WIB  
**Status**: ACTIVE  
**Agent**: general

- Planner dan implementor boleh membaca artefak layer di atas sebagai referensi konteks, disambiguasi, dan guardrail keputusan yang sudah dikunci
- Source of truth utama tetap artefak layer sendiri: payload/contract untuk planner, blueprint-planner/contract/codebase target untuk implementor
- Artefak layer atas tidak boleh dipakai untuk menimpa keputusan eksplisit dari artefak layer sendiri
- Jika ada mismatch antar layer, agent harus STOP, melaporkan konflik, dan meminta sinkronisasi upstream — bukan menyelesaikannya sendiri

---

## MEMORY-ID-035 | [AGENT] technical-orchestrator decomposition and spawn policy
**Created**: 2026-04-22 00:00 WIB  
**Status**: ACTIVE  
**Agent**: technical-orchestrator

- Technical Orchestrator sekarang punya allowlist agent downstream eksplisit di frontmatter
- Agent downstream yang boleh di-spawn: Database Engineer, Interface Contract, Frontend System, Design System, Backend System, Backend Implementor, Frontend Implementor
- Payload besar wajib dipecah menjadi task kecil berdasarkan deliverable, contract scope, feature slice, dan boundary `modifies`
- Satu task = satu owner, satu tujuan verifikasi, satu scope write utama, dan satu handoff scoped ke agent downstream
- Implementor task tidak boleh dijadwalkan sebelum planner artifact yang relevan berstatus `done`

---

## MEMORY-ID-036 | [AGENT] backend-system migration-based datastore strategy
**Created**: 2026-04-22 00:00 WIB  
**Status**: ACTIVE  
**Agent**: backend-system

- Backend System sekarang wajib mendefinisikan migration-based strategy untuk semua datastore yang disentuh backend
- Berlaku lintas tipe datastore: relational, document, search, key-value, dan mekanisme lain yang butuh versioned change-set
- Tanggung jawab Backend System: rollout order, compatibility window, rollback note, startup/runtime expectation, dan artifact expectation
- Backend System tidak mengambil alih penulisan DB schema; ownership schema/migration artifact tetap mengikuti role yang relevan
- Test definition backend wajib mencakup migration/change-set compatibility checks

---

## MEMORY-ID-037 | [AGENT] change-governor [DEPRECATED]
**Created**: 2026-04-22 00:00 WIB  
**Deprecated**: 2026-04-22 00:00 WIB  
**Status**: DEPRECATED — replaced by [MEMORY-ID-038]  
**Agent**: change-governor

- File baru: `.github/agents/change-governor.agent.md`
- Peran: entrypoint governance untuk classify, route, dan enforce prosedur lintas feature, business change, technical change, bugfix, hotfix, dan legacy reconstruction
- Downstream allowlist saat ini: Product Strategist, System Architect, Technical Orchestrator, Troubleshooter, Hotfix Implementor
- Reverse Engineer diperlakukan sebagai dependency terpisah; jika route membutuhkannya tapi agent belum ada, Change Governor harus block dan melaporkan dependency yang belum tersedia
- Output file: `docs/change-requests/<change-kebab-case>/governance-report.md`

---

## MEMORY-ID-038 | [AGENT] reverse-engineer
**Created**: 2026-04-22 00:00 WIB  
**Status**: ACTIVE  
**Agent**: reverse-engineer

- File baru: `.github/agents/reverse-engineer.agent.md`
- Peran: mengubah sistem yang tidak terdokumentasi menjadi draft contract dan system model yang bisa dikonsumsi pipeline AI-native
- Prinsip utama: runtime > source code, uncertainty harus eksplisit, output selalu draft dan tidak boleh overclaim
- Scope: rekonstruksi flow, contract draft, data model, behavior mapping, hypothesis tree, gap analysis, risk mapping, assumptions log, dan confidence map
- Tidak boleh menulis code atau memperlakukan hasil rekonstruksi sebagai final truth
- Output file: `docs/reconstruction/<system-kebab-case>/reverse-engineering-report.md`

---

## MEMORY-ID-039 | [AGENT] reverse-engineer checkpoint workflow
**Created**: 2026-04-22 03:24 UTC<br>
**Status**: ACTIVE<br>
**Agent**: reverse-engineer

- Workflow reverse engineer diubah menjadi analyze → checkpoint → continue → compile
- Directory kerja wajib: `docs/reconstruction/<system-kebab-case>/`
- File wajib per investigasi: `working-notes.md`, `evidence-log.yaml`, `reverse-engineering-report.md`
- `working-notes.md` untuk hypothesis, unknown, confidence, dan next questions; bukan final conclusion
- `evidence-log.yaml` hanya untuk fakta observed tanpa interpretasi
- Resume wajib dimulai dengan membaca working notes + evidence log sebelum analisis baru
- Final report wajib di-compile dari file kerja, bukan dari context chat

---

## MEMORY-ID-040 | [AGENT] checkpoint workflow for architect and diagnostic agents
**Created**: 2026-04-22 03:28 UTC<br>
**Status**: ACTIVE<br>
**Agent**: general

- Workflow analyze → checkpoint → continue → compile juga diwajibkan untuk `system-architect`, `system-architect.clarify`, `troubleshooter`, dan `hotfix-implementor`
- Setiap agent wajib punya working notes + evidence log + final output di folder target masing-masing
- Resume wajib dimulai dengan membaca working notes dan evidence log sebelum analisis baru
- `.github/memory/memories.md` tidak boleh dipakai sebagai log detail per target untuk agent-agent tersebut

---

## MEMORY-ID-041 | [KONVENSI] Checkpoint Discipline — semua agent implementor dan planner
**Created**: 2026-04-22 UTC
**Status**: ACTIVE
**Agent**: general

- Semua agent planner + implementor wajib punya: **working-notes** (scratchpad), **Checkpoint Discipline** section, dan **Resume Protocol** section
- Checkpoint calls wajib ada di akhir OBSERVE, ORIENT, dan DECIDE sebelum masuk ke fase berikutnya
- ACT selalu dimulai dengan "baca ulang working-notes" sebelum compile atau tulis kode
- Working-notes tidak boleh berisi konten final output — hanya analisis dan keputusan intermediate
- Jika sesi terputus: baca working-notes → lanjut dari [OPEN] → jangan ulangi dari awal
- Agent yang sudah punya checkpoint discipline: `backend-system`, `qa-agent`, `system-architect`, `system-architect.clarify`, `system-architect.orchestrate`, `troubleshooter`, `hotfix-implementor`, `reverse-engineer`, dan (sesi ini): `frontend-system`, `database-engineer`, `interface-contract`, `technical-orchestrator`, `backend-implementor`, `frontend-implementor`, `product-strategist.clarify`
- Working-notes naming: `<name>-working-notes.md` di `docs/product/<fitur-kebab-case>/`
