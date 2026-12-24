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

RUN apk add --no-cache libc6-compat bash && \
    corepack enable && corepack prepare pnpm@12.29.0 --activate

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

EXPOSE 3000

CMD ["pnpm", "run", "dev"]

################################################
# Build Stage
################################################
FROM base AS build

COPY --from=dependencies /app/node_modules ./node_modules
COPY . .

RUN pnpm run build && pnpm prune --prod

################################################
# Production Stage
################################################
FROM ${NODE_BASE} AS production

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

WORKDIR /app

ENV NODE_ENV=production
ENV APP_VERSION=${VERSION}
ENV APP_REVISION=${REVISION}

RUN addgroup -S matchaGroup && adduser -S matcha -G matchaGroup

COPY --from=build --chown=matcha:matchaGroup /app/package.json ./package.json
COPY --from=build --chown=matcha:matchaGroup /app/node_modules ./node_modules
COPY --from=build --chown=matcha:matchaGroup /app/dist ./dist

USER matcha

EXPOSE 3000

CMD ["node", "dist/index.js"]
