#!/data/data/com.termux/files/usr/bin/bash

echo "[1/2] Stopping Apache (Nextcloud) & Redis..."
proot-distro run debian -- bash -c "pkill -9 apache2 2>/dev/null || true; pkill -9 redis-server 2>/dev/null || true; rm -f /var/run/apache2/apache2.pid" 2>/dev/null || true

pkill -9 -f "/usr/sbin/apache2" 2>/dev/null || true
pkill -9 -f "redis-server" 2>/dev/null || true
sleep 1

echo "[2/2] Verifying ports are closed..."
if ! curl -sI http://127.0.0.1:8080 >/dev/null 2>&1; then
    echo "[+] Nextcloud and Redis stopped."
else
    echo "[-] Warning: Port 8080 is still responding."
fi
