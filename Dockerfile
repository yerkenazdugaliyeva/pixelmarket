# One container serves the React build and the PHP API from the same address,
# so there is no CORS and the login cookie works everywhere.

# ---- 1. build the React frontend ----
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY fronted/package*.json ./
RUN npm ci
COPY fronted/ ./
ENV VITE_API_URL=/backend
RUN npx vite build

# ---- 2. PHP + Apache ----
FROM php:8.3-apache
RUN docker-php-ext-install pdo pdo_mysql \
 && a2enmod rewrite \
 && sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf

COPY --from=build /app/dist/ /var/www/html/
COPY backend/ /var/www/html/backend/

# React Router: any URL that is not a file or /backend/... returns index.html
RUN printf 'RewriteEngine On\nRewriteCond %%{REQUEST_URI} !^/backend/\nRewriteCond %%{REQUEST_FILENAME} !-f\nRewriteCond %%{REQUEST_FILENAME} !-d\nRewriteRule ^ /index.html [L]\n' > /var/www/html/.htaccess

# Render passes the port in $PORT
CMD sed -i "s/Listen 80/Listen ${PORT:-10000}/" /etc/apache2/ports.conf \
 && sed -i "s/:80>/:${PORT:-10000}>/" /etc/apache2/sites-available/000-default.conf \
 && apache2-foreground
