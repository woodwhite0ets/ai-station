# AI Station — Personal AI Workstation Control Plane

> Turn any always-on Linux machine (old Xeon, mini PC, or homelab server) + iPad/iPhone/Desktop into a **24/7, self-hosted, tool-agnostic Personal AI Workstation** — zero foreign relay dependency, trusted wildcard HTTPS, deterministic self-testing, and 3-2-1 encrypted backups.

[中文说明](#-核心理念) | [Product Vision & PRD](docs/PRD.md) | [Quickstart](#-quickstart)

---

## Why AI Station?

AI coding agents (Antigravity, Claude Code, Codex, Orca, Pi, etc.) evolve every 3 months. Rebuilding your remote access, knowledge base, project layout, health checks, and backups every time you switch tools is exhausting.

**AI Station is the stable "water, power, and plumbing" layer underneath your AI agents:**

```mermaid
flowchart LR
    subgraph Clients["Thin Clients (Zero State)"]
        Win["Desktop / Laptop<br/>Remote IDE / SSH"]
        Pad["iPad (Mobile Main)<br/>WireGuard On-Demand + Orca / SSH / Moonlight"]
        Phone["iPhone (Pocket)<br/>Alerts + Quick Approvals"]
    end

    subgraph Net["Zero-Exposure Private Network"]
        WG["Native WireGuard<br/>Single UDP Port (51820)"]
        TLS["Wildcard HTTPS (DNS-01)<br/>*.home.example.com"]
    end

    subgraph Core["Core Infra (Systemd Managed)"]
        WB["Unified Agent Workbench<br/>(Orca / Headless Runtime)"]
        GW["Unified Model Gateway + Local Embed"]
        KB["Unified Context / Knowledge MCP"]
        Ops["Deterministic Ops<br/>selftest + restic + restore drill"]
    end

    Win & Pad & Phone --> WG --> TLS
    TLS --> WB & GW & KB
```

## ✨ 核心理念

1. **单核主机 + 瘦终端**：所有代码、Git worktree、知识库与 Agent 运行时留在常开 Linux 主机，Windows/Mac/iPad/iPhone 零状态直连，彻底消灭跨机同步地狱。
2. **零国外中继依赖的私有网络**：原生 **WireGuard**（路由器仅转发 1 个 UDP 端口，无公网 Web 暴露）+ **DNS-01 自动泛域名 HTTPS**（支持腾讯云 DNSPod / 阿里云 / Cloudflare，无需开放 80/443），iPad/iPhone 按需自动连回家。
3. **内外域名严格分流**：私有后台走 `*.home.example.com`（仅内网/WireGuard 可达）；公开 Demo/站点走云服务器 `<app>.example.com`。
4. **确定性基建 + 真实自检**：体检、备份、**每周恢复演练（`restic-drill`）** 全部用确定性脚本 + `systemd timer` 执行，绝不交给 LLM 自由发散；服务不仅探端口，还做真实业务 `probe` 与回归断言。
5. **项目标准化闭环**：每个项目统一 **Git（支持 worktree 隔离）+ `AGENTS.md` + `justfile`（`just check` / `just status` / 按需 `just up`）**，Agent 改完代码自己验证交卷。

---

## 📦 Repository Structure

```text
ai-station/
├── README.md                    # Overview & architecture
├── docs/
│   └── PRD.md                   # Product roadmap (Open-Source CLI -> Pro UI -> AI Box)
├── config/
│   ├── services.example.json    # Declarative core-service inventory template
│   └── Caddyfile.example        # Wildcard HTTPS reverse-proxy template (DNS-01)
├── scripts/
│   ├── setup-wireguard.sh       # 1-command WireGuard server + QR code generator
│   ├── ipad-display             # Hyprland headless display toggle for iPad Moonlight
│   └── restic-offsite           # Encrypted off-site backup sync via rclone
├── templates/
│   ├── project.justfile         # Standard justfile for agent-friendly projects
│   └── project.AGENTS.md        # Concise AGENTS.md template (<= 40 lines)
├── justfile                     # Repo self-check (bash -n, json validation)
└── LICENSE                      # MIT
```

---

## 🚀 Quickstart

### 1. Set up Private Network (Single UDP Port)
Forward `WAN UDP 51820 -> <YOUR_LINUX_LAN_IP>:51820` on your router, then run:

```bash
sudo bash scripts/setup-wireguard.sh vpn.example.com:51820 192.168.1.10
```

Scan the generated QR codes with the WireGuard app on iPad/iPhone and enable **On-Demand** (exclude your home Wi-Fi SSID).

### 2. Enable Wildcard HTTPS (No Public 80/443 Required)
Copy `config/Caddyfile.example` (or use `acme.sh --dns` with your DNS provider + Nginx) to issue a trusted `*.home.example.com` certificate and route your workbench, model gateway, knowledge base, and dev preview over standard HTTPS.

### 3. Standardize Projects for Agents
Drop `templates/project.justfile` and `templates/project.AGENTS.md` into each project so every AI agent has a deterministic `just check` loop and clean Git worktree workflow.

### 4. Optional: iPad Full-Screen Streaming & Off-site Backup
- **iPad Headless Display (Hyprland + Sunshine/Moonlight)**: `scripts/ipad-display on` / `off`
- **Encrypted Off-site Backup**: configure `~/.config/restic-offsite.env` and run `scripts/restic-offsite sync`

---

## 🗺 Roadmap

See [docs/PRD.md](docs/PRD.md) for the full product roadmap (CLI bootstrapper → Web Setup Wizard → Pre-configured Desktop AI Box).

## License

MIT
