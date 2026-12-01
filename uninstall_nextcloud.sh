#!/data/data/com.termux/files/usr/bin/bash

read -p "WARNING: This will DELETE Nextcloud, your Notes, and all uploaded files in Debian. Continue? [y/N]: " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo "[1/4] Stopping Nextcloud & Redis..."
proot-distro run debian -- bash -c "pkill -9 apache2 2>/dev/null || true; pkill -9 redis-server 2>/dev/null || true; rm -f /var/run/apache2/apache2.pid" 2>/dev/null || true
pkill -9 -f "/usr/sbin/apache2" 2>/dev/null || true
pkill -9 -f "redis-server" 2>/dev/null || true

echo "[2/4] Removing Nextcloud files and packages inside Debian..."
proot-distro run debian -- bash -c "rm -rf /var/www/html/* /var/www/html/.[!.]* 2>/dev/null || true; apt purge -y apache2* php* redis-server* imagemagick* 2>/dev/null || true; apt autoremove -y --purge 2>/dev/null || true"

read -p "[3/4] Also delete the entire Debian PRoot container? [y/N]: " DEL_DEBIAN
if [[ "$DEL_DEBIAN" =~ ^[Yy]$ ]]; then
    proot-distro remove debian
    echo "[+] Debian PRoot environment removed."
fi

read -p "[4/4] Also delete all Nextcloud .sh scripts (including this one)? [y/N]: " DEL_SCRIPTS
if [[ "$DEL_SCRIPTS" =~ ^[Yy]$ ]]; then
    rm -f ~/install_dependencies_nextcloud.sh ~/setup_nextcloud.sh ~/install_nextcloud.sh ~/start_nextcloud.sh ~/stop_nextcloud.sh ~/update_nextcloud.sh ~/update-nextcloud.sh ~/finish_tune.sh ~/update-matrix.sh ~/uninstall_nextcloud.sh ~/nextcloud-latest.zip
    echo "[+] All Nextcloud scripts deleted."
fi

echo ""
echo "============================================="
echo "  Nextcloud Uninstalled!                     "
echo "============================================="
