# Step 1: Build stage
FROM docker.io/library/node:lts-alpine AS builder
WORKDIR /app

# Force clean installation
RUN rm -rf node_modules package-lock.json

COPY package*.json ./

RUN npm install --frozen-lockfile

COPY . .

# Fix issue with "tsc: Permission denied" error
RUN chmod -R +x /app/node_modules

RUN npm run build

# Step 2: Run stage with nginx
FROM docker.io/library/nginx:alpine

COPY --from=builder /app/dist /usr/share/nginx/html
COPY 40-config.sh /docker-entrypoint.d/40-config.sh
RUN chmod +x /docker-entrypoint.d/40-config.sh

EXPOSE 8081

RUN sed -i 's/listen       80;/listen 8081;/g' /etc/nginx/conf.d/default.conf
RUN sed -i 's/listen  [::]:80;/listen [::]:8081;/g' /etc/nginx/conf.d/default.conf

CMD ["nginx", "-g", "daemon off;"]
