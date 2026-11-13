# Build only the authenticated frontend. No local database, uploads or .env enter this context.
FROM node:24-bookworm-slim AS frontend
WORKDIR /app
RUN npm install --global pnpm@11.25.0
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile
COPY index.html tsconfig*.json vite.config.ts ./
COPY src/ src/
COPY deploy/build_frontend.mjs deploy/build_frontend.mjs
RUN node deploy/build_frontend.mjs

FROM python:3.12-slim-bookworm AS runtime
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 FIELDWISE_ENV=production FIELDWISE_FRONTEND_ROOT=/app/dist-server FIELDWISE_SERVE_FRONTEND=true
WORKDIR /app
COPY backend/requirements.txt backend/requirements.txt
RUN pip install --no-cache-dir -r backend/requirements.txt && groupadd --gid 10001 fieldwise && useradd --uid 10001 --gid fieldwise --no-create-home fieldwise
COPY backend/ backend/
COPY ai/report_baseline.py ai/report_baseline.py
COPY deploy/ deploy/
COPY --from=frontend /app/dist-server/ dist-server/
USER 10001:10001
EXPOSE 8000
CMD ["sh", "/app/deploy/start.sh"]
