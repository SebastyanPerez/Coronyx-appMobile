# Stage 1: Compilar Flutter Web (PWA) con el canal oficial stable de Flutter (>= 3.50 / Dart >= 3.14)
FROM debian:bookworm-slim AS build

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    unzip \
    xz-utils \
    && rm -rf /var/lib/apt/lists/*

# Clonar Flutter oficial canal stable para garantizar compatibilidad exacta con sdk ^3.13.0 y material_ui
RUN git clone --depth 1 -b stable https://github.com/flutter/flutter.git /usr/local/flutter
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

RUN flutter config --no-analytics --enable-web

ARG PECOX_API_URL=http://localhost:8000/api/v1
WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web --release --dart-define=PECOX_API_URL=${PECOX_API_URL}

# Stage 2: Servidor Nginx ultraligero (~25 MB RAM) compatible con $PORT dinámico de Railway
FROM nginx:alpine

# Reemplazar únicamente ${PORT} sin tocar variables propias de Nginx como $uri
ENV PORT=80 \
    NGINX_ENVSUBST_FILTER=^PORT$

COPY nginx.conf /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
