# 🌥️ Cloudinary Image Upload Setup Guide

## 📋 Overview
Your Flutter Farmer Market app now integrates with **Cloudinary** for cloud-based image storage. Images are uploaded to Cloudinary during product creation, and only the secure HTTPS URLs are stored in Firestore.

---

## 🚀 Step 1: Install Dependencies

The required packages have already been added to `pubspec.yaml`:
```yaml
cloudinary_flutter: ^1.6.9  # Image upload SDK
http: ^1.1.0                # HTTP requests
```

**Run this command to download packages:**
```bash
flutter pub get
```

---

## 🔐 Step 2: Create Cloudinary Account

1. **Go to**: [https://cloudinary.com](https://cloudinary.com)
2. **Click** "Sign Up for Free"
3. **Complete** the registration
4. **Verify** your email
5. Go to **Dashboard** (after login)

---

## 🔑 Step 3: Get Your Credentials

In the Cloudinary Dashboard:

1. **Find your Cloud Name** (top of dashboard)
   - Looks like: `dxxxxxxxxxx` or `john_store`
   - Copy this value

2. **Create an Upload Preset** (for unsigned uploads):
   - Go to: **Settings** → **Upload**
   - Scroll to **Upload presets**
   - Click **Add upload preset**
   - Name: `farmer_market_preset` (or any name)
   - Unsigned: **Enable** (checkbox)
   - Click **Save**

---

## ⚙️ Step 4: Update Flutter Code

Open **`lib/services/cloudinary_service.dart`** and replace these lines:

```dart
static const String cloudName = 'YOUR_CLOUD_NAME';      // Replace this
static const String uploadPreset = 'YOUR_UPLOAD_PRESET'; // Replace this
```

**With your actual values:**
```dart
static const String cloudName = 'dxxxxxxxxxx';           // Your cloud name
static const String uploadPreset = 'farmer_market_preset'; // Your preset name
```

---

## 🎯 Step 5: Initialize Cloudinary in main.dart

Open **`lib/main.dart`** and add this import at the top:

```dart
import 'package:cloudinary_flutter/cloudinary_context.dart';
import 'services/cloudinary_service.dart';
```

Then in your `main()` function, before `runApp()`:

```dart
void main() {
  // Initialize Cloudinary
  CloudinaryContext.cloudinary = Cloudinary.fromCloudName(
    cloudName: CloudinaryService.cloudName,
  );
  
  runApp(const MyApp());
}
```

---

## 📸 Step 6: How It Works Now

### When a Farmer Creates a Product:

1. **Farmer selects an image** from gallery/camera
2. **Clicks "Create Product"**
3. **Image uploads to Cloudinary** (shown as "⏳ Uploading image to cloud...")
4. **Cloudinary returns a secure HTTPS URL**
5. **URL is stored in Firestore** (not the image file)
6. **Success message** shows "✅ Product created successfully with image uploaded to cloud!"

### Benefits:
- ✅ **No local storage** - Images stored securely on Cloudinary
- ✅ **Fast loading** - CDN-optimized image delivery
- ✅ **Automatic optimization** - Images auto-compressed and formatted
- ✅ **Easy management** - All images in one Cloudinary dashboard
- ✅ **Scalable** - Unlimited image uploads (within plan)

---

## 📁 File Structure

```
lib/
├── services/
│   ├── cloudinary_service.dart    ← NEW: Image upload service
│   ├── firestore_service.dart     ← UPDATED: Now uses Cloudinary
│   ├── auth_service.dart
│   └── firebase_options.dart
├── farmer/
│   └── create_product.dart        ← UPDATED: Shows upload progress
└── main.dart                       ← NEEDS INITIALIZATION
```

---

## 🧪 Test the Setup

1. **Run the app:**
   ```bash
   flutter run
   ```

2. **Go to Farmer Dashboard**

3. **Click "Create Product"**

4. **Fill in the form:**
   - Title: "Fresh Tomatoes"
   - Category: "Vegetables"
   - Price: "5.99"
   - Quantity: "10"
   - Select an image

5. **Click "Create Product"**

6. **You should see:**
   - "⏳ Uploading image to cloud..." (blue status)
   - Then "✅ Product created successfully with image uploaded to cloud!" (green success)

---

## 🔍 Verify in Cloudinary Dashboard

After uploading:

1. Go to **Media Library** in Cloudinary
2. You should see images in `/farmer_market/products/` folder
3. Click an image to see its public URL (stored in Firestore)

---

## 📊 View Stored URLs in Firestore

In **Firebase Console** → **Firestore**:

1. Go to **listings** collection
2. Click on any product
3. Look for **imageUrl** field
4. You'll see the Cloudinary URL: `https://res.cloudinary.com/...`

Click the link to verify the image displays correctly!

---

## ⚠️ Troubleshooting

### Problem: "Upload failed"
- ✓ Check `cloudName` is correct
- ✓ Check `uploadPreset` exists and is enabled
- ✓ Check internet connection

### Problem: Images not appearing
- ✓ Verify URL is stored in Firestore
- ✓ Check image URL in browser (should display)
- ✓ Ensure Cloudinary settings allow public access

### Problem: Upload very slow
- ✓ Check image file size (compress before upload)
- ✓ Check internet speed
- ✓ Images up to 10MB supported

---

## 🎨 Optional: Image Transformations

You can add URL transformations in `cloudinary_service.dart`:

```dart
// Auto-compress and optimize
'quality': 'auto',
'fetch_format': 'auto',

// Or crop/resize
'width': '500',
'crop': 'fill',
```

---

## 🚨 Security Notes

- ✅ **Upload Preset is Unsigned** - Safer for mobile apps
- ✅ **Cloudinary validates** - Can't upload malicious files
- ✅ **Images are public** - URLs are meant to display on site
- ✅ **Firestore stores URLs** - Not raw files
- ⚠️ **Never expose API keys** - Only use Upload Preset

---

## 📱 Next Steps

1. **Verify setup works** with test product
2. **Check images display** in product listings
3. **Monitor Cloudinary quota** (free: 25 GB/month)
4. **Test on real phone** (may differ from emulator)

---

## 💡 More Help

- **Cloudinary Docs**: https://cloudinary.com/documentation/flutter_integration
- **Flutter Plugin**: https://pub.dev/packages/cloudinary_flutter
- **Upload Preset Guide**: https://cloudinary.com/documentation/upload_presets

---

**✅ Your image upload system is now cloud-based! 🎉**
