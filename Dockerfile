# Bone Voyage / OpenGEM — container image (Railway, Fly, plain Docker, …)
FROM python:3.12-slim

# VTK/SimpleITK manylinux wheels bundle their own libs; install the few
# runtime libraries VTK may dlopen on optional code paths.
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgl1 libxrender1 libgomp1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY pyproject.toml README.md ./
COPY src ./src
RUN pip install --no-cache-dir .

# Session data lives in /data (mount a volume there for persistence);
# idle sessions are deleted after 24 h to bound disk usage.
ENV PYTHONUNBUFFERED=1 \
    OPENGEM_DATA_DIR=/data \
    OPENGEM_SESSION_TTL_HOURS=24

EXPOSE 8742

# Railway injects PORT; default to 8742 for plain `docker run`.
CMD ["sh", "-c", "opengem serve --host 0.0.0.0 --port ${PORT:-8742}"]
