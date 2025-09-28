# 🔍 Flutter App Debug Guide

## 🚨 Current Issue: Network Connection Error
**Error:** `Failed host lookup: 'richard-backend.up.railway.app'`

## 🛠️ Debug Tools Added

### 1. Enhanced API Client Logging
- **Enhanced error logging** with detailed connection information
- **Error type detection** (connection, timeout, unknown)
- **URL and timeout details** for connection errors

### 2. Debug Service
- **Network connectivity tests** (Google, Cloudflare DNS)
- **Railway domain resolution** testing
- **Alternative endpoint testing** (HTTP, HTTPS, direct IP)
- **Comprehensive diagnostics** with detailed logging

### 3. Debug UI Buttons
- **"Test Network"** button on login page
- **"Test Endpoints"** button for alternative URLs
- **Real-time diagnostics** with console logging

## 🔧 How to Debug

### Step 1: Install the New APK
```bash
# The new APK is located at:
build/app/outputs/flutter-apk/app-release.apk
```

### Step 2: Run Debug Tests
1. **Open the app** on your phone
2. **Go to Login page**
3. **Scroll down** to see "Debug Tools" section
4. **Tap "Test Network"** - This will test:
   - Internet connectivity
   - DNS resolution
   - Railway endpoint accessibility
5. **Tap "Test Endpoints"** - This will test:
   - HTTPS Railway URL
   - HTTP Railway URL  
   - Direct IP address (66.33.22.63)

### Step 3: Check Console Logs
**On Android:**
```bash
# Connect your phone via USB and run:
adb logcat | grep -E "(🔍|🚀|✅|❌|🌐|🔄)"
```

**Or use Android Studio Logcat:**
- Open Android Studio
- Connect your phone
- Go to View → Tool Windows → Logcat
- Filter by "richard_app" or search for emoji symbols

### Step 4: Analyze Results

#### ✅ **If "Test Network" shows:**
- **Internet connection: OK** → Your phone has internet
- **Railway domain resolved: [IP]** → DNS is working
- **Railway endpoint: OK** → Backend is accessible

#### ❌ **If "Test Network" shows:**
- **Internet connection: FAILED** → Check WiFi/mobile data
- **Railway domain resolution: FAILED** → DNS issue
- **Railway endpoint: FAILED** → Backend or network issue

#### 🔄 **If "Test Endpoints" shows:**
- **HTTPS Railway: OK** → Use HTTPS
- **HTTP Railway: OK** → Use HTTP
- **Direct IP: OK** → Use IP address

## 🎯 Common Solutions

### 1. **DNS Resolution Issue**
**Symptoms:** Domain resolution fails
**Solutions:**
- Switch from WiFi to mobile data
- Try different WiFi network
- Restart your phone
- Change DNS to 8.8.8.8 or 1.1.1.1

### 2. **Network Connectivity Issue**
**Symptoms:** No internet connection
**Solutions:**
- Check WiFi/mobile data is working
- Test with other apps (browser, etc.)
- Restart network connection

### 3. **Railway Backend Issue**
**Symptoms:** Endpoint tests fail
**Solutions:**
- Check Railway dashboard for service status
- Verify Railway URL hasn't changed
- Check Railway logs for errors

### 4. **Firewall/Proxy Issue**
**Symptoms:** Some endpoints work, others don't
**Solutions:**
- Try different network (mobile data vs WiFi)
- Check if your network blocks Railway
- Try from different location

## 📱 Quick Test Commands

### Test from Computer:
```bash
# Test Railway health
curl -I https://richard-backend.up.railway.app/health

# Test with direct IP
curl -I http://66.33.22.63/health

# Test DNS resolution
nslookup richard-backend.up.railway.app
```

### Test from Phone:
1. Open browser on phone
2. Go to: `https://richard-backend.up.railway.app/health`
3. Should show: `{"status":"running","timestamp":"..."}`

## 🚀 Next Steps

1. **Install the new APK** with debug tools
2. **Run the debug tests** on your phone
3. **Check the console logs** for detailed information
4. **Share the results** so we can identify the exact issue
5. **Try the suggested solutions** based on the test results

## 📋 What to Report

When you run the debug tests, please share:
1. **Console log output** (especially lines with 🔍, 🚀, ✅, ❌)
2. **Which tests passed/failed**
3. **Your current network setup** (WiFi/mobile data)
4. **Any error messages** you see

This will help us pinpoint exactly what's causing the connection issue!
