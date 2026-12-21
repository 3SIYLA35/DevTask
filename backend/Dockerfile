FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
ENV PORT=600
EXPOSE 6000
CMD ["node", "server.js"]