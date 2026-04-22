---
name: infrastructure-platform
description: "Gunakan saat perlu menentukan platform deployment (GCP, AWS, Azure, on-prem, local-first, hybrid), memilih managed service vs self-hosted, atau mengevaluasi trade-off antar cloud provider dalam konteks arsitektur. Trigger: cloud, GCP, AWS, Azure, on-prem, local-first, managed service, Kubernetes, deployment platform, infra strategy."
argument-hint: "Deskripsikan sistem yang akan di-deploy, constraint infra yang diketahui, dan preferensi platform jika ada."
user-invocable: true
---
# Infrastructure Platform Strategy

Tentukan platform dan strategi deployment yang tepat berdasarkan constraint, skala, dan karakteristik sistem — bukan berdasarkan preferensi vendor.

## Kapan Digunakan
- Platform deployment belum ditentukan
- Perlu memilih antara cloud provider, on-prem, atau hybrid
- Perlu menentukan managed service vs self-hosted untuk komponen tertentu
- Ada constraint regulasi data yang memengaruhi pilihan platform

## Platform Overview

### ☁️ Cloud Public

| Provider | Keunggulan | Pertimbangkan Jika |
|---|---|---|
| **GCP** | BigQuery, Kubernetes (GKE terbaik), ML/AI tooling, global network | Data analytics berat, ML workload, sudah di Google ecosystem |
| **AWS** | Ekosistem terlengkap, mature services, market share terbesar | Butuh ekosistem terluas, tim sudah familiar, vendor lock-in bisa diterima |
| **Azure** | Integrasi Microsoft stack, hybrid cloud terbaik, enterprise AD | Sudah pakai Microsoft stack (Office 365, AD), enterprise requirement |

### 🏢 On-Premises
- **Kapan dipilih**: regulasi ketat (data tidak boleh keluar negeri), kontrol penuh dibutuhkan, volume sangat besar dan biaya cloud tidak terjustifikasi.
- **Trade-off**: CapEx tinggi, butuh tim ops, scaling manual, upgrade hardware.

### 💻 Local-First
- **Kapan dipilih**: aplikasi yang harus berjalan tanpa internet (offline-first), edge computing, deployment di perangkat pengguna.
- **Trade-off**: sync complexity, conflict resolution, distribusi update sulit.

### 🔀 Hybrid / Multi-Cloud
- **Kapan dipilih**: sebagian data harus on-prem (regulasi), tapi workload bisa cloud; atau ingin menghindari single vendor lock-in.
- **Trade-off**: complexity network, latency antar environment, operasi lebih kompleks.

---

## Prosedur

### Langkah 1 — Identifikasi Constraint Platform
Jawab pertanyaan berikut sebelum menentukan platform:

| Pertanyaan | Implikasi |
|---|---|
| Apakah ada regulasi yang melarang data keluar negeri atau ke cloud? | On-prem atau cloud region lokal |
| Apakah ada existing infra yang harus diintegrasikan? | Hybrid atau provider yang kompatibel |
| Berapa budget infra per bulan? | Cloud vs on-prem cost model |
| Apakah tim punya expertise di platform tertentu? | Kurangi learning curve |
| Apakah ada SLA availability yang tinggi (> 99.9%)? | Multi-AZ, managed services |
| Apakah ada kebutuhan offline / edge? | Local-first consideration |

### Langkah 2 — Tentukan Deployment Model

```
Ada regulasi data ketat?
├── Ya → Data harus on-prem / private cloud
│         ├── Ada budget ops tim? → On-prem full
│         └── Tidak → Private cloud / colocation
└── Tidak → Cloud public
              ├── Ada existing platform? → Ikuti existing (hindari multi-cloud kecuali ada alasan)
              └── Tidak → Evaluasi GCP / AWS / Azure berdasarkan workload
```

### Langkah 3 — Tentukan Managed Service vs Self-Hosted

Untuk setiap komponen infra (database, queue, cache, search, storage), evaluasi:

| Komponen | Managed Service | Self-Hosted | Pilih Managed Jika |
|---|---|---|---|
| Database | Cloud SQL, RDS, Atlas | PostgreSQL, MySQL | Tim kecil, tidak mau kelola backup/HA sendiri |
| Queue | Cloud Pub/Sub, SQS, Azure SB | RabbitMQ, Kafka | Throughput moderat, tidak butuh tuning mendalam |
| Cache | Memorystore, ElastiCache | Redis self-hosted | Prioritas availability, tim tidak mau kelola cluster |
| Search | Elasticsearch Service | Elasticsearch self | Volume besar, butuh tuning, punya ops kapabilitas |
| Object Storage | GCS, S3, Azure Blob | MinIO | Hampir selalu managed kecuali on-prem |

