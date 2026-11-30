# One-step activation: full deploy on GitHub

The GitHub API integration that manages this repository is not allowed to create
files under `.github/workflows/` (that path needs a special "workflows"
permission, which the integration does not have). Everything else is automated.
So the whole deployment — extraction of the 118-file source tree, CI, and
automatic Docker image publishing — activates with **one manual paste**:

## Activate (about 60 seconds)

1. Open the repository on GitHub → **Add file → Create new file**
2. Name it exactly: `.github/workflows/extract.yml`
3. Copy the full content of [`extract.yml`](extract.yml) (this file, in the
   `deploy/github-actions/` folder) and paste it into the editor.
   Tip: open `extract.yml` in the repo, press the **raw** view, select-all, copy.
4. Press **Commit changes**.

## What happens automatically after the commit (~2 minutes)

1. The workflow unpacks `NexChecker-fixed` + applies the v4.0.0 patch →
   **118-file extracted source tree** — no zip, no patch files left.
2. It scrubs credentials and fixes stale URLs, adds the deploy quick-start
   header to the README, installs the CI and Docker-publish workflows
   (embedded in the workflow as base64 payloads), and removes the archive
   files and itself.
3. The resulting push automatically triggers:
   - **CI** — runs the full 69-test suite on every push to `main`
   - **Docker publishing** — builds and pushes images to GitHub Container
     Registry: `ghcr.io/amansinghlal08-design/nexchecker:latest` (all 27
     platforms, with Chromium) and `:lite` (no Chromium, ~250 MB)

Afterwards the repository is a clean, extracted, tested, deployable source
tree with a Render one-click button in the README.

## First-time GHCR packages are private

If anonymous `docker pull` is denied, open the package on GitHub →
*Package settings* → *Change visibility* → **Public**.

## Templates

| File | Purpose |
|---|---|
| [`extract.yml`](extract.yml) | The one-shot deploy workflow (paste to `.github/workflows/extract.yml`) |
| [`ci.yml`](ci.yml) | CI template (auto-installed by the workflow; listed for reference) |
| [`docker-publish.yml`](docker-publish.yml) | Image publishing template (auto-installed by the workflow) |
