# 🌐 Cloudflare DNS Setup for api.diapana.dev

**Quick guide to configure DNS in Cloudflare for your CloudChaser API**

---

## ⚠️ Error You're Seeing

```
DNS problem: NXDOMAIN looking up A for api.diapana.dev
```

**This means:** Cloudflare doesn't have a DNS record pointing `api.diapana.dev` to your VPS.

---

## ✅ Step-by-Step Cloudflare DNS Setup

### Step 1: Login to Cloudflare

1. Go to: https://dash.cloudflare.com/
2. Login with your account
3. Select your domain: **diapana.dev**

### Step 2: Add DNS A Record

1. Click on **DNS** (in the left menu)
2. Click **Add record** button
3. Configure the record:

```
Type:     A
Name:     api
Content:  YOUR_VPS_IP_ADDRESS
Proxy:    🔴 DNS only (gray cloud - IMPORTANT!)
TTL:      Auto
```

**CRITICAL:** Make sure the cloud icon is **GRAY** (DNS only), NOT orange (proxied)!

### Step 3: Why DNS Only (Gray Cloud)?

**For Let's Encrypt SSL to work with CloudPanel, you MUST use "DNS only" mode:**

- ✅ **Gray Cloud (DNS only)** - SSL works with CloudPanel ✓
  - Let's Encrypt can validate your domain
  - CloudPanel manages SSL
  - Direct connection to your VPS

- ❌ **Orange Cloud (Proxied)** - SSL will FAIL ✗
  - Cloudflare intercepts SSL verification
  - Let's Encrypt can't reach your server
  - Certificate validation fails

### Step 4: Example Configuration

**Your Cloudflare DNS should look like this:**

| Type | Name | Content | Proxy Status | TTL |
|------|------|---------|--------------|-----|
| A | api | YOUR_VPS_IP | 🔴 DNS only | Auto |

**Example with real IP:**
```
Type:     A
Name:     api
Content:  123.45.67.89  ← Your actual VPS IP
Proxy:    🔴 DNS only
TTL:      Auto
```

### Step 5: Find Your VPS IP Address

**If you don't know your VPS IP:**

```bash
# SSH into your VPS
ssh root@YOUR_VPS_IP

# Get public IP
curl -4 ifconfig.me

# Or
ip addr show
```

**Or check your VPS provider dashboard** (DigitalOcean, Vultr, Linode, etc.)

---

## 🔍 Verify DNS Propagation

### Option 1: Check Online

Visit: https://dnschecker.org/

- Enter: `api.diapana.dev`
- Should show your VPS IP address
- Check multiple locations

### Option 2: Command Line (Windows PowerShell)

```powershell
# Check DNS resolution
nslookup api.diapana.dev

# Should return your VPS IP
```

### Option 3: Command Line (Linux/Mac or Git Bash)

```bash
# Check DNS resolution
dig api.diapana.dev

# Or
host api.diapana.dev

# Should show your VPS IP
```

---

## ⏱️ DNS Propagation Time

**After adding the DNS record:**
- **Minimum:** 5-10 minutes
- **Average:** 15-30 minutes
- **Maximum:** 24-48 hours (rare)

**Cloudflare is usually fast:** 5-15 minutes

---

## 🔄 After DNS is Set Up

### Step 1: Verify DNS is Working

```bash
# From your local computer
ping api.diapana.dev

# Should respond with your VPS IP
```

### Step 2: Try SSL Certificate Again in CloudPanel

1. Login to CloudPanel: `https://YOUR_VPS_IP:8443`
2. Go to **Sites** → Select `api.diapana.dev`
3. Click **SSL/TLS** tab
4. Click **New Let's Encrypt Certificate**
5. Enter domain: `api.diapana.dev`
6. Click **Create and Install**

**This time it should work!** ✅

### Step 3: Verify SSL is Working

```bash
# Test from command line
curl https://api.diapana.dev/api/test

# Or visit in browser
https://api.diapana.dev
```

---

## 🎯 Complete Cloudflare Configuration Checklist

### Required DNS Records:

- [ ] **A Record** created
  - Name: `api`
  - Points to: VPS IP address
  - Proxy: **🔴 DNS only (gray cloud)**
  
- [ ] **DNS Propagated**
  - Test: `ping api.diapana.dev`
  - Should return VPS IP
  
- [ ] **SSL Certificate Issued**
  - Via CloudPanel
  - Status: Active
  
