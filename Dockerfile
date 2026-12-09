# Stage "build": Flutter Web.
# pubspec.yaml: sdk ^3.5.0; pubspec.lock: dart >=3.13.0, flutter >=3.44.0 (lock resolved on 3.50.2).
# Flutter 3.50.2 (Dart 3.14.2) satisfies both and matches the lock exactly.
# No prebuilt ghcr.io/cirruslabs/flutter image exists for 3.50.2 yet, so install it from the official tag.
FROM debian:bookworm-slim AS build
ARG FLUTTER_VERSION=3.50.2
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
 && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"
RUN flutter config --no-analytics --enable-web && flutter precache --web

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
RUN flutter build web --release --base-href / --no-web-resources-cdn --no-wasm-dry-run

# Stage "run": nginx on port 8080 (Railway routes the domain to 8080).
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
