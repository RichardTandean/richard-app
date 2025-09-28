#!/bin/bash

# Set Android SDK paths
export ANDROID_SDK_ROOT=~/Library/Android/sdk
export ANDROID_HOME=~/Library/Android/sdk
export PATH=$PATH:$ANDROID_SDK_ROOT/emulator:$ANDROID_SDK_ROOT/platform-tools

echo "�� Starting Android Emulator..."
flutter emulators --launch Medium_Phone_API_36.1

echo "✅ Emulator started! You can now run: flutter run"
