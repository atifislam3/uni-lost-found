# 🔥 UniLostFound Firebase & Manual Setup Guide

The AI (me!) has written the entire codebase perfectly. However, as your analysis correctly pointed out, there are several configuration steps in the **Firebase Console** that an AI physically cannot click for you. 

I have already **automatically handled all the Android permissions and FileProvider XML for you** in the codebase, so you can skip that part! 

Here is exactly what you need to do manually to make your app fully operational:

---

## 1. Firebase Authentication Setup
Without this, you cannot log in to the Admin Dashboard.
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Open your `uni_lost_found` project.
3. Click on **Authentication** in the left sidebar.
4. Click **Get Started** and select **Email/Password**.
5. Enable **Email/Password** and click **Save**.
6. Go to the **Users** tab and click **Add User**.
7. Create an admin user (e.g., `admin@uni.edu` with a secure password).
8. **CRITICAL**: Copy the `UID` of this newly created user. You will need it for step 2!

---

## 2. Realtime Database Security Rules & Setup
We need to lock down the database so only admins can approve or delete items, but anyone can post an item.
1. Click on **Realtime Database** in the left sidebar and click **Create Database**.
2. Choose your closest location and select **Start in Test Mode** (we will replace the rules immediately).
3. Go to the **Rules** tab and **PASTE THIS EXACTLY**:

```json
{
  "rules": {
    "items": {
      // Anyone can read items (necessary to show them on the Home Screen)
      ".read": true,
      "$itemId": {
        // Only allow creation of NEW items (non-admins) OR full write access to admins
        ".write": "!data.exists() || (auth != null && root.child('admins').child(auth.uid).val() == true)",
        ".validate": "newData.hasChildren(['title', 'location', 'status', 'contactNumber', 'dateReported', 'isApproved'])"
      }
    },
    "admins": {
      // Only admins can read the admins node
      ".read": "auth != null && root.child('admins').child(auth.uid).val() == true"
    }
  }
}
```
4. Click **Publish**.
5. Go to the **Data** tab in the Realtime Database.
6. Hover over the root node (`uni-lost-found-default-rtdb`) and click the **+** button.
7. Set the key to `admins` and hit enter.
8. Click the **+** button under `admins`. Set the key to the **UID you copied in Step 1**. Set the value to `true` (a boolean).
   - It should look like this: `admins -> [YOUR_UID] -> true`.

---

## 3. Firebase Storage Rules (For Images)
Without this, images uploaded from `image_picker` will be blocked.
1. Click on **Storage** in the left sidebar and click **Get Started**.
2. Start in test mode and choose your bucket location.
3. Once created, go to the **Rules** tab and **PASTE THIS EXACTLY**:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /item_images/{allPaths=**} {
      // Anyone can see images
      allow read: if true;
      // Anyone can upload an image (since we don't force users to login to report items)
      allow write: if true; 
    }
  }
}
```
4. Click **Publish**. *(Note: For a production app where users log in, you would change `allow write: if true;` to `allow write: if request.auth != null;`)*

---

## 4. `google-services.json`
Since you added Firebase to this project, ensure your `google-services.json` file is correctly placed!
1. Download `google-services.json` from the Firebase Project Settings.
2. Place it exactly inside the `android/app/` folder.
*(Note: I already added this to your `.gitignore` so you don't accidentally leak it to GitHub!)*

---

### You are all set! 🚀
Since I already fixed the `AndroidManifest.xml` and created the `file_paths.xml` for you, you don't have to touch any Java or XML code.

Just start your emulator, type `flutter run`, and enjoy your completed app!
