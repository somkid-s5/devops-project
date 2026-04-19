#!/bin/bash
# Client-side Deployment Script using rsync

# --- Variables ---
SERVER_IP="your_server_ip" # ใส่ IP Server ของคุณที่นี่
REMOTE_USER="deploy"       # User ที่เราสร้างไว้ใน Lab 01
REMOTE_DIR="/var/www/my-static-site"

echo "🚀 Starting Deployment to $SERVER_IP..."

# 1. ตรวจสอบว่าไฟล์พร้อมไหม
if [ ! -f "index.html" ] || [ ! -f "style.css" ]; then
    echo "❌ Error: Website files not found!"
    exit 1
fi

# 2. ใช้ rsync ส่งไฟล์ไปยัง Server (ผ่าน SSH)
# -a: archive mode (รักษา permissions)
# -v: verbose (แสดงรายละเอียด)
# -z: compress (บีบอัดข้อมูลตอนส่ง)
# -P: show progress
echo "📦 Transferring files..."
rsync -avzP ./index.html ./style.css $REMOTE_USER@$SERVER_IP:$REMOTE_DIR/

if [ $? -eq 0 ]; then
    echo "✅ Deployment Successful!"
    echo "🌍 Visit: http://$SERVER_IP"
else
    echo "❌ Deployment Failed! Check SSH connection."
fi
