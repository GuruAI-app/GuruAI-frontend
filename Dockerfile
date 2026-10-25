# ============================================================
# GuruAI Frontend — Flutter Web (multi-stage) + nginx
#
# Build:
#   docker build -t ghcr.io/guruai-app/guruai-frontend:latest \
#     --build-arg API_BASE_URL=http://localhost:5043 .
#
# API_BASE_URL di-compile ke dalam bundle (String.fromEnvironment),
# jadi ganti saat build, bukan saat runtime.
# ============================================================

# ---------- Stage 1: build Flutter web ----------

<<<<<<< HEAD
=======

>>>>>>> 6c51bf0bde2a2ee658c06f562b59966df7ee6e33
FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app

ARG API_BASE_URL=http://localhost:5043
ARG WEB_BASE_HREF=/

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter pub get && flutter build web --release \
    --base-href="${WEB_BASE_HREF}" \
    --dart-define=API_BASE_URL="${API_BASE_URL}"

FROM nginx:1.27-alpine AS runtime

RUN rm -rf /usr/share/nginx/html/*

COPY --from=build /app/build/web /usr/share/nginx/html
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --retries=5 \
  CMD wget -qO- http://127.0.0.1/ >/dev/null || exit 1
