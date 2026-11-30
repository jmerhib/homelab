# bee01 homelab stack

[![ci](https://github.com/jmerhib/homelab/actions/workflows/ci.yml/badge.svg)](https://github.com/jmerhib/homelab/actions/workflows/ci.yml)

Self-hosted media and local-AI stack on a single headless mini PC (Ubuntu, Radeon 780M iGPU), defined as one Docker Compose file.

```
            LAN clients
   ┌───────────┼─────────────┐
 Plex :32400  Open WebUI :3000  Ollama API :11434
 (host net,   (chat UI) ──────▶ (ROCm, 780M GPU,
  VAAPI)                         qwen3:14b @ 32k ctx)
   │
 /srv/media (own NVMe)         volumes on /var/lib/docker (own partition)
```

| Service | Purpose |
|---|---|---|
| Plex | Media server |
| Ollama (ROCm) | Local LLM API |
| Open WebUI | LLM Front end |
| Prometheus | Monitoring Back end |
| Grafana | Monitoring Front end |
| Alert Manager | Monitoring Alerting |

## Run

```bash
cp .env.example .env   # fill in IDs
docker compose up -d
```

## CI

GitHub Actions on every push/PR: `yamllint`, `ansible-lint`, `docker compose config` validation, a `gitleaks` secret scan, and a `trivy` scan of every image in the compose file (report-only, also run weekly). Secrets stay in the untracked `.env`.

## Roadmap

Monitoring (Prometheus/Grafana) → Ansible provisioning → tested restic backups → k3s + GitOps.
