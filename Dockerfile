# =============================================================================
# NexChecker v4.0.0 — container image (repo root)
#
# The repo ships the v3 base zip + the v4 upgrade patch; this image unpacks
# and upgrades them at BUILD time, so the container runs the full v4 app
# (27 platforms, rate limiting, result cache, CSV export).
#
# Render:  New → Web Service → this repo, Runtime *Docker*. $PORT is honoured.
# Local:   docker build -t nexchecker . && docker run -p 8000:8000 nexchecker
#
# INSTALL_BROWSER=0 builds without Chromium — use it on Render's 512 MB free
# instance (Chromium cannot run there anyway; Flipkart, Meesho and Myntra keep
# working). Keep the default 1 on a 2 GB+ instance to enable all 22
# browser-driven platforms.
# =============================================================================
FROM python:3.12-slim

ARG INSTALL_BROWSER=1
ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    ENVIRONMENT=production \
    HOST=0.0.0.0

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl unzip patch ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Build the v4 source tree from the base zip + upgrade patch.
COPY NexChecker-fixed upgrade-v4.patch.gz.b64 apply-upgrade.sh /tmp/src/
RUN cd /tmp/src \
    && RUN_TESTS=0 bash apply-upgrade.sh /tmp/v4 \
    && cp -a /tmp/v4/. /app/ \
    && rm -rf /tmp/src /tmp/v4

RUN pip install -r requirements.txt

# Chromium + its system libraries (skip with --build-arg INSTALL_BROWSER=0)
RUN if [ "$INSTALL_BROWSER" = "1" ]; then \
        playwright install --with-deps chromium && \
        rm -rf /var/lib/apt/lists/*; \
    else \
        echo "Skipping Chromium: browser platforms will stay unavailable"; \
    fi

# Keep runtime state out of the image layer tree
RUN mkdir -p data sessions

EXPOSE 8000

HEALTHCHECK --interval=15s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -fs "http://127.0.0.1:${PORT:-8000}/api/health" || exit 1

# Single worker: the app keeps in-memory history and shares one browser engine.
CMD ["sh", "-c", "exec uvicorn api.main:app --host 0.0.0.0 --port ${PORT:-8000} --workers 1"]
