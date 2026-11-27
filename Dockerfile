# Stage 1: Compilar Flutter Web (PWA) inyectando la URL pública del Backend en Railway
FROM ghcr.io/cirruslabs/flutter:stable AS build

ARG PECOX_API_URL=http://localhost:8000/api/v1
WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web --release --dart-define=PECOX_API_URL=${PECOX_API_URL}

# Stage 2: Servidor Nginx ultraligero (~25 MB RAM) compatible con $PORT de Railway
FROM nginx:alpine

COPY nginx.conf /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html

ENV PORT=80
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
