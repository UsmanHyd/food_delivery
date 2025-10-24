# Firebase Setup for Food Delivery App

This document outlines the steps to set up Firebase authentication for the food delivery app.

## Prerequisites

1. A Firebase project created at [Firebase Console](https://console.firebase.google.com/)
2. Flutter project with Firebase dependencies installed

## Firebase Configuration

### 1. Enable Authentication Methods

In your Firebase Console:

1. Go to **Authentication** > **Sign-in method**
2. Enable the following sign-in methods:
   - **Email/Password**: Enable this for email and password authentication
   - **Google**: Enable this for Google sign-in

### 2. Configure Google Sign-In

For Google sign-in to work:

1. In Firebase Console, go to **Authentication** > **Sign-in method** > **Google**
2. Enable Google sign-in
3. Add your app's SHA-1 fingerprint:
   - For debug builds: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
   - For release builds: Use your release keystore

### 3. Download Configuration Files

1. Download `google-services.json` for Android:
   - Go to **Project Settings** > **General** > **Your apps**
   - Select your Android app
   - Download `google-services.json`
   - Place it in `android/app/` directory

2. Download `GoogleService-Info.plist` for iOS:
   - Go to **Project Settings** > **General** > **Your apps**
   - Select your iOS app
   - Download `GoogleService-Info.plist`
   - Place it in `ios/Runner/` directory

## Dependencies

The following dependencies are already added to `pubspec.yaml`:

```yaml
dependencies:
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  google_sign_in: ^6.2.1
```

## Features Implemented

### Authentication Methods

1. **Email/Password Sign Up**: Users can create accounts with email and password
2. **Email/Password Sign In**: Users can sign in with existing credentials
3. **Google Sign-In**: Users can sign in with their Google accounts
4. **Sign Out**: Users can sign out from their accounts

### Error Handling

- Comprehensive error handling for all authentication methods
- User-friendly error messages
- Loading states during authentication operations

### State Management

- Integrated with the existing `AppState` class
- Automatic user state updates
- Persistent authentication state

## Usage

The authentication is automatically initialized when the app starts. Users will be redirected to the appropriate screen based on their authentication state:

- **Authenticated users**: Redirected to home screen
- **Unauthenticated users**: Redirected to authentication screen

## Security Notes

- All authentication is handled securely through Firebase
- User credentials are never stored locally
- Authentication state is managed by Firebase Auth
- Google sign-in uses OAuth 2.0 for secure authentication

## Troubleshooting

### Common Issues

1. **Google Sign-In not working**: Ensure SHA-1 fingerprint is correctly configured
2. **Email authentication failing**: Check if email/password authentication is enabled in Firebase Console
3. **Configuration errors**: Verify that `google-services.json` and `GoogleService-Info.plist` are in the correct locations

### Debug Steps

1. Check Firebase Console for authentication logs
2. Verify configuration files are properly placed
3. Ensure all required permissions are granted
4. Check that the app is properly registered in Firebase Console
