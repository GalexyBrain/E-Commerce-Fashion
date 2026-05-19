#!/usr/bin/env bash
set -e

DB_NAME="ecartdb"
DB_USER="eshop_user"
DB_PASS="eshop_pass_123"

TOMCAT_SERVICE="tomcat9"
TOMCAT_HOME="/usr/share/tomcat9"

if [ -d "/var/lib/tomcat9/webapps" ]; then
  WEBAPPS_DIR="/var/lib/tomcat9/webapps"
else
  WEBAPPS_DIR="$TOMCAT_HOME/webapps"
fi

echo "Creating database and app user..."

SQL_FILE=$(mktemp)

cat > "$SQL_FILE" <<SQL
CREATE DATABASE IF NOT EXISTS $DB_NAME;
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
SQL

sudo mysql < "$SQL_FILE"
rm -f "$SQL_FILE"

echo "Importing database..."
sudo mysql "$DB_NAME" < database/20220529.sql

echo "Configuring Tomcat DB environment variables..."

sudo mkdir -p "/etc/systemd/system/$TOMCAT_SERVICE.service.d"

ENV_FILE="/tmp/eshop-db.conf"

cat > "$ENV_FILE" <<ENVCONF
[Service]
Environment="ESHOP_DB_URL=jdbc:mysql://localhost:3306/$DB_NAME?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
Environment="ESHOP_DB_USER=$DB_USER"
Environment="ESHOP_DB_PASSWORD=$DB_PASS"
ENVCONF

sudo cp "$ENV_FILE" "/etc/systemd/system/$TOMCAT_SERVICE.service.d/eshop-db.conf"
rm -f "$ENV_FILE"

echo "Reloading systemd..."
sudo systemctl daemon-reload

echo "Building Maven WAR..."
mvn clean package

WAR_FILE=$(find target -name "*.war" | head -n 1)

if [ -z "$WAR_FILE" ]; then
  echo "ERROR: No WAR file found in target/"
  exit 1
fi

echo "WAR found: $WAR_FILE"
echo "Deploying to: $WEBAPPS_DIR"

echo "Stopping Tomcat..."
sudo systemctl stop "$TOMCAT_SERVICE" || true

echo "Cleaning old deployment..."
sudo rm -rf "$WEBAPPS_DIR/eShop-Website-main"
sudo rm -f "$WEBAPPS_DIR/eShop-Website-main.war"

echo "Deploying new WAR..."
sudo cp "$WAR_FILE" "$WEBAPPS_DIR/eShop-Website-main.war"

echo "Starting Tomcat..."
sudo systemctl start "$TOMCAT_SERVICE"

echo ""
echo "Done bro."
echo "Open:"
echo "http://localhost:8080/eShop-Website-main/"
echo ""
echo "Demo login:"
echo "Email: demo@stylemart.com"
echo "Password: 123456"