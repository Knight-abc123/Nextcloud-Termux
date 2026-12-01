#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "[1/4] Configuring Apache & PHP..."
proot-distro run debian -- bash -c '
set -e
echo "Listen 0.0.0.0:8080" > /etc/apache2/ports.conf
a2enmod rewrite headers env dir mime

sed -i "s/^memory_limit = .*/memory_limit = 512M/" /etc/php/*/apache2/php.ini
sed -i "s/^upload_max_filesize = .*/upload_max_filesize = 16G/" /etc/php/*/apache2/php.ini
sed -i "s/^post_max_size = .*/post_max_size = 16G/" /etc/php/*/apache2/php.ini
sed -i "s/.*opcache.interned_strings_buffer.*/opcache.interned_strings_buffer=16/" /etc/php/*/apache2/php.ini
sed -i "s/.*opcache.memory_consumption.*/opcache.memory_consumption=128/" /etc/php/*/apache2/php.ini
sed -i "s/.*opcache.save_comments.*/opcache.save_comments=1/" /etc/php/*/apache2/php.ini
sed -i "s/.*opcache.revalidate_freq.*/opcache.revalidate_freq=1/" /etc/php/*/apache2/php.ini
grep -q "apc.enable_cli=1" /etc/php/*/mods-available/apcu.ini || echo "apc.enable_cli=1" >> /etc/php/*/mods-available/apcu.ini
grep -q "extension=redis" /etc/php/*/apache2/php.ini || echo "extension=redis" >> /etc/php/*/apache2/php.ini
grep -q "extension=redis" /etc/php/*/cli/php.ini || echo "extension=redis" >> /etc/php/*/cli/php.ini
'

proot-distro run debian -- bash -c 'printf "<VirtualHost 0.0.0.0:8080>\n    DocumentRoot /var/www/html\n    Header always set Strict-Transport-Security \"max-age=15552000; includeSubDomains\"\n    RewriteEngine On\n    RewriteRule ^/_matrix/push/v1/notify(.*)$ /index.php/apps/uppush/gateway/matrix\$1 [QSA,L]\n    <Directory /var/www/html/>\n        Options Indexes FollowSymLinks\n        AllowOverride All\n        Require all granted\n    </Directory>\n</VirtualHost>\n" > /etc/apache2/sites-available/000-default.conf'

echo "[2/4] Downloading Nextcloud (IPv4, resumable)..."
wget -4 -c --timeout=20 -O ~/nextcloud-latest.zip https://download.nextcloud.com/server/releases/latest.zip

echo "[3/4] Extracting Nextcloud & setting permissions..."
proot-distro run debian -- bash -c '
set -e
cd /var/www/html
rm -rf * .[!.]* 2>/dev/null || true
unzip -o /data/data/com.termux/files/home/nextcloud-latest.zip | grep --line-buffered "creating:" || true
shopt -s dotglob
mv nextcloud/* .
rmdir nextcloud
echo "[*] Setting www-data ownership (~1 min)..."
chown -R www-data:www-data /var/www/html
chmod +x /var/www/html/occ
'
rm -f ~/nextcloud-latest.zip

echo "[4/4] Nextcloud setup complete!"
if [ -x ~/start_nextcloud.sh ]; then
    ~/start_nextcloud.sh
else
    echo "[*] Run ./start_nextcloud.sh to start the server."
fi
