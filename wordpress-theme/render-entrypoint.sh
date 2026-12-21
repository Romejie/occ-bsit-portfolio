#!/bin/bash
# Startup script for the Render Docker service.
#  1. makes Apache listen on Render's $PORT
#  2. maps the DB_* environment variables to the official WordPress image
#  3. starts Apache (official entrypoint creates wp-config.php)
#  4. in the background: installs WordPress (first start only) and activates the theme
set -eu

PORT="${PORT:-10000}"

# ---- required settings (set them in the Render dashboard -> Environment) ----
: "${DB_HOST:?Set DB_HOST (host or host:port of your MySQL database)}"
: "${DB_USER:?Set DB_USER}"
: "${DB_PASSWORD:?Set DB_PASSWORD}"
: "${DB_NAME:?Set DB_NAME}"
: "${WP_ADMIN_USER:?Set WP_ADMIN_USER (the admin username you want)}"
: "${WP_ADMIN_PASSWORD:?Set WP_ADMIN_PASSWORD (a strong password)}"
: "${WP_ADMIN_EMAIL:?Set WP_ADMIN_EMAIL (your real email)}"

SITE_URL="${SITE_URL:-${RENDER_EXTERNAL_URL:-http://localhost:${PORT}}}"
SITE_URL="${SITE_URL%/}"
SITE_TITLE="${SITE_TITLE:-OCC BSIT Portfolio}"

# ---- Apache must listen on the port Render gives us ----
sed -i "s/^Listen 80\$/Listen ${PORT}/" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

# ---- database settings for the official WordPress image ----
export WORDPRESS_DB_HOST="$DB_HOST"
export WORDPRESS_DB_USER="$DB_USER"
export WORDPRESS_DB_PASSWORD="$DB_PASSWORD"
export WORDPRESS_DB_NAME="$DB_NAME"
# TiDB (and some other MySQL-compatible servers) do not support utf8mb4_unicode_520_ci.
# WordPress automatically UPGRADES utf8mb4_unicode_ci to utf8mb4_unicode_520_ci, so we must use
# a different collation that it leaves alone: utf8mb4_general_ci.
export WORDPRESS_DB_CHARSET="${DB_CHARSET:-utf8mb4}"
export WORDPRESS_DB_COLLATE="${DB_COLLATE:-utf8mb4_general_ci}"

EXTRA="define('WP_HOME', '${SITE_URL}'); define('WP_SITEURL', '${SITE_URL}');
define('WP_AUTO_UPDATE_CORE', false); define('AUTOMATIC_UPDATER_DISABLED', true);
if (isset(\$_SERVER['HTTP_X_FORWARDED_PROTO']) && \$_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') { \$_SERVER['HTTPS'] = 'on'; }"
if [ "${DB_SSL:-false}" = "true" ]; then
  EXTRA="${EXTRA}
define('MYSQL_CLIENT_FLAGS', MYSQLI_CLIENT_SSL);"
fi
export WORDPRESS_CONFIG_EXTRA="$EXTRA"

# ---- prints the REAL database error (never prints the password) ----
db_diagnose() {
  php -r '
    $h = getenv("DB_HOST"); $port = 3306;
    if (strpos($h, ":") !== false) { list($h, $port) = explode(":", $h, 2); }
    mysqli_report(MYSQLI_REPORT_OFF);
    $m = mysqli_init();
    $flags = (getenv("DB_SSL") === "true") ? MYSQLI_CLIENT_SSL : 0;
    $ok = @$m->real_connect($h, getenv("DB_USER"), getenv("DB_PASSWORD"), getenv("DB_NAME"), (int)$port, null, $flags);
    if ($ok) {
      echo "OK: connected to $h:$port as " . getenv("DB_USER") . "\n";
      $col = getenv("WORDPRESS_DB_COLLATE") ?: "utf8mb4_general_ci";
      $q = "CREATE TABLE IF NOT EXISTS occ_probe (id INT) DEFAULT CHARACTER SET utf8mb4 COLLATE " . $col;
      if ($m->query($q)) { echo "OK: can create tables (collation $col)\n"; $m->query("DROP TABLE IF EXISTS occ_probe"); }
      else { echo "FAILED creating a table (collation $col): [" . $m->errno . "] " . $m->error . "\n"; }
    } else {
      echo "FAILED connecting to $h:$port as " . getenv("DB_USER") . " (db=" . getenv("DB_NAME") . ", ssl=" . getenv("DB_SSL") . "): [" . $m->connect_errno . "] " . $m->connect_error . "\n";
    }
  ' 2>&1 | sed 's/^/[render] DB check: /'
}

# ---- background job: install WordPress once, activate the theme ----
install_wordpress() {
  cd /var/www/html || exit 0
  for _ in $(seq 1 60); do [ -f wp-config.php ] && break; sleep 2; done

  for _ in $(seq 1 60); do
    if wp core is-installed --allow-root 2>/dev/null; then
      echo "[render] WordPress is already installed."
      break
    fi
    if wp core install --allow-root --skip-email \
         --url="$SITE_URL" --title="$SITE_TITLE" \
         --admin_user="$WP_ADMIN_USER" --admin_password="$WP_ADMIN_PASSWORD" --admin_email="$WP_ADMIN_EMAIL"; then
      echo "[render] WordPress installed."
      break
    fi
    echo "[render] Database not ready (or wrong DB settings). Retrying in 5 s..."
    db_diagnose
    sleep 5
  done

  # Activating the theme creates Home / Gerome / Leah / Marvin and the pretty links.
  wp theme activate occ-portfolio --allow-root || true
  wp option get siteurl --allow-root >/dev/null 2>&1 || true   # loads WordPress once so the theme's setup hook runs
  wp rewrite flush --allow-root >/dev/null 2>&1 || true
  echo "[render] Setup finished. Site: ${SITE_URL}"
}

install_wordpress &

exec docker-entrypoint.sh apache2-foreground
