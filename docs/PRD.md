# AI Station — Product Requirements Document (PRD)

## 1. Problem Statement
Heavy AI-assisted developers run multiple coding agents (Antigravity, Claude Code, Codex, Orca, Pi) across a desktop, a home Linux/Mac server, and mobile devices (iPad/iPhone). Today, wiring together:
- Reliable remote access without foreign relay bottlenecks (especially in mainland China)
- Trusted HTTPS without exposing public HTTP/SSH ports
- A unified model gateway + shared context/knowledge MCP
- Clean project isolation (Git worktrees + deterministic `just check`)
- Self-healing monitoring (`selftest`) and verified encrypted backups (`restic-drill`)

takes **2–4 weeks of trial-and-error** and breaks silently whenever an agent tool changes.

## 2. Product Positioning
**Tool-agnostic Personal AI Workstation Control Plane** — the durable infrastructure layer underneath rapidly changing AI coding agents.

## 3. Target Users
1. **Indie hackers & senior engineers** with a spare Linux PC / mini PC / homelab + iPad/laptop who want to command parallel AI agents from anywhere.
2. **One-person companies / studios** wanting private data residency, predictable model routing, and zero vendor lock-in.
3. **Small dev teams (3–15 engineers)** needing a shared on-prem model gateway, shared knowledge base, and audit/backup discipline.

## 4. Product Tiers

| Tier | Deliverable | Monetization |
|---|---|---|
| **Community (Open Source, MIT)** | Declarative templates (`services.json`, WireGuard setup, DNS-01 HTTPS, `justfile`/`AGENTS.md` standards, `ipad-display`, `restic-offsite`) | Free / GitHub stars & community |
| **Pro (One-Time License)** | Guided CLI + Web Control Panel (`ai-station init`), automated DNS-01 setup (Tencent Cloud / Aliyun / Cloudflare), live `selftest` dashboard, multi-device QR manager, push alerts (Bark/ntfy/Feishu) | One-time purchase (e.g., $29–$49 / ¥199–¥399) |
| **Hardware Box / Team Edition** | Pre-configured 64GB RAM mini-PC shipped plug-and-play, or private team deployment with cost/usage governance | Hardware bundle or annual support |

## 5. Core Engineering Principles
- **Single Source of Truth**: One manifest drives reverse proxy routes, health probes, status pages, and `selftest` assertions.
- **Deterministic Ops, Agentic Work**: Health checks, backups, and restore drills run via `systemd timer` + deterministic scripts — never via unconstrained LLM cron loops.
- **Zero Plaintext Secrets in Git**: Credentials live in `chmod 600` env files or `sops + age` encrypted manifests.
- **Core vs. Ephemeral Separation**: Global infra stays under ~10–15 services; project dev servers run on-demand inside project workspaces.

## 6. MVP Milestones
- **M0 (Done)**: Open-source sanitized skeleton (`ai-station`) + architecture documentation + launch article.
- **M1**: `ai-station doctor` & `ai-station init` interactive CLI (auto-detects OS, DNS provider, proxy, GPU, generates WireGuard + HTTPS + `selftest`).
- **M2**: Lightweight local Web UI for status, QR pairing, one-click project onboarding, and alert channel configuration.
