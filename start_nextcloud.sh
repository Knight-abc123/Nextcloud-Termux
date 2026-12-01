#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "[1/3] Keeping Android awake..."
termux-wake-lock

echo "[2/3] Starting Redis & Apache (Nextcloud)..."
# Start Redis inside Debian
proot-distro run debian -- redis-server --daemonize yes

# Clean stale PID lock and launch Apache in background
proot-distro run debian -- bash -c "
source /etc/apache2/envvars
mkdir -p /var/run/apache2 /var/lock/apache2 /var/log/apache2
rm -f /var/run/apache2/apache2.pid
"
nohup proot-distro run debian -- bash -c "source /etc/apache2/envvars && /usr/sbin/apache2 -DFOREGROUND" > /dev/null 2>&1 &

sleep 3

echo "[3/3] Verifying server..."
if curl -sI http://127.0.0.1:8080 | grep -q "200\|302"; then
    echo ""
    echo "============================================="
    echo "  Nextcloud is Online!                       "
    echo "  Local Address: http://127.0.0.1:8080       "
    echo "============================================="
else
    echo "[-] Warning: Server not responding on 8080. Check /var/log/apache2/error.log"
fi
