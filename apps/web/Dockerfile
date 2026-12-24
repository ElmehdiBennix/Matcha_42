################################################
# BUILD ARGUMENTS
################################################
ARG NODE_BASE=node:24-alpine3.23

################################################
# Base Stage
################################################
FROM ${NODE_BASE} AS base

ENV PNPM_HOME=/pnpm
ENV PATH=${PNPM_HOME}:${PATH}
ENV NPM_CONFIG_LOGLEVEL=warn

WORKDIR /app

RUN corepack enable && corepack prepare pnpm@12.29.0 --activate

################################################
# Dependencies Stage
################################################
FROM base AS dependencies

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

RUN pnpm install --frozen-lockfile

################################################
# Development Stage
################################################
FROM base AS development

ENV NODE_ENV=development

COPY --from=dependencies /app/node_modules ./node_modules

EXPOSE 5173

CMD ["pnpm", "run", "dev"]

################################################
# Build Stage
################################################
FROM base AS build

COPY --from=dependencies /app/node_modules ./node_modules
COPY . .

RUN pnpm run build

################################################
# Production Stage
################################################
FROM nginx:1.28-alpine AS production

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

COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80 443

CMD ["nginx", "-g", "daemon off;"]
