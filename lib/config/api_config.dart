class ApiConfig {
  // Default localhost for emulator testing
  static const String defaultBaseUrl = 'http://192.168.0.108:5000';

  // For physical device testing, update this with your PC's IP
  // You can find this IP when you run the Python backend
  static const String deviceBaseUrl =
      'http://192.168.0.108:5000'; // Use localhost for now

  // Automatically choose the right URL based on platform
  static String get baseUrl {
    // For now, return deviceBaseUrl - update this IP when you run the backend
    return deviceBaseUrl;
  }

  // Helper method to easily update the IP
  static void updateDeviceIp(String newIp) {
    // This is just for reference - you'll need to manually update the deviceBaseUrl above
    print('Update deviceBaseUrl to: http://$newIp:5000');
  }
}