> **Default**: pilih managed service kecuali ada alasan kuat (cost di scale besar, control requirement, regulasi).

### Langkah 4 — Petakan Komponen ke Platform Services

Setelah platform dipilih, petakan setiap komponen arsitektur ke layanan konkret platform tersebut:

**GCP Mapping:**
| Komponen | GCP Service |
|---|---|
| Container orchestration | GKE |
| Relational DB | Cloud SQL |
| NoSQL / Document | Firestore / Bigtable |
| Queue / Pub-Sub | Cloud Pub/Sub |
| Cache | Memorystore (Redis) |
| Object Storage | Cloud Storage (GCS) |
| CDN | Cloud CDN |
| Serverless | Cloud Run / Cloud Functions |
| Job Scheduler | Cloud Scheduler + Cloud Tasks |
| Monitoring | Cloud Monitoring + Cloud Logging |

**AWS Mapping:**
| Komponen | AWS Service |
|---|---|
| Container orchestration | EKS / ECS |
| Relational DB | RDS / Aurora |
| NoSQL | DynamoDB |
| Queue | SQS / SNS / EventBridge |
| Cache | ElastiCache (Redis) |
| Object Storage | S3 |
| CDN | CloudFront |
| Serverless | Lambda |
| Job Scheduler | EventBridge Scheduler |
| Monitoring | CloudWatch |

**Azure Mapping:**
| Komponen | Azure Service |
|---|---|
| Container orchestration | AKS |
| Relational DB | Azure SQL / PostgreSQL Flexible |
| NoSQL | Cosmos DB |
| Queue | Service Bus / Event Grid |
| Cache | Azure Cache for Redis |
| Object Storage | Blob Storage |
| CDN | Azure CDN / Front Door |
| Serverless | Azure Functions |
| Job Scheduler | Logic Apps / Durable Functions |
| Monitoring | Azure Monitor + App Insights |

**On-Prem / Self-Hosted Stack:**
| Komponen | Rekomendasi |
|---|---|
| Container orchestration | Kubernetes (kubeadm / k3s untuk skala kecil) |
| Relational DB | PostgreSQL |
| Queue | RabbitMQ (simpler) / Kafka (high throughput) |
| Cache | Redis |
| Object Storage | MinIO |
| CDN | Nginx / Varnish |
| Monitoring | Prometheus + Grafana |

### Langkah 5 — Identifikasi Risiko Platform
- **Vendor lock-in**: komponen mana yang sangat terikat ke satu vendor? Apakah bisa diterima?
- **Egress cost**: data keluar cloud mahal — apakah ada flow yang butuh banyak data keluar?
- **Region availability**: apakah layanan yang dibutuhkan tersedia di region yang sesuai regulasi?
- **SLA gap**: apakah SLA managed service memenuhi SLA produk?

## Guardrail

> ⚠️ Output adalah **keputusan platform dan justifikasinya** — bukan Terraform, Helm chart, atau konfigurasi teknis.
> ✅ BENAR: "Platform: GCP. Queue: Cloud Pub/Sub (managed, cocok untuk throughput moderate). Alasan tidak AWS: tim sudah familiar GCP, tidak ada kebutuhan ekosistem AWS."
> ❌ SALAH: "resource 'google_pubsub_topic' dengan max_delivery_attempts = 5..."

## Output

```
### Infrastructure Platform Decision

**Platform**: GCP / AWS / Azure / On-Prem / Hybrid — [alasan]
**Deployment Model**: Cloud Public / On-Prem / Local-First / Hybrid

**Komponen Mapping**:
| Komponen Arsitektur | Platform Service | Managed/Self-Hosted | Alasan |
|---------------------|-----------------|---------------------|--------|
| ...                 | ...             | Managed             | ...    |

**Risiko Platform**:
- Vendor lock-in: [komponen mana, bisa diterima?]
- Egress: [ada/tidak]
- Region constraint: [ada/tidak]

**Catatan untuk Engineering**: [hal penting yang perlu diketahui saat implementasi, tanpa masuk ke config detail]
```
