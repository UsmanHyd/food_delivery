@echo off
echo ====================================
echo 🚀 Setting up Restaurant Location Feature
echo ====================================
echo.

echo 📦 Installing Python dependencies...
cd server
pip install -r requirements.txt
echo.

echo 🔍 Detecting your PC's IP address...
python -c "import socket; print('Your IP:', socket.gethostbyname(socket.gethostname()))"
echo.

echo 📝 Updating Flutter configuration...
cd ..
python update_ip.py
echo.

echo ✅ Setup complete!
echo.
echo 🚀 Now you can:
echo    1. Start the backend: cd server && python app.py
echo    2. Run Flutter: flutter run
echo.
pause
