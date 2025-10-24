# Restaurant Location Setup Guide

This guide will help you set up the restaurant location feature for your Flutter food delivery app.

## 🚀 Super Simple Setup (Everything in One File!)

### Step 1: Start the Python Backend

```bash
cd server
pip install -r requirements.txt
python app.py
```

**The backend will automatically:**
- ✅ Detect your PC's IP address
- ✅ Update your Flutter configuration
- ✅ Start the API server

You'll see something like:
```
====================================
🚀 Starting Restaurant Location API
====================================
📍 Detected IP address: 192.168.1.100
📝 Updating Flutter configuration...
✅ Successfully updated Flutter config with IP: 192.168.1.100

====================================
🚀 Flask Server is running locally!
🌐 Nearby restaurants: http://192.168.1.100:5000/nearby
🌐 All restaurants: http://192.168.1.100:5000/all
====================================
📱 Your Flutter app is now configured!
🎉 Just run: flutter run
====================================
```

### Step 2: Run Flutter App

```bash
flutter pub get
flutter run
```

**That's it! Everything is automatic! 🎉**

## 🚀 Step 3: Test the App

### 1. Start the Python Backend

```bash
cd server
python app.py
```

### 2. Run the Flutter App

```bash
flutter run
```

### 3. Grant Location Permission

When prompted, allow location access for the app.

## 📋 Features

- **Nearby Restaurants**: Shows 5 closest restaurants based on your location
- **All Restaurants**: Shows all restaurants from the dataset
- **View All**: Tap "View All" to see complete lists
- **Distance Display**: Shows distance in kilometers for nearby restaurants
- **Location-based**: Uses GPS to find restaurants near you

## 🔧 Troubleshooting

### Backend Issues
- Make sure Python is installed
- Check if port 5000 is available
- Verify the CSV file is in the correct location

### Flutter Issues
- Run `flutter clean` and `flutter pub get`
- Check if location permissions are granted
- Verify the API URL is correct for your network

### Location Issues
- Ensure location services are enabled
- Check app permissions in device settings
- Try running on a physical device instead of emulator

## 📁 File Structure

```
server/
├── app.py                 # Python Flask backend
├── requirements.txt       # Python dependencies
└── dataset/
    └── restaurants.csv    # Restaurant data

lib/
├── services/
│   └── restaurant_service.dart  # Flutter service for API calls
└── screens/
    └── customer_dashboard_screen.dart  # Updated dashboard
```

## 🎯 API Endpoints

- `POST /nearby` - Get nearby restaurants (requires lat, lng in JSON body)
- `GET /all` - Get all restaurants

## 📊 Data Format

The CSV file should have columns: `name`, `lat`, `lng`

Example:
```csv
name,lat,lng
Pizza Point,23.5849,58.4059
Burger Hub,23.5902,58.3903
```
