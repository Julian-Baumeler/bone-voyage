# Bone Voyage 🦴✈️

> *From CT to finite-element models — no passport required, no Qt 5.5 either.*

**Bone Voyage** is a local-first web app: drop a CT, auto-split bright anatomy into **Bone 1, Bone 2, …**, toggle them on a 3D view, and build FE-ready meshes with material mapping.

**Live UI (GitHub Pages):** [julian-baumeler.github.io/bone-voyage](https://julian-baumeler.github.io/bone-voyage/)

The hosted page is the real Three.js UI. Processing stays on your machine — the page can **download the local engine**, you start it once, and it auto-connects to `http://127.0.0.1:8742`.

## Quick start (easiest)

1. Open **[the website](https://julian-baumeler.github.io/bone-voyage/)**.
2. Click **Get engine** → **Download engine (.zip)**, *or* run the one-liner below.
3. Install + start:

```bash
# one-shot install into ~/bone-voyage
curl -fsSL https://raw.githubusercontent.com/Julian-Baumeler/bone-voyage/main/scripts/install-engine.sh | bash

# then start (leave this terminal open)
~/bone-voyage/start-engine.sh
```

4. Return to the website — it polls until the engine is online, then drop a CT.

Data stays on your machine (`~/.opengem/`). Research use only — not for diagnosis or treatment.

### From a clone

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -e ".[dev]"
bash scripts/start-engine.sh
# → http://127.0.0.1:8742
```

Optional: `pip install PyMaxflow` for GraphCut. Override API with `?api=http://host:port`.

## Hosted deployment (Railway / Docker)

The engine also runs fully hosted: the FastAPI server serves the UI and does the
compute, and each browser gets its own isolated session (cookie-based). Note that
in this mode CTs **are uploaded to the server** — keep the local-first flow for
sensitive data.

```bash
# plain Docker
docker build -t bone-voyage .
docker run -p 8742:8742 bone-voyage
```

On [Railway](https://railway.com): create a project from this repo — `railway.json`
selects the Dockerfile build, health-checks `/api/health`, and the server binds
`0.0.0.0:$PORT` automatically. Then click **Generate Domain** on the service
(or via CLI):

```bash
railway init   # link/create project
railway up     # build + deploy
railway domain # assign a public domain
```

Environment knobs:

| Variable | Default | Meaning |
|---|---|---|
| `PORT` / `HOST` | `8742` / `127.0.0.1` | Bind address (Docker CMD uses `0.0.0.0:$PORT`) |
| `OPENGEM_DATA_DIR` | `~/.opengem` | Session storage root (mount a volume here) |
| `OPENGEM_SESSION_TTL_HOURS` | `0` (keep) | Delete idle sessions after N hours (`24` in Docker) |

## What it does

1. **Import CT** (NRRD / NIfTI / MHA)
2. **Auto bone split** — dual-threshold 3D components → Bone 1…N
3. **2D + 3D** — same colors on slices and meshes; checkboxes to hide/show
4. **Generate** — surface → volume mesh → material map → export (VTU, ASCII, Abaqus, Ansys, LS-DYNA)
5. Optional brush for fine ROIs

## Project layout

```
src/opengem/
  core/     # algorithms (bones, surface, volume, material, …)
  api/      # FastAPI + background jobs
  web/      # static UI (HTML/CSS/JS + Three.js) — source of truth
docs/       # GitHub Pages copy of the UI (+ PARITY.md)
```

After UI edits, sync Pages assets:

```bash
cp src/opengem/web/index.html docs/index.html
cp src/opengem/web/assets/* docs/assets/
```

## License

GPL-3.0-or-later (see `pyproject.toml`).

## Name

Because every CT is a small **voyage** into dense tissue — and every FE mesh is a return ticket.
