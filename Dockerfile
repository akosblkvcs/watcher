# Base
FROM python:3.14-slim AS base
FROM ghcr.io/astral-sh/uv:0.13.13 AS uv

# Build
FROM base AS build
COPY --from=uv /uv /bin/
WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    uv sync --locked --no-dev --group prod

# Run
FROM base
RUN apt-get update \
    && apt-get install --yes --no-install-recommends wget \
    && rm -rf /var/lib/apt/lists/*
RUN addgroup --system --gid 101 appgroup \
    && adduser --system --uid 100 --ingroup appgroup appuser
WORKDIR /app
ENV PATH=/app/.venv/bin:$PATH \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1
COPY --from=build /app/.venv .venv
COPY manage.py ./
COPY config config
COPY static static
COPY templates templates
COPY watch watch
RUN DJANGO_SETTINGS_MODULE=config.settings_build python manage.py collectstatic --noinput
USER appuser
EXPOSE 8000
CMD ["sh", "-c", "\
     python manage.py migrate --noinput && \
     exec gunicorn \
         --no-control-socket \
         --preload \
         -w 2 \
         --worker-class gthread \
         --threads 4 \
         -b 0.0.0.0:8000 \
         --access-logfile - \
         --error-logfile - \
         --max-requests 1000 \
         --max-requests-jitter 100 \
         config.wsgi:application \
"]
