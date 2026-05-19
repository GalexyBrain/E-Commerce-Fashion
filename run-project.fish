#!/usr/bin/env fish

set DB_NAME "ecartdb"
set DB_USER "eshop_user"
set DB_PASS "eshop_pass_123"

set TOMCAT_SERVICE "tomcat9"
set TOMCAT_HOME "/usr/share/tomcat9"

if test -d "/var/lib/tomcat9/webapps"
    set WEBAPPS_DIR "/var/lib/tomcat9/webapps"
else
    set WEBAPPS_DIR "$TOMCAT_HOME/webapps"
end

echo "Creating database and app user..."

set SQL_FILE (mktemp)

echo "CREATE DATABASE IF NOT EXISTS $DB_NAME;" > $SQL_FILE
echo "CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';" >> $SQL_FILE
echo "GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';" >> $SQL_FILE
echo "FLUSH PRIVILEGES;" >> $SQL_FILE

sudo mysql < $SQL_FILE
rm -f $SQL_FILE

echo "Importing database..."
sudo mysql $DB_NAME < database/20220529.sql

echo "Configuring Tomcat DB environment variables..."

sudo mkdir -p /etc/systemd/system/$TOMCAT_SERVICE.service.d

set ENV_FILE "/tmp/eshop-db.conf"

echo "[Service]" > $ENV_FILE
echo "Environment=\"ESHOP_DB_URL=jdbc:mysql://localhost:3306/$DB_NAME?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC\"" >> $ENV_FILE
echo "Environment=\"ESHOP_DB_USER=$DB_USER\"" >> $ENV_FILE
echo "Environment=\"ESHOP_DB_PASSWORD=$DB_PASS\"" >> $ENV_FILE

sudo cp $ENV_FILE /etc/systemd/system/$TOMCAT_SERVICE.service.d/eshop-db.conf
rm -f $ENV_FILE

echo "Reloading systemd..."
sudo systemctl daemon-reload

echo "Building Maven WAR..."
mvn clean package; or exit 1

set WAR_FILE (find target -name "*.war" | head -n 1)

if test -z "$WAR_FILE"
    echo "ERROR: No WAR file found in target/"
    exit 1
end

echo "WAR found: $WAR_FILE"
echo "Deploying to: $WEBAPPS_DIR"

echo "Stopping Tomcat..."
sudo systemctl stop $TOMCAT_SERVICE; or true

echo "Cleaning old deployment..."
sudo rm -rf "$WEBAPPS_DIR/eShop-Website-main"
sudo rm -f "$WEBAPPS_DIR/eShop-Website-main.war"

echo "Deploying new WAR..."
sudo cp "$WAR_FILE" "$WEBAPPS_DIR/eShop-Website-main.war"; or exit 1

echo "Starting Tomcat..."
sudo systemctl start $TOMCAT_SERVICE; or exit 1

echo ""
echo "Done bro."
echo "Open:"
echo "http://localhost:8080/eShop-Website-main/"
echo ""
echo "Demo login:"
echo "Email: demo@stylemart.com"
echo "Password: 123456"