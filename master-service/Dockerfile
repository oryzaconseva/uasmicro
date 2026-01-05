FROM php:latest

WORKDIR /var/www/html

RUN apt-get update && apt-get install -y git zip unzip

RUN docker-php-ext-install pdo pdo_mysql mysqli

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

EXPOSE 2001

CMD [ "php", "-S", "0.0.0.0:2001", "-t", "public" ]
