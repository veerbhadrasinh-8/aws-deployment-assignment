FROM node:22-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts && npm cache clean --force
COPY server.js .
COPY public ./public
USER node
ENV HOST=0.0.0.0
EXPOSE 3000
CMD ["node", "server.js"]
