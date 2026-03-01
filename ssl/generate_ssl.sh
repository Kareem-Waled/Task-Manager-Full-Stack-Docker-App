#!/bin/bash
# ════════════════════════════════════════════════════
#  generate_ssl.sh
#  بيعمل Self-Signed SSL Certificate للـ HTTPS
#  شغله مرة واحدة قبل docker compose up
# ════════════════════════════════════════════════════

# لو أي أمر فشل، وقف الـ script فوراً
set -e

# المجلد اللي هنحط فيه الـ certificate
CERT_DIR="$(dirname "$0")/certs"

echo "📁 Creating certs directory..."
mkdir -p "$CERT_DIR"

echo "🔐 Generating self-signed SSL certificate..."

# openssl req: بيعمل certificate request وبيوقعه بنفسه
# -x509         → self-signed (مش محتاج Certificate Authority)
# -nodes        → مش هتطلب passphrase عند كل restart
# -days 365     → صالح لمدة سنة
# -newkey rsa:2048 → مفتاح RSA بطول 2048 bit
# -keyout       → المفتاح الخاص (Private Key)
# -out          → الشهادة (Certificate)
# -subj         → المعلومات اللي بتتكتب في الشهادة
#   C  = Country
#   ST = State
#   L  = City
#   O  = Organization
#   CN = Common Name (domain) — localhost هنا

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout "$CERT_DIR/nginx.key" \
  -out    "$CERT_DIR/nginx.crt" \
  -subj "/C=EG/ST=Cairo/L=Cairo/O=TaskManager/CN=localhost"

echo ""
echo "✅ SSL certificate generated successfully!"
echo "   📄 Certificate : $CERT_DIR/nginx.crt"
echo "   🔑 Private Key : $CERT_DIR/nginx.key"
echo ""
echo "⚠️  This is a self-signed certificate."
echo "    Your browser will show a warning — click 'Advanced → Proceed' to continue."
