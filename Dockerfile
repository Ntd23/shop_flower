FROM php:8.3-apache

COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN install-php-extensions gd zip pdo_mysql opcache bcmath intl exif calendar

COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

RUN a2enmod rewrite 

ENV APACHE_DOCUMENT_ROOT /var/www/html/public

RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

WORKDIR /var/www/html
COPY . .

RUN mkdir -p storage/logs storage/framework/cache/data storage/framework/sessions storage/framework/views bootstrap/cache \
	&& cp .env.example .env \
	&& composer i --no-dev --optimize-autoloader --no-interaction \
	&& php artisan vendor:publish --tag=laravel-assets --ansi --force \
	&& php artisan cms:publish:assets \
	&& chown -R www-data:www-data public \
	&& chown -R www-data:www-data bootstrap/cache \
	&& chown -R www-data:www-data storage \
	&& rm .env

RUN mv custom.ini /usr/local/etc/php/conf.d/php.ini