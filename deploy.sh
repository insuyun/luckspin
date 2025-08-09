#!/bin/bash

# Roulette Probability Calculator Deployment Script

echo "🚀 Starting deployment of Roulette Probability Calculator..."

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ This script must be run as root (use sudo)"
    exit 1
fi

# Get current directory
CURRENT_DIR=$(pwd)
APP_NAME="roulette"
APP_DIR="/var/www/$APP_NAME"

rm -rf $APP_DIR

# Load environment variables if config.env exists
if [ -f "$CURRENT_DIR/config.env" ]; then
    echo "📋 Loading configuration from config.env..."
    source "$CURRENT_DIR/config.env"
else
    echo "⚠️  No config.env found, using default values"
    echo "   Copy config.env.example to config.env to customize settings"
fi

# Set default values if not defined
APP_DIR=${APP_DIR:-"/var/www/$APP_NAME"}
APP_USER=${APP_USER:-"www-data"}
APP_GROUP=${APP_GROUP:-"www-data"}
NGINX_PORT=${NGINX_PORT:-80}
GUNICORN_PORT=${GUNICORN_PORT:-8000}
GUNICORN_WORKERS=${GUNICORN_WORKERS:-3}
DOMAIN_NAME=${DOMAIN_NAME:-"your-domain.com"}

echo "📁 Current directory: $CURRENT_DIR"
echo "📁 Target directory: $APP_DIR"
echo "👤 Application user: $APP_USER"
echo "🌐 Domain: $DOMAIN_NAME"
echo "🔧 Gunicorn workers: $GUNICORN_WORKERS"

# Update system packages
echo "📦 Updating system packages..."
apt update

# Install required packages
echo "📦 Installing required packages..."
apt install -y nginx python3-pip python3-venv

# Create application directory
echo "📁 Creating application directory..."
mkdir -p $APP_DIR

# Copy application files
echo "📋 Copying application files..."
cp -r $CURRENT_DIR/* $APP_DIR/
chown -R $APP_USER:$APP_GROUP $APP_DIR

# Create virtual environment
echo "🐍 Setting up Python virtual environment..."
cd $APP_DIR
python3 -m venv venv
source venv/bin/activate

# Install Python dependencies
echo "📦 Installing Python dependencies..."
pip install -r requirements.txt

# Create static directory if it doesn't exist
mkdir -p static

# Update Nginx configuration with domain name
echo "🔧 Setting up Nginx configuration..."
sed "s/your-domain.com/$DOMAIN_NAME/g" nginx_roulette.conf > nginx_roulette_temp.conf
cp nginx_roulette_temp.conf /etc/nginx/sites-available/$APP_NAME
rm nginx_roulette_temp.conf
ln -sf /etc/nginx/sites-available/$APP_NAME /etc/nginx/sites-enabled/

# Remove default Nginx site if it exists
if [ -f /etc/nginx/sites-enabled/default ]; then
    rm /etc/nginx/sites-enabled/default
fi

# Test Nginx configuration
echo "🔍 Testing Nginx configuration..."
nginx -t

if [ $? -eq 0 ]; then
    echo "✅ Nginx configuration is valid"
else
    echo "❌ Nginx configuration test failed"
    exit 1
fi

# Update Gunicorn service file with custom settings
echo "🔧 Setting up systemd service..."
sed "s|WorkingDirectory=.*|WorkingDirectory=$APP_DIR|g" gunicorn_roulette.service > gunicorn_temp.service
sed -i "s|User=.*|User=$APP_USER|g" gunicorn_temp.service
sed -i "s|Group=.*|Group=$APP_GROUP|g" gunicorn_temp.service
sed -i "s|--workers .*|--workers $GUNICORN_WORKERS|g" gunicorn_temp.service
sed -i "s|--chdir .*|--chdir $APP_DIR|g" gunicorn_temp.service
cp gunicorn_temp.service /etc/systemd/system/gunicorn_roulette.service
rm gunicorn_temp.service

# Reload systemd and enable service
systemctl daemon-reload
systemctl enable gunicorn_roulette.service

# Start the service
echo "🚀 Starting Gunicorn service..."
systemctl start gunicorn_roulette.service

# Check service status
if systemctl is-active --quiet gunicorn_roulette.service; then
    echo "✅ Gunicorn service is running"
else
    echo "❌ Gunicorn service failed to start"
    systemctl status gunicorn_roulette.service
    exit 1
fi

# Restart Nginx
echo "🔄 Restarting Nginx..."
systemctl restart nginx

# Check Nginx status
if systemctl is-active --quiet nginx; then
    echo "✅ Nginx is running"
else
    echo "❌ Nginx failed to start"
    systemctl status nginx
    exit 1
fi

# Set proper permissions
echo "🔐 Setting proper permissions..."
chown -R $APP_USER:$APP_GROUP $APP_DIR
chmod +x $APP_DIR/deploy.sh

echo "🎉 Deployment completed successfully!"
echo ""
echo "📋 Service Information:"
echo "   - Application URL: http://$DOMAIN_NAME/roulette"
echo "   - Health Check: http://$DOMAIN_NAME/roulette/health"
echo "   - Application Directory: $APP_DIR"
echo "   - Gunicorn Status: sudo systemctl status gunicorn_roulette.service"
echo "   - Nginx Status: sudo systemctl status nginx"
echo ""
echo "🔧 Useful Commands:"
echo "   - Restart Gunicorn: sudo systemctl restart gunicorn_roulette.service"
echo "   - Restart Nginx: sudo systemctl restart nginx"
echo "   - View Gunicorn logs: sudo journalctl -u gunicorn_roulette.service -f"
echo "   - View Nginx logs: sudo tail -f /var/log/nginx/access.log"
echo "   - Update application: sudo cp -r $CURRENT_DIR/* $APP_DIR/"
echo ""
echo "⚠️  Configuration:"
echo "   - Edit config.env to customize settings"
echo "   - Restart services after configuration changes" 