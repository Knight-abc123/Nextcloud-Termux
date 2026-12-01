#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "[1/3] Installing Termux packages..."
pkg update -y
pkg install -y proot-distro curl wget tar bzip2 procps

echo "[2/3] Installing Debian environment..."
proot-distro install debian 2>/dev/null || echo "[*] Debian already installed."

echo "[3/3] Installing Apache, PHP modules, and Redis inside Debian..."
proot-distro run debian -- bash -c "apt update && apt install -y apache2 libapache2-mod-php php php-gd php-curl php-mbstring php-xml php-zip php-sqlite3 php-intl php-bcmath php-gmp php-apcu php-imagick php-redis imagemagick redis-server unzip wget bzip2 curl sqlite3"

echo "[+] Nextcloud dependencies installed!"
