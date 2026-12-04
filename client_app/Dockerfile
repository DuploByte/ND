FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
COPY lib lib
COPY bin bin
COPY web web
COPY assets assets
COPY analysis_options.yaml ./

RUN flutter pub get \
 && flutter build web --release --pwa-strategy=none

FROM ghcr.io/cirruslabs/flutter:stable

WORKDIR /app
COPY --from=build /app /app

ENV ND_SITE=1 \
    ND_DATA_DIR=/data \
    ND_WEB_ROOT=/app/build/web \
    PORT=8080

VOLUME ["/data"]
EXPOSE 8080

CMD ["dart", "run", "bin/servidor.dart"]
