# STRIX — Automated Android Dynamic Malware Analysis

Upload any Android APK; STRIX runs it on a matching Android version in an isolated
virtual device, drives it automatically, and captures a full behavioural report —
API calls, network endpoints, permissions, screenshots, crashes, and a risk score —
all from a web UI.

Built by **vikrant-vikram** — https://github.com/vikrant-vikram

This is a packaged, closed-source product. Everything ships inside a Docker image;
no source files are included.

## Requirements (host)

- Linux with **Docker** and hardware virtualization (**KVM**, VT-x/AMD-V enabled in BIOS)
- ~30 GB free disk, 8 GB+ RAM, internet access on first run
- Root/sudo for the one-time host setup

## Install (3 steps)

```bash
# 1. Prepare the host once (KVM, binderfs, ptrace, Docker, build the device image)
sudo bash host_prep.sh

# 2. Load the STRIX image
docker load -i strix_*.tar.gz

# 3. Start it
docker compose up -d
```

Then open `http://<host-ip>:8000/` from any machine on the network.

## Use

Upload an APK, choose **Automated — smart explorer** (no setup) or **LLM** mode,
and open **View Analysis** when it finishes: risk score, behaviour signals,
network endpoints, API activity, screenshot timeline + GIF replay, and IOC export.
The **Dashboard** ranks every sample by risk.

## Manage

```bash
docker compose logs -f      # view logs
docker compose down         # stop
docker compose up -d        # start
```

Data (database + artifacts) persists in `./strix-data`.

## Notes

- The first analysis downloads a small instrumentation binary (frida-server) once.
- ⚠️ You are executing live malware — keep this host off production networks and
  restrict its egress. STRIX runs each sample in a fresh, disposable container.
