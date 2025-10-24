from flask import Flask, request, jsonify
import pandas as pd
from geopy.distance import geodesic
import socket
import os
import re

app = Flask(__name__)

# Load your dataset (name, lat, lng)
restaurants_df = pd.read_csv('dataset/restaurants.csv')

@app.route('/nearby', methods=['POST'])
def get_nearby():
    data = request.get_json()
    user_lat = data.get('lat')
    user_lng = data.get('lng')

    if user_lat is None or user_lng is None:
        return jsonify({'error': 'Missing coordinates'}), 400

    # Calculate distance to each restaurant
    restaurants_df['distance_km'] = restaurants_df.apply(
        lambda row: geodesic((user_lat, user_lng), (row['lat'], row['lng'])).km,
        axis=1
    )

    # Sort by distance and get top 5 nearby
    nearest = restaurants_df.sort_values(by='distance_km').head(5)
    result = nearest[['name', 'lat', 'lng', 'distance_km']].to_dict(orient='records')

    return jsonify(result)

@app.route('/all', methods=['GET'])
def all_restaurants():
    # Return all restaurants with top 5 first
    top_5 = restaurants_df.head(5)
    all_restaurants_data = restaurants_df[['name', 'lat', 'lng']].to_dict(orient='records')
    
    return jsonify({
        'top_5': top_5[['name', 'lat', 'lng']].to_dict(orient='records'),
        'all': all_restaurants_data
    })

def get_local_ip():
    """Get the local IP address of this machine."""
    try:
        # Connect to a remote server to get the local IP
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.connect(("8.8.8.8", 80))
            local_ip = s.getsockname()[0]
        return local_ip
    except Exception:
        # Fallback method
        hostname = socket.gethostname()
        return socket.gethostbyname(hostname)

def update_flutter_config(ip_address):
    """Update the Flutter API configuration file with the new IP."""
    config_file = "../lib/config/api_config.dart"
    
    try:
        if not os.path.exists(config_file):
            print(f"⚠️  Flutter config file not found at: {config_file}")
            print("📝 Please manually update your Flutter app with IP:", ip_address)
            return False
            
        with open(config_file, 'r') as file:
            content = file.read()
        
        # Replace the IP address in the deviceBaseUrl
        pattern = r"static const String deviceBaseUrl = 'http://[^']+:5000';"
        replacement = f"static const String deviceBaseUrl = 'http://{ip_address}:5000';"
        
        new_content = re.sub(pattern, replacement, content)
        
        with open(config_file, 'w') as file:
            file.write(new_content)
        
        print(f"✅ Successfully updated Flutter config with IP: {ip_address}")
        return True
    except Exception as e:
        print(f"❌ Error updating Flutter config: {e}")
        print(f"📝 Please manually update lib/config/api_config.dart with IP: {ip_address}")
        return False

if __name__ == '__main__':
    print("====================================")
    print("🚀 Starting Restaurant Location API")
    print("====================================")
    
    # Auto-detect your local IP address
    local_ip = get_local_ip()
    
    print(f"📍 Detected IP address: {local_ip}")
    print("📝 Updating Flutter configuration...")
    
    # Try to update Flutter config automatically
    update_flutter_config(local_ip)
    
    print("\n====================================")
    print("🚀 Flask Server is running locally!")
    print(f"🌐 Nearby restaurants: http://{local_ip}:5000/nearby")
    print(f"🌐 All restaurants: http://{local_ip}:5000/all")
    print("====================================")
    print("📱 Your Flutter app is now configured!")
    print("🎉 Just run: flutter run")
    print("====================================")

    # Run the app so it's accessible over local Wi-Fi
    app.run(host='0.0.0.0', port=5000, debug=True)
