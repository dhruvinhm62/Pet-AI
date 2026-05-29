# Keystore Setup for AAB Release Build

## Yes, you need a keystore file to create a release AAB file!

A keystore file is required to sign your Android app bundle (AAB) for Google Play Store. This ensures the app's authenticity and security.

## Steps to Create Keystore

### Option 1: Using Android Studio (Easiest)

1. Open your project in Android Studio
2. Go to **Build** → **Generate Signed Bundle / APK**
3. Select **Android App Bundle**
4. Click **Create new...** to create a new keystore
5. Fill in the required information:
   - **Key store path**: Choose location (save it in `android/upload-keystore.jks`)
   - **Password**: Enter a strong password (remember this!)
   - **Key alias**: Enter `upload`
   - **Key password**: Enter the same password (or different)
   - Fill in your personal/certificate information
6. Click **OK** and complete the process
7. The keystore will be created and you can use it for future builds

### Option 2: Using Command Line (Requires Java/JDK)

If you have Java installed, run this command in the `android/` directory:

```bash
cd android
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

You'll be prompted to enter:
- Keystore password (remember this!)
- Key password (can be same as keystore password)
- Your name, organization, city, state, country

**Note**: If you get "Unable to locate a Java Runtime", you need to install Java JDK first.

### After Creating the Keystore

1. **Update `key.properties`** with your actual passwords:
   ```
   storePassword=YOUR_KEYSTORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```

2. **IMPORTANT**: Keep your keystore file (`upload-keystore.jks`) and `key.properties` secure! 
   - Never commit them to Git (already in .gitignore)
   - Back them up safely
   - If you lose them, you won't be able to update your app on Play Store!

## Building the AAB File

Once the keystore is set up, you can build the AAB file using:

```bash
flutter build appbundle --release
```

The AAB file will be generated at:
`build/app/outputs/bundle/release/app-release.aab`

## Security Notes

⚠️ **CRITICAL**: 
- Never share your keystore file or passwords
- Keep backups in a secure location
- If you lose the keystore, Google Play won't allow you to update the app
- Use a password manager to store the passwords