- [ ] **HTTPS Working**
  - Test: `https://api.diapana.dev/api/test`
  - Returns JSON response

---

## 🔐 Optional: Add More Security with Cloudflare (After SSL Works)

**Once your SSL certificate is working in CloudPanel, you can optionally enable Cloudflare proxy:**

### Method 1: Keep DNS Only (Recommended for API)
- ✅ Simpler setup
- ✅ Direct connection
- ✅ Easier troubleshooting
- ❌ No Cloudflare DDoS protection
- ❌ No Cloudflare caching

### Method 2: Enable Cloudflare Proxy (Advanced)
**Only after CloudPanel SSL is working:**

1. Change Cloudflare DNS to **🟠 Proxied (orange cloud)**
2. In Cloudflare: **SSL/TLS** → **Full (strict)**
3. Your server still uses CloudPanel SSL
4. Cloudflare adds extra layer of protection

**Benefits:**
- ✅ DDoS protection
- ✅ CDN caching
- ✅ Additional firewall
- ✅ Analytics

**Note:** For APIs, DNS only is usually sufficient.

---

## 🚨 Troubleshooting

### Issue 1: DNS Not Resolving After 30 Minutes

**Check:**
1. Cloudflare DNS record is saved
2. Domain is using Cloudflare nameservers
3. No typos in domain name (`api.diapana.dev`)
4. VPS IP address is correct

**Fix:**
```bash
# Flush DNS cache (Windows)
ipconfig /flushdns

# Flush DNS cache (Mac/Linux)
sudo dnsmasq -k
```

### Issue 2: SSL Still Failing After DNS Works

**Common causes:**
1. Proxy mode is enabled (orange cloud) - **Change to gray cloud**
2. Firewall blocking port 80 - **Open port 80 in VPS**
3. Nginx not configured correctly - **Check CloudPanel site settings**

**Fix:**
```bash
# On VPS, ensure port 80 is open
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw status

# Restart Nginx
sudo systemctl restart nginx
```

### Issue 3: "This site can't be reached"

**Means:** DNS not set up or not propagated yet

**Fix:**
1. Wait 15-30 minutes
2. Clear browser cache
3. Try different DNS checker: https://dnschecker.org/
4. Verify DNS record in Cloudflare dashboard

---

## 📋 Quick Reference

### Your Current Setup:
- **Domain:** diapana.dev
- **Subdomain:** api.diapana.dev
- **VPS IP:** (find with `curl -4 ifconfig.me` on VPS)
- **CloudPanel Port:** 8443
- **Site User:** diapana-api
- **Site Path:** /home/diapana-api/htdocs/api.diapana.dev

### Cloudflare DNS Record:
```
Type:     A
Name:     api
Content:  YOUR_VPS_IP
Proxy:    🔴 DNS only
TTL:      Auto
```

### Test Commands:
```bash
# Check DNS
nslookup api.diapana.dev

# Ping domain
ping api.diapana.dev

# Test HTTP (before SSL)
curl http://api.diapana.dev/api/test

# Test HTTPS (after SSL)
curl https://api.diapana.dev/api/test
```

---

## ✅ Success Criteria

**Your DNS is working when:**
1. ✅ `nslookup api.diapana.dev` returns your VPS IP
2. ✅ `ping api.diapana.dev` responds
3. ✅ dnschecker.org shows your IP globally
4. ✅ CloudPanel SSL certificate installs without errors
5. ✅ `https://api.diapana.dev` shows green lock in browser

---

## 🎯 Next Steps After SSL Works

1. **Update your Flutter app** `.env`:
   ```
   API_BASE_URL=https://api.diapana.dev/api
   GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
   ```

2. **Update Flutter API service**:
   ```dart
   static const String baseUrl = 'https://api.diapana.dev/api';
   ```

3. **Rebuild your Flutter app**:
   ```bash
   cd frontend
   flutter build apk --release
   ```

4. **Test everything**:
   - User registration
   - User login
   - Event creation
   - API responses

---

## 📞 Need Help?

**Cloudflare Support:**
- Docs: https://developers.cloudflare.com/dns/
- Community: https://community.cloudflare.com/

**DNS Checkers:**
- https://dnschecker.org/
- https://www.whatsmydns.net/

---

**🎉 Once DNS is set up and SSL is installed, your API will be live at:**

```
https://api.diapana.dev/api/test
```

Good luck! 🚀
