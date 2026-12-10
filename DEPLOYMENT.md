# DriveX (dommy web) – Docker + CI/CD + VMware Kali deployment

## What was added
| File | Purpose |
|---|---|
| `Dockerfile` | Builds an Nginx image that serves the website |
| `nginx/default.conf` | Nginx settings (caching, gzip) |
| `.dockerignore` | Keeps `.git`, workflows etc. out of the image |
| `docker-compose.yml` | One-command manual run on Kali |
| `.github/workflows/ci.yml` | CI: lints HTML, builds image, tests every page returns 200 |
| `.github/workflows/cd.yml` | CD: pushes image to GitHub Container Registry, then deploys on Kali |

Flow: `git push` → **CI** (GitHub cloud) → **CD** pushes image to `ghcr.io` → **self-hosted runner on Kali** pulls it and runs it on port **8080**.

> GitHub's cloud servers cannot reach a VM on your PC, so Kali runs a
> **self-hosted GitHub Actions runner** that pulls jobs from GitHub. No port-forwarding needed.

---

## Step 1 – Push to GitHub (Windows/host machine)
```bash
cd "dommy web"
git add .
git commit -m "Add Docker and CI/CD"
git push origin main
```
(Remote is already set to `https://github.com/adeebahakim/stu.git`.)

## Step 2 – Install Docker on Kali (VMware)
```bash
sudo apt update
sudo apt install -y docker.io docker-compose curl
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
newgrp docker
docker run hello-world
```

## Step 3 – Register Kali as a self-hosted runner
1. On GitHub: repo → **Settings → Actions → Runners → New self-hosted runner** → choose **Linux / x64**.
2. Copy the commands it shows and run them on Kali (download, extract, `./config.sh --url ... --token ...`).
3. When asked for **labels**, enter: `kali`
4. Install it as a service so it keeps running:
```bash
sudo ./svc.sh install
sudo ./svc.sh start
```
The runner should now show **Idle** (green) on GitHub.

## Step 4 – Trigger deployment
Push any change to `main` (or **Actions → CD → Run workflow**).
Watch **Actions** tab: CI ✅ → CD `push-image` ✅ → `deploy-kali` ✅.

## Step 5 – Open in browser
- Inside Kali: **http://localhost:8080**
- From your Windows host: find Kali's IP with `ip a` (e.g. `192.168.x.x`) → **http://192.168.x.x:8080**
  - VMware network should be **NAT** or **Bridged**; both work from the host.
  - If it doesn't load, allow the port: `sudo ufw allow 8080` (only if ufw is enabled).

---

## Manual run (without GitHub, for testing)
On Kali, inside the project folder:
```bash
docker compose up -d --build
# open http://localhost:8080
docker compose down        # stop
```

## Useful commands
```bash
docker ps                      # running containers
docker logs dommy-web          # nginx logs
docker rm -f dommy-web         # stop & remove
```

## Troubleshooting
- **deploy-kali stuck on "Waiting for a runner"** → runner is offline or missing the `kali` label.
- **`permission denied ... docker.sock`** → user running the runner isn't in the `docker` group; run `sudo usermod -aG docker <user>` then `sudo ./svc.sh stop && sudo ./svc.sh start`.
- **Port 8080 already used** → change `HOST_PORT` in `cd.yml` (and `docker-compose.yml`).
- **Image pull denied** → repo → Settings → Actions → General → Workflow permissions → *Read and write permissions*.
