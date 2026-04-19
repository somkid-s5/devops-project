# 02 - Static Site Server 🌐

![Status](https://img.shields.io/badge/Status-Completed-success?style=flat-square)
![Category](https://img.shields.io/badge/Category-Infrastructure-blue?style=flat-square)
![Tool](https://img.shields.io/badge/Tool-Nginx-green?style=flat-square)

> **Goal:** Build and deploy a static website (HTML/CSS) using Nginx and manage it through systemd following the [Roadmap.sh](https://roadmap.sh/projects/static-site-server) standard.

---

## 📖 Introduction
This lab demonstrates a real-world DevOps workflow by decoupling **Infrastructure Setup** (Server configuration) from **Application Deployment** (Code sync). We use Nginx as a high-performance web server and `rsync` for efficient, secure file transfers.

### 🏗️ Workflow Diagram
```mermaid
graph LR
    A[Local PC / Client] -- "rsync (over SSH)" --> B[Ubuntu Server]
    subgraph "Server Side"
        B -- "Hosts files in" --> C["/var/www/my-static-site"]
        D["systemd (nginx.service)"] -- "Manages" --> E[Nginx Process]
        E -- "Serves" --> C
    end
    F[User Browser] -- "HTTP (Port 80)" --> E
```

---

## 📂 Project Structure
```text
02-nginx-static-server/
├── screenshots/        # Project execution images
├── deploy.sh           # Local script to sync files to server
├── index.html          # Main website content
├── nginx.conf          # Nginx site configuration
├── setup.sh            # Server preparation script
├── style.css           # Website styling
└── README.md           # Documentation (You are here)
```

---

## 🛠️ Technical Stack
| Component | Technology | Role |
| :--- | :--- | :--- |
| **Server OS** | Ubuntu 22.04+ | Hosting Environment |
| **Web Server** | Nginx | Serving static content |
| **CI/CD Lite** | rsync + SSH | Deployment mechanism |
| **Service Mgr** | systemd | Ensuring high availability |

---

## 📋 Prerequisites
Before you begin, ensure you have:
1. **Ubuntu Server:** A VM or Cloud Instance (AWS/DigitalOcean/Local Proxmox).
2. **SSH Access:** You should be able to SSH into the server as a user with `sudo` privileges.
3. **Lab 01 Environment:** A user named `deploy` should exist on the server (recommended from the previous lab).
4. **Local Tools:** Linux, macOS, or WSL (Windows) with `rsync` installed.

---

## 🚀 Step-by-Step Implementation

### Step 1: Initialize the Server
Run the setup script on your **Remote Server**. This script automates Nginx installation and permission settings.

```bash
# 1. SSH into your server
ssh your_user@your_server_ip

# 2. Clone or Copy setup.sh and nginx.conf to the server
# 3. Execute the setup script
chmod +x setup.sh
sudo ./setup.sh
```

<div align="center">
  <img src="screenshots/image2.png" width="800">
  <p><i>รูปที่ 1: หน้าจอเริ่มต้นของ Nginx (Welcome to Nginx) หลังติดตั้งเสร็จสิ้น</i></p>
</div>

> [!IMPORTANT]
> The `setup.sh` script creates `/var/www/my-static-site` and gives ownership to the `deploy` user. This ensures security by not using `root` for web content.

### Step 2: Configure Nginx
The `nginx.conf` provided in this lab is optimized for static content.
*   **Root:** Set to `/var/www/my-static-site`.
*   **Gzip:** Enabled for faster page loads.
*   **Logs:** Custom paths at `/var/log/nginx/static-site_access.log`.

### Step 3: Local Development
Ensure your website files are ready in the `02-nginx-static-server` directory on your **Local Machine**.
- `index.html`: The main page.
- `style.css`: The visual styling.

### Step 4: Deploy the Site
Update the variables in `deploy.sh` on your **Local Machine** and run it.

```bash
# On your local terminal:
# 1. Edit deploy.sh with your Server IP
# Change SERVER_IP="your_server_ip" to your actual server IP address
nano deploy.sh

# 2. Run deployment
chmod +x deploy.sh
./deploy.sh
```

<div align="center">
  <img src="screenshots/image3.png" width="800">
  <p><i>รูปที่ 2: การรันสคริปต์ deploy.sh เพื่อส่งไฟล์ผ่าน rsync (Incremental Transfer)</i></p>
</div>

> [!TIP]
> After deployment, any changes you make to `index.html` or `style.css` locally can be pushed instantly by running `./deploy.sh` again. `rsync` will only upload the differences!

---

## ⚙️ Service Management
Monitor and manage your Nginx service using `systemd` commands:

| Command | Description |
| :--- | :--- |
| `sudo systemctl status nginx` | Check if the server is running |
| `sudo systemctl restart nginx` | Apply new configuration changes |
| `sudo systemctl stop nginx` | Stop the web server |
| `sudo journalctl -u nginx -f` | View real-time service logs |

<div align="center">
  <img src="screenshots/image1.png" width="800">
  <p><i>รูปที่ 3: การตรวจสอบสถานะ service nginx ผ่าน systemd</i></p>
</div>

---

## ✅ Verification
1.  **Browser Test:** Open `http://your_server_ip` in your browser. You should see the "Static Site Server" page.

<div align="center">
  <img src="screenshots/image4.png" width="800">
  <p><i>รูปที่ 4: เว็บไซต์ที่ถูก Deploy สำเร็จและแสดงผลผ่าน Browser</i></p>
</div>

2.  **Log Check:** Verify traffic by checking the custom logs:
    ```bash
    tail -f /var/log/nginx/static-site_access.log
    ```
3.  **Permission Check:** Ensure files are owned by `deploy`:
    ```bash
    ls -la /var/www/my-static-site
    ```

---

## 📝 Lab Insights & Troubleshooting

### 1. 403 Forbidden Error
*   **Cause:** Nginx doesn't have permissions to read your files.
*   **Fix:** Ensure the directory has `o+rx` permissions: `sudo chmod -R 755 /var/www/my-static-site`.

### 2. 404 Not Found
*   **Cause:** The `index.html` file is missing or in the wrong directory.
*   **Fix:** Verify file path: `ls /var/www/my-static-site/index.html`.

### 3. SSH Connection Refused
*   **Cause:** Server IP is wrong or SSH service is down.
*   **Fix:** Ping the server and ensure you can `ssh deploy@your_server_ip`.

### 4. rsync Command Not Found
*   **Cause:** `rsync` is not installed on your client or server.
*   **Fix:** Install it: `sudo apt install rsync` (Ubuntu) or `brew install rsync` (macOS).

---

## 🌟 Key Concepts Learned
- **Static Hosting:** How Nginx serves files directly from the filesystem.
- **Delta Transfer:** How `rsync` only sends modified bits, making it faster than SCP or FTP.
- **Server Blocks:** Managing specific site configurations in Nginx.
- **Permission Management:** Balancing security and accessibility in web directories.
