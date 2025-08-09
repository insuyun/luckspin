#!/bin/bash

# Roulette Probability Calculator Uninstall Script

echo "🗑️  Starting uninstallation of Roulette Probability Calculator..."

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ This script must be run as root (use sudo)"
    exit 1
fi

# Get current directory
CURRENT_DIR=$(pwd)
APP_NAME="roulette"
APP_DIR="/var/www/$APP_NAME"

# Load environment variables if config.env exists
if [ -f "$CURRENT_DIR/config.env" ]; then
    echo "📋 Loading configuration from config.env..."
    source "$CURRENT_DIR/config.env"
else
    echo "⚠️  No config.env found, using default values"
fi

# Set default values if not defined
APP_DIR=${APP_DIR:-"/var/www/$APP_NAME"}
APP_USER=${APP_USER:-"www-data"}
APP_GROUP=${APP_GROUP:-"www-data"}

echo "📁 Application directory: $APP_DIR"
echo "👤 Application user: $APP_USER"

# Confirm uninstallation
echo ""
echo "⚠️  WARNING: This will remove the application!"
echo "   - Stop and disable Gunicorn service"
echo "   - Remove application files from $APP_DIR"
echo "   - Remove Nginx site configuration"
echo ""
read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Uninstallation cancelled"
    exit 1
fi

echo "🚀 Starting uninstallation process..."

# Stop and disable services
echo "🛑 Stopping Gunicorn service..."
systemctl stop gunicorn_roulette.service 2>/dev/null || true
systemctl disable gunicorn_roulette.service 2>/dev/null || true

# Remove systemd service file
echo "🗑️  Removing systemd service..."
rm -f /etc/systemd/system/gunicorn_roulette.service
systemctl daemon-reload

# Remove Nginx site configuration
echo "🗑️  Removing Nginx site configuration..."
rm -f /etc/nginx/sites-enabled/$APP_NAME
rm -f /etc/nginx/sites-available/$APP_NAME

# Test Nginx configuration
echo "🔍 Testing Nginx configuration..."
nginx -t

if [ $? -eq 0 ]; then
    echo "✅ Nginx configuration is valid"
else
    echo "⚠️  Nginx configuration test failed, but continuing..."
fi

# Restart Nginx
echo "🔄 Restarting Nginx..."
systemctl restart nginx

# Remove application files
echo "🗑️  Removing application files..."
if [ -d "$APP_DIR" ]; then
    rm -rf "$APP_DIR"
    echo "✅ Removed application directory: $APP_DIR"
else
    echo "⚠️  Application directory not found: $APP_DIR"
fi

# Remove default directory if it exists and is different
if [ -d "/var/www/roulette" ] && [ "$APP_DIR" != "/var/www/roulette" ]; then
    rm -rf "/var/www/roulette"
    echo "✅ Removed default application directory: /var/www/roulette"
fi

# Final status check
echo ""
echo "📋 Uninstallation Summary:"
echo "   - Gunicorn service: $(systemctl is-active gunicorn_roulette.service 2>/dev/null || echo 'stopped')"
echo "   - Nginx site config: $(test -f /etc/nginx/sites-available/roulette && echo 'exists' || echo 'removed')"
echo "   - Application directory: $(test -d "$APP_DIR" && echo 'exists' || echo 'removed')"

echo ""
echo "🎉 Uninstallation completed successfully!"
echo ""
echo "📝 What was removed:"
echo "   ✅ Gunicorn service and configuration"
echo "   ✅ Nginx site configuration"
echo "   ✅ Application files and virtual environment"
echo "   ✅ Systemd service file"
echo ""
echo "🔄 To reinstall, run:"
echo "   sudo ./deploy.sh" 