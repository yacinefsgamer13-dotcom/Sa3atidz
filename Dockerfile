FROM node:24-bookworm-slim
WORKDIR /app

COPY package*.json ./
COPY backend/package.json backend/package.json
RUN npm install

COPY backend ./backend
COPY frontend ./frontend

ENV NODE_ENV=production
EXPOSE 5000
WORKDIR /app/backend
CMD ["node", "src/server.js"]
