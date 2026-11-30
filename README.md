# NexChecker v4.0.0 — full source, in transit

This repository carries the **complete NexChecker v4.0.0 project** — a
multi-platform mobile-number registration checker (27 Indian consumer
platforms, Telegram bot + web UI, rate limiting, result caching, CSV export,
shared browser engine, 69 passing tests). The source currently travels as a
base archive plus one upgrade patch:

| File | What it is |
|---|---|
| `NexChecker-fixed` | NexChecker v3.5 base project (zip archive) |
| `upgrade-v4.patch.gz.b64` | gzip+base64 patch that upgrades it to v4.0.0 (44 files) |
| `fixup.py` | self-verifying repair script for the patch archive (run it once) |

## Get the extracted source tree on GitHub — one manual step

1. Open this repository on GitHub → **Add file → Create new file**
2. Set the file name to exactly `.github/workflows/extract.yml`
3. Paste the workflow below and press **Commit changes**:

```yaml
name: Extract source tree

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: write

jobs:
  extract:
    runs-on: ubuntu-latest
    steps:
      - name: Check out repository
        uses: actions/checkout@v4

      - name: Repair patch archive, unpack and patch the source tree
        run: |
          set -euo pipefail
          python3 fixup.py
          TMP="$(mktemp -d)"
          unzip -q NexChecker-fixed -d "$TMP"
          base64 -d upgrade-v4.patch.gz.b64 | gunzip > "$TMP/upgrade-v4.patch"
          ( cd "$TMP/NexChecker" && patch -s -p2 < "$TMP/upgrade-v4.patch" )
          rm -f "$TMP/NexChecker/web/src/logos/"*.png
          cp -a "$TMP/NexChecker/." .

      - name: Commit the extracted tree and remove archive artifacts
        run: |
          set -euo pipefail
          git config user.name  "github-actions[bot]"
          git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
          git rm -q --ignore-unmatch NexChecker-fixed upgrade-v4.patch.gz.b64 fixup.py
          git rm -q --ignore-unmatch .github/workflows/extract.yml
          git add -A
          git commit -m "Extract NexChecker v4.0.0 source tree (118 files)"
          git push
```

Within about a minute of committing the file, the workflow commits the full
118-file extracted v4.0.0 source tree to `main` and removes the archive, the
patch, `fixup.py` and this README — the repository becomes a plain extracted
source tree (deployable with the included `Dockerfile` / `render.yaml`).

## Local alternative (no Actions required)

```bash
git clone https://github.com/amansinghlal08-design/Heechkfifnfb.git
cd Heechkfifnfb
python3 fixup.py                    # repairs the patch archive (md5-verified)
TMP=$(mktemp -d)
unzip -q NexChecker-fixed -d "$TMP"
base64 -d upgrade-v4.patch.gz.b64 | gunzip > "$TMP/v4.patch"
( cd "$TMP/NexChecker" && patch -s -p2 < "$TMP/v4.patch" )
rm -f "$TMP/NexChecker/web/src/logos/"*.png
mv "$TMP/NexChecker" ./NexChecker   # -> full v4.0.0 source tree
```
