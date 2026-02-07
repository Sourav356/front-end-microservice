FROM node:14-alpine AS deps

WORKDIR /app

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile --production


FROM node:14-alpine

WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules
COPY . .

# OpenShift / non-root friendly permissions
RUN chgrp -R 0 /app && chmod -R g=u /app \
 && mkdir -p /home/.cache \
 && chgrp -R 0 /home && chmod -R g=u /home

USER 1001

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD node -e "require('http').get('http://localhost:8079/health', res => process.exit(res.statusCode === 200 ? 0 : 1)).on('error', () => process.exit(1))"

#“Express defaults to development if NODE_ENV is not set. We explicitly set it in containers.”

ENV NODE_ENV=production

ENV PORT=8079

EXPOSE 8079

CMD ["node", "server.js"]
