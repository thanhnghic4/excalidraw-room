FROM node:22-alpine AS build

WORKDIR /excalidraw-room

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

COPY tsconfig.json ./
COPY src ./src
RUN yarn build

FROM node:22-alpine

WORKDIR /excalidraw-room
ENV NODE_ENV=production PORT=3002

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile --production && yarn cache clean

COPY --from=build /excalidraw-room/dist ./dist
COPY public ./public

USER node
EXPOSE 3002
HEALTHCHECK CMD wget -q -O /dev/null http://127.0.0.1:3002 || exit 1
CMD ["node", "dist/index.js"]
