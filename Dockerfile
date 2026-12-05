# 1) Сборка Flutter Web (та же версия Flutter, на которой собран проект)
FROM debian:bookworm-slim AS build
ARG FLUTTER_VERSION=3.50.2
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
 && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"
RUN flutter config --no-analytics && flutter precache --web

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
RUN flutter build web --release --no-web-resources-cdn --base-href / --no-wasm-dry-run

# 2) Раздача готового сайта через nginx
FROM nginx:1.27-alpine
# Railway передаёт порт в переменной PORT; nginx подставит её в шаблон при старте
ENV PORT=8080
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
