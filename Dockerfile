FROM node:20-alpine AS build-angular
WORKDIR /app
COPY ./frontendJuan/package*.json ./
RUN npm install
COPY ./frontendJuan/ .
RUN npx ng build --configuration production

FROM php:8.2-fpm-alpine
WORKDIR /var/www

RUN docker-php-ext-install pdo pdo_mysql
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

COPY ./mybackend/ .
RUN composer install --no-dev --optimize-autoloader


COPY --from=build-angular /app/dist/frontendJuan/browser /var/www/public

RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache

EXPOSE 9000
CMD ["php-fpm"]