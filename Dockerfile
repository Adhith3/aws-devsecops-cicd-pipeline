
FROM nginx:alpine

# Upgrade libxml2 to include the security fix
RUN apk upgrade --no-cache libxml2

COPY src/index.html /usr/share/nginx/html/index.html

EXPOSE 80
