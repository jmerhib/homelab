# bee01 homelab stack

[![ci](https://github.com/jmerhib/homelab/actions/workflows/ci.yml/badge.svg)](https://github.com/jmerhib/homelab/actions/workflows/ci.yml)

Self-hosted media, local-AI and monitoring stack on a single headless mini PC (Ubuntu, Radeon 780M iGPU), defined as one Docker Compose file. A small public site and demos are served through a Cloudflare Tunnel, which connects outward, so no router ports need to be opened.

```
 Internet ──▶ Cloudflare ──▶ cloudflared (outbound tunnel)
                               ├─▶ nginx :80 ........... site/ (static page)
                               ├─▶ grafana :3000 ....... one public dashboard
                               └─▶ open-webui :8080 .... demo chat (llama3.2:3b)

            LAN clients
   ┌───────────┼─────────────┐
 Plex :32400  Open WebUI :3000  Ollama API :11434
 (host net,   (chat UI) ──────▶ (ROCm, 780M GPU,
  VAAPI)                         qwen3:14b @ 32k ctx)
   │
 /srv/media (own NVMe)         volumes on /var/lib/docker (own partition)
```

| Service | Purpose |
|---|---|
| Plex | Media server |
| Ollama (ROCm) | Local LLM API |
| Open WebUI | LLM front end |
| Prometheus | Metrics back end |
| Node Exporter | Host metrics for Prometheus |
| Grafana | Dashboards, provisioned from files |
| Alertmanager | Sends alerts to Discord |
| restic | Encrypted backups (`backup` profile, run by `scripts/backup.sh`) |
| cloudflared | Cloudflare Tunnel connector |
| nginx | Serves `site/` |

Every image is pinned to a version and a digest.

## Run

```bash
cp .env.example .env   # user/group IDs, GPU group IDs, Plex claim token, Grafana admin password
mkdir secrets          # git-ignored; one file each:
                       #   discord_webhook    Alertmanager webhook URL
                       #   restic_password    backup repository password
                       #   cloudflared_token  Cloudflare Tunnel token
docker compose up -d
```

## Monitoring

Prometheus scrapes itself and the host (Node Exporter). Rules in `monitoring/alerts.yml`:

- `InstanceDown`: a target is down for 5 minutes (critical)
- `RootFSAlmostFull`: root disk above 85% for 5 minutes (warning)

Alertmanager sends these to Discord. Grafana's data source and dashboards are provisioned from `monitoring/grafana/`, including `bee01 at a glance`, the small dashboard shared publicly.

## Public site

`site/` is a static page served by nginx, with the server config in `nginx/default.conf`. Cloudflare Tunnel routes:

- `justinshomelab.dev` to `nginx`
- `grafana.justinshomelab.dev` to `grafana`, public dashboard only
- `chat.justinshomelab.dev` to `open-webui`, a demo account

Ollama is never routed through the tunnel.

## Backups

`scripts/backup.sh` stops Plex and Open WebUI (they keep SQLite databases), runs an encrypted restic backup, keeps 7 daily, 4 weekly and 6 monthly snapshots, then checks the repository. Restoring from a snapshot is still being tested.

## Ansible

`ansible/site.yml` configures the host: required packages, the backup directory, and a cap on journald's disk use.

## CI

GitHub Actions on every push/PR: `yamllint`, `ansible-lint`, `docker compose config` validation, a `gitleaks` secret scan, and a `trivy` scan of every image in the compose file (critical severity, report-only, also run weekly). Dependabot checks the Actions versions and the images in `compose.yml` weekly. Secrets stay out of Git: `.env` and `secrets/` are ignored.

## Roadmap

Done: monitoring, Ansible provisioning, restic backups, public site through Cloudflare Tunnel. 
Next: k3s + GitOps, and a reverse proxy with TLS for services on the home network.
