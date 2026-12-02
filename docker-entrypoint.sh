#!/bin/sh
set -eux

# Check if the database file exists and is writable
if [ -f /srv/namubufferi/db.sqlite3 ]; then
    echo "Database file exists"
    ls -l /srv/namubufferi/db.sqlite3
    if [ ! -w /srv/namubufferi/db.sqlite3 ]; then
        echo "Warning: The database file is not writable. Attempting to change permissions."
        chmod 666 /srv/namubufferi/db.sqlite3 || true
    fi
else
    echo "Error: Database file does not exist. Please ensure it's in the correct location."
    exit 1
fi

# Ensure staticfiles directory is writable
if [ ! -w /srv/namubufferi/staticfiles ]; then
    echo "Warning: The staticfiles directory is not writable. Attempting to change permissions."
    chmod 777 /srv/namubufferi/staticfiles || true
fi

# Run migrations
# python manage.py migrate

# # Create superuser if it doesn't exist (this won't overwrite existing superuser)
# python manage.py createsuperuser --noinput || true

# # Load initial data (this is safe to run multiple times as it checks for existing data)
# python manage.py loadproducts ledger/fixtures/products.csv || true

# Remove stale compressed assets before rebuilding static files for this release.
python manage.py collectstatic --clear --noinput

exec "$@"