#!/bin/bash
# Server-side Initialization Script (Run on Server)

echo "🚀 Starting Server Environment Setup..."

# 1. Update and install Nginx
sudo apt update
sudo apt install nginx -y

# 2. Create web directory and set permissions
# เรามอบสิทธิ์ให้ User 'deploy' เป็นเจ้าของโฟลเดอร์
# เพื่อให้สามารถ rsync ไฟล์จาก Client เข้ามาได้
sudo mkdir -p /var/www/my-static-site
sudo chown -R deploy:deploy /var/www/my-static-site
sudo chmod -R 755 /var/www/my-static-site

# 3. Handle Nginx Configuration
echo "⚙️ Configuring Nginx Server Block..."
# ตรวจสอบว่าไฟล์ nginx.conf อยู่ใน directory ปัจจุบันก่อน copy
if [ -f "./nginx.conf" ]; then
    sudo cp ./nginx.conf /etc/nginx/sites-available/my-static-site
    sudo ln -sf /etc/nginx/sites-available/my-static-site /etc/nginx/sites-enabled/
else
    echo "❌ Error: nginx.conf not found in current directory!"
    exit 1
fi

# 4. Remove default config to avoid conflict
sudo rm -f /etc/nginx/sites-enabled/default

# 5. Test and Restart Nginx
echo "🔍 Testing Nginx configuration..."
if sudo nginx -t; then
    sudo systemctl restart nginx
    echo "✅ Server is ready to receive deployments!"
else
    echo "❌ Nginx configuration test failed!"
    exit 1
fi
