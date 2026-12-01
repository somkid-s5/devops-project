# 01 - SSH Remote Server Setup 🛡️
> **เป้าหมาย:** ตั้งค่า Linux Server ให้รองรับการเข้าถึงผ่าน SSH อย่างปลอดภัยตามมาตรฐาน Production ครอบคลุมการจัดการ User, การใช้ SSH Key, การทำ Hardening, และการติดตั้ง Fail2Ban
>
> **Project URL:** [https://roadmap.sh/projects/ssh-remote-server-setup](https://roadmap.sh/projects/ssh-remote-server-setup)

---

## 🎯 Problem Statement
ในการดูแลรักษา Server ระยะไกล ช่องทางหลักที่ใช้คือ SSH (Secure Shell) อย่างไรก็ตาม การใช้ค่าเริ่มต้น (Default Configuration) เช่น การอนุญาตให้ Login ด้วย `root` หรือใช้รหัสผ่านเพียงอย่างเดียว มีความเสี่ยงสูงต่อการถูกโจมตีแบบ **Brute-force** โปรเจกต์นี้จึงมุ่งเน้นการทำ **Hardening** เพื่อเพิ่มความปลอดภัยสูงสุด

## ✅ Success Criteria
- [x] สร้าง User ใหม่และมอบสิทธิ์ Sudo (ไม่ใช้ root โดยตรง)
- [x] ตั้งค่าการยืนยันตัวตนด้วย SSH Key (ปิดการใช้รหัสผ่าน)
- [x] ปิดการ Login ในฐานะ Root
- [x] ติดตั้งและตั้งค่า **Fail2Ban** เพื่อป้องกันการบุกรุก

## 📖 Theory & Concepts
- **Principle of Least Privilege:** การจำกัดสิทธิ์ให้ User เท่าที่จำเป็น (ใช้ `sudo` แทน `root`)
- **Public Key Authentication:** การใช้คู่กุญแจ (Public/Private Key) ซึ่งปลอดภัยกว่าการใช้รหัสผ่านหลายเท่า
- **SSH Hardening:** กระบวนการปิดช่องโหว่ของ SSH Service เพื่อลดพื้นที่การโจมตี (Attack Surface)
- **Fail2Ban:** ระบบตรวจสอบ Log และสั่ง Ban IP ที่พยายามเดารหัสผ่านโดยอัตโนมัติ

## 🏗️ Architecture
```text
[ Local Client ] <--- SSH (Port 22) ---> [ Fail2Ban ] ---> [ SSH Service ]
  (Private Key)                           (Log Filter)      (Hardened Config)
```

---

## 🚀 Step-by-Step Guide

### Step 0: AWS EC2 Provisioning
1.  **Launch Instance:** เลือก Ubuntu 22.04 LTS (Free Tier).
2.  **Security Group:** เปิด Port 22 (SSH) โดยระบุ Source เป็น **My IP** เท่านั้น.
3.  **Connect:** เข้าใช้งานครั้งแรกด้วย Default User (`ubuntu` สำหรับ AWS).
    ```bash
    ssh -i lab-key.pem ubuntu@<Public-IP>
    ```

### Step 1: Create a New Dedicated User
หลีกเลี่ยงการใช้ User เริ่มต้นเพื่อความปลอดภัย
```bash
# 1. สร้าง User ใหม่ (ในที่นี้ใช้ชื่อ deploy)
sudo adduser deploy

# 2. มอบสิทธิ์ Sudo
sudo usermod -aG sudo deploy
```
![Create User](screenshots/Pasted%20image%2020260418211237.png)

### Step 2: SSH Key Setup (Manual Method)
ทำการสร้างกุญแจที่เครื่องคอมพิวเตอร์ของคุณ (Local) และส่งไปยัง Server

**ที่เครื่อง Local:**
```bash
# 1. สร้างคู่กุญแจใหม่ (แนะนำ Ed25519 เพราะเร็วและปลอดภัยกว่า)
ssh-keygen -t ed25519 -f ~/.ssh/id_deploy

# 2. คัดลอกเนื้อหาใน Public Key
cat ~/.ssh/id_deploy.pub
```
![SSH Keygen](screenshots/Pasted%20image%2020260418211128.png)

**ที่เครื่อง Server (สลับไปที่ User ใหม่):**
```bash
# 1. สลับ User
sudo su - deploy

# 2. สร้าง Folder และไฟล์เก็บกุญแจ
mkdir -p ~/.ssh && chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys # นำเนื้อหาที่ Copy มาแปะลงไปแล้ว Save

# 3. ตั้งค่า Permission ให้ถูกต้อง
chmod 600 ~/.ssh/authorized_keys
exit
```
![Authorized Keys](screenshots/Pasted%20image%2020260418211606.png)

### Step 3: SSH Hardening (Configuration)
แก้ไขไฟล์คอนฟิกหลักเพื่อปิดช่องโหว่

> [!WARNING]
> ก่อนแก้ไขไฟล์คอนฟิก ควร Backup เสมอ: `sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak`

```bash
sudo nano /etc/ssh/sshd_config
```
**ปรับปรุงค่าดังนี้:**
- `PermitRootLogin no` (ไม่อนุญาตให้ root เข้าใช้งานโดยตรง)
- `PasswordAuthentication no` (ปิดการใช้รหัสผ่าน บังคับใช้ Key เท่านั้น)

**Restart Service เพื่อใช้งาน:**
```bash
sudo systemctl restart ssh
```

### Step 4: Install & Configure Fail2Ban
ป้องกันการโดน Brute-force จาก IP อื่นๆ ที่อาจหลุดเข้ามา
```bash
# 1. ติดตั้ง Fail2Ban
sudo apt update && sudo apt install fail2ban -y

# 2. สร้างไฟล์คอนฟิก .local (เพื่อไม่ให้โดนเขียนทับเวลาอัปเดต)
sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local

# 3. ตรวจสอบสถานะการทำงาน
sudo systemctl enable fail2ban
sudo systemctl start fail2ban
sudo fail2ban-client status sshd
```

---

## 🛠️ Productivity Tip: SSH Alias
ช่วยให้คุณเข้า Server ได้ง่ายๆ โดยไม่ต้องจำ IP

1.  **เปิดไฟล์ Config ที่เครื่อง Local:** `nano ~/.ssh/config`
2.  **เพิ่มข้อมูลดังนี้:**
    ```text
    Host lab-01
        HostName <Server-IP>
        User deploy
        IdentityFile ~/.ssh/id_deploy
    ```
3.  **วิธีใช้งาน:** จากนี้คุณเพียงพิมพ์ `ssh lab-01` ก็สามารถเข้าเครื่องได้ทันที

![SSH Alias](screenshots/Pasted%20image%2020260418220527.png)
