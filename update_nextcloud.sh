#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "[1/4] Preventing Android sleep..."
termux-wake-lock || true

echo "[2/4] Updating Debian packages & fixing PHP Redis/igbinary..."
proot-distro run debian -- bash -c '
set -e
sed -i "/^extension=redis/d" /etc/php/*/apache2/php.ini /etc/php/*/cli/php.ini 2>/dev/null || true
apt update -y
apt upgrade -y
apt install -y php-igbinary php-redis
phpenmod igbinary redis || true
'

echo "[3/4] Running Nextcloud core updater & app updates..."
proot-distro run debian -- bash -c '
set -e
if [ ! -f /var/www/html/config/config.php ] || ! grep -q "datadirectory" /var/www/html/config/config.php; then
    echo "[-] Nextcloud has not finished initial web setup yet (missing config.php / datadirectory)."
    echo "[*] Open http://127.0.0.1:8080 or https://cloud.503305404.xyz to create your admin account first."
    exit 0
fi

chown -R www-data:www-data /var/www/html/config
su -s /bin/bash www-data -c "php /var/www/html/updater/updater.phar --no-interaction"
su -s /bin/bash www-data -c "php /var/www/html/occ upgrade" || true
su -s /bin/bash www-data -c "php /var/www/html/occ maintenance:mode --off" || true
su -s /bin/bash www-data -c "php /var/www/html/occ app:update --all" || true
su -s /bin/bash www-data -c "php /var/www/html/occ db:add-missing-indices" || true
su -s /bin/bash www-data -c "php /var/www/html/occ db:add-missing-columns" || true
'

echo "[4/4] Restarting Apache to refresh PHP cache..."
if pgrep -f "/usr/sbin/apache2" > /dev/null; then
    pkill -9 -f "/usr/sbin/apache2" || true
    sleep 1
    [ -x ~/start_nextcloud.sh ] && ~/start_nextcloud.sh
fi

echo ""
echo "============================================="
echo "  Nextcloud Update Finished!                 "
echo "============================================="
