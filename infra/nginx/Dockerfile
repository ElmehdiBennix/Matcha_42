ARG NGINX_BASE=nginx:1.28-alpine

FROM ${NGINX_BASE} AS development

RUN apk add --no-cache openssl
COPY nginx.dev.conf /etc/nginx/nginx.conf
COPY dev-certs.sh /docker-entrypoint.d/10-dev-certs.sh
RUN chmod +x /docker-entrypoint.d/10-dev-certs.sh

FROM ${NGINX_BASE} AS production

ARG TITLE="Matcha"
ARG DESCRIPTION="A 42 Project dating application"
ARG SOURCE="https://github.com/ElmehdiBennix/Matcha_42"
ARG AUTHOR="Matcha 42"
ARG BUILD_DATE="unknown"
ARG VERSION="dev"
ARG REVISION="unknown"

LABEL org.opencontainers.image.title=${TITLE} \
    org.opencontainers.image.description=${DESCRIPTION} \
    org.opencontainers.image.source=${SOURCE} \
    org.opencontainers.image.authors=${AUTHOR} \
    org.opencontainers.image.created=${BUILD_DATE} \
    org.opencontainers.image.version=${VERSION} \
    org.opencontainers.image.revision=${REVISION}

COPY nginx.conf /etc/nginx/nginx.conf
