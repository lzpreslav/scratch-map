FROM node:24-alpine AS deps
WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn install --production --frozen-lockfile \
  && yarn cache clean

FROM node:24-alpine

ENV \
  NODE_ENV=production \
  APP_DIR=/app

# The runtime only runs `node server.js`; removing the package managers keeps
# their bundled-dependency CVEs out of the image.
RUN apk upgrade --no-cache \
  && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx \
            /usr/local/lib/node_modules/corepack /usr/local/bin/corepack \
            /opt/yarn-* /usr/local/bin/yarn /usr/local/bin/yarnpkg \
  && mkdir -p $APP_DIR/data \
  && chown -R node:node $APP_DIR

USER node
WORKDIR $APP_DIR

COPY --chown=node:node --from=deps /app/node_modules ./node_modules
COPY --chown=node:node . .

CMD [ "node", "server.js" ]
