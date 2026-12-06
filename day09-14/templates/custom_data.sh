#!/usr/bin/env bash
# VMSS bootstrap (test use): Apache + PHP serving a pinned, checksum-verified app.
set -Eeuo pipefail

APP_URL="https://raw.githubusercontent.com/Azure/vm-scale-sets/b06cb5ea33ec381b7faeaf3a0682be15f0a7e434/terraform/terraform-tutorial/app/index.php"
APP_SHA256="ce5301368a3ece807c3560ef851794ee117d2f0bb0650d035231128fb9e71bf1"

export DEBIAN_FRONTEND=noninteractive

# Wait for the dpkg/apt lock instead of failing (cloud-init and unattended-upgrades hold it at first boot).
apt-get -y -qq -o DPkg::Lock::Timeout=300 update
apt-get -y -qq -o DPkg::Lock::Timeout=300 install --no-install-recommends \
  apache2 libapache2-mod-php php php-curl ufw

# Host firewall: only SSH and HTTP in.
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw --force enable

# Don't leak versions, no directory listing, no TRACE; never show PHP errors to clients.
cat > /etc/apache2/conf-available/hardening.conf <<'EOF'
ServerTokens Prod
ServerSignature Off
TraceEnable Off
<Directory /var/www/>
    Options -Indexes
</Directory>
EOF
a2enconf -q hardening

for d in /etc/php/*/apache2/conf.d; do
  printf 'expose_php = Off\ndisplay_errors = Off\n' > "${d}/99-hardening.ini"
done

# Deploy the app: HTTPS-only download, checksum verified, root-owned (read-only to www-data).
tmp="$(mktemp)"
trap 'rm -f "${tmp}"' EXIT
curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 \
  --retry 5 --retry-delay 3 --max-time 60 --output "${tmp}" "${APP_URL}"
echo "${APP_SHA256}  ${tmp}" | sha256sum --check --strict --quiet

rm -f /var/www/html/index.html   # default page would shadow index.php
install -m 0644 -o root -g root "${tmp}" /var/www/html/index.php

apache2ctl configtest
systemctl enable apache2
systemctl restart apache2
