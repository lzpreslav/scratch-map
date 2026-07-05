FROM node:24-alpine AS deps
WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn install --production --frozen-lockfile \
  && yarn cache clean

FROM node:24-alpine

ENV \
  NODE_ENV=production \
  APP_DIR=/app

RUN apk upgrade --no-cache \
  && mkdir -p $APP_DIR/data \
  && chown -R node:node $APP_DIR

USER node
WORKDIR $APP_DIR

COPY --chown=node:node --from=deps /app/node_modules ./node_modules
COPY --chown=node:node . .

CMD [ "node", "server.js" ]
