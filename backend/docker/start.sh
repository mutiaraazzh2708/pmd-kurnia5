#!/usr/bin/env bash
set -e

PORT="${PORT:-10000}"

# Sesuaikan port Apache dengan environment PORT dari Render
sed -i "s/Listen 80/Listen ${PORT}/g" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/g" /etc/apache2/sites-available/000-default.conf

# Jika memakai Aiven MySQL dan mengisi isi sertifikat di env DB_SSL_CA_PEM
if [ -n "${DB_SSL_CA_PEM:-}" ]; then
    printf '%b\n' "${DB_SSL_CA_PEM}" > /tmp/db-ca.pem
    chmod 644 /tmp/db-ca.pem
    export MYSQL_ATTR_SSL_CA="/tmp/db-ca.pem"
fi

# Pastikan folder runtime Laravel siap & writable oleh Apache
mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache

# Pastikan konfigurasi dibaca segar dari env Render
php artisan config:clear

# Jalankan migrasi otomatis (dengan retry singkat bila DB cloud baru bangun)
for i in 1 2 3; do
    if php artisan migrate --force; then
        break
    fi
    if [ "$i" -eq 3 ]; then
        echo "Migrasi gagal setelah 3 percobaan."
        exit 1
    fi
    echo "Database belum siap, mencoba ulang dalam 5 detik ($i/3)..."
    sleep 5
done

# Seed awal hanya sekali saat RUN_SEED=true dan tabel users masih kosong
if [ "${RUN_SEED:-false}" = "true" ]; then
    USER_COUNT=$(php -r '
        require "vendor/autoload.php";
        $app = require_once "bootstrap/app.php";
        $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
        echo Illuminate\Support\Facades\DB::table("users")->count();
    ')
    if [ "${USER_COUNT}" = "0" ]; then
        echo "Tabel users kosong — menjalankan db:seed..."
        php artisan db:seed --force
    else
        echo "Tabel users sudah berisi ${USER_COUNT} data — melewati db:seed."
    fi
fi

# Optimasi cache produksi
php artisan config:cache
php artisan route:cache

chown -R www-data:www-data storage bootstrap/cache

echo "Menjalankan Apache pada port ${PORT}..."
exec apache2-foreground
