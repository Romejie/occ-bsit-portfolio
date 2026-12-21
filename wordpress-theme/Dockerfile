# WordPress on Render (Web Service, runtime: Docker).
# The theme (all text + photos) is baked into the image. WordPress itself is
# installed automatically on first start by render-entrypoint.sh.
FROM wordpress:7.1.4-php8.2-apache

# WP-CLI: used by the startup script to install WordPress and activate the theme.
ADD --chmod=0755 https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar /usr/local/bin/wp

# The portfolio theme. The official image copies /usr/src/wordpress to the web root on start.
COPY occ-portfolio/ /usr/src/wordpress/wp-content/themes/occ-portfolio/

COPY --chmod=0755 render-entrypoint.sh /usr/local/bin/render-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/render-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/render-entrypoint.sh"]
