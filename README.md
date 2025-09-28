# Richard Astronacci - Flutter App

A modern, feature-rich Flutter application with authentication, user management, and admin functionality. Built with clean architecture principles and state management using Bloc/Cubit.

## 🚀 Features

### Authentication & Security
- **JWT Authentication** - Secure login with access and refresh tokens
- **Role-Based Access Control** - Admin and User roles with different permissions
- **Password Reset** - Email-based password reset with deep linking
- **Secure Storage** - Encrypted token storage using flutter_secure_storage
- **Auto-Logout** - Automatic logout on token expiration

### User Management
- **Profile Management** - Edit name and profile picture
- **Image Handling** - Camera/gallery image picker with cropping
- **Base64 Storage** - Efficient image storage and display
- **Avatar System** - Fallback to user initials with color coding

### Admin Features
- **User List** - Paginated user management with search and filtering
- **Add Users** - Create new users with role assignment
- **User Details** - View individual user information
- **Role Management** - Admin-only access to user management features

### UI/UX
- **Modern Design** - Clean, intuitive Material Design interface
- **Responsive Layout** - Optimized for mobile devices
- **Loading States** - Smooth loading indicators and transitions
- **Error Handling** - User-friendly error messages and modals
- **Dark/Light Theme** - Consistent theming throughout the app

### Technical Features
- **State Management** - Bloc/Cubit with HydratedBloc for persistence
- **Navigation** - GetX routing with guards and middleware
- **Network Layer** - Dio HTTP client with interceptors
- **Image Processing** - Image cropping and compression
- **Deep Linking** - Password reset deep link support
- **Environment Config** - Configurable API endpoints and settings

## 🛠️ Tech Stack

### Core Framework
- **Flutter** - Cross-platform mobile framework
- **Dart** - Programming language

### State Management
- **flutter_bloc** - State management library
- **hydrated_bloc** - Persistent state storage
- **get** - Navigation and dependency injection

### Networking
- **dio** - HTTP client with interceptors
- **flutter_secure_storage** - Secure token storage
- **flutter_dotenv** - Environment variable management

### UI/UX
- **Material Design** - Google's design system
- **Custom Widgets** - Reusable UI components
- **Image Picker** - Camera and gallery access
- **Image Cropper** - Image editing functionality

### Development Tools
- **flutter_lints** - Code quality and style
- **path_provider** - File system access
- **permission_handler** - Runtime permissions

## 📦 Installation

### Prerequisites
- Flutter SDK (3.0 or higher)
- Android Studio / VS Code
- Android SDK (for Android development)
- Xcode (for iOS development)

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/richard-app.git
   cd richard-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Environment Configuration**
   ```bash
   cp .env.example .env
   ```
   
   Update `.env` with your configuration:
   ```env
   # Backend API Configuration
   API_BASE_URL=https://richard-backend.up.railway.app
   API_TIMEOUT=30000
   
   # App Configuration
   APP_NAME=Richard Astronacci
   APP_VERSION=1.0.0
   
   # Image Configuration
   MAX_IMAGE_SIZE=5MB
   IMAGE_QUALITY=85
   ```

4. **Platform Setup**

   **Android:**
   - Ensure Android SDK is installed
   - Enable developer options on your device
   - Connect device or start emulator

   **iOS:**
   - Install Xcode
   - Open `ios/Runner.xcworkspace` in Xcode
   - Configure signing and capabilities

5. **Run the app**
   ```bash
   # Debug mode
   flutter run
   
   # Release mode
   flutter run --release
   ```

## 🚀 Building for Production

### Android APK
```bash
# Build release APK
flutter build apk --release

# Build app bundle (recommended for Play Store)
flutter build appbundle --release
```

### iOS
```bash
# Build for iOS
flutter build ios --release
```

## 📱 App Architecture

### Project Structure
```
lib/
├── app/
│   ├── routes/          # App routing configuration
│   ├── theme/           # App theming
│   └── env/             # Environment configuration
├── data/
│   ├── models/          # Data models
│   ├── repositories/    # Data repositories
│   ├── providers/       # API client and services
│   └── services/        # Business services
├── presentation/
│   ├── auth/            # Authentication screens
│   ├── home/            # Home screen
│   ├── profile/         # Profile management
│   ├── users/           # User management (admin)
│   ├── common/          # Shared widgets and utilities
│   └── guards/          # Route guards
└── main.dart            # App entry point
```

### State Management
- **AuthCubit** - Authentication state management
- **UsersCubit** - User list state with pagination
- **AddUserCubit** - User creation state
- **EditProfileCubit** - Profile editing state

### Navigation
- **GetX Routing** - Declarative navigation
- **Route Guards** - Authentication and role-based access
- **Deep Linking** - Password reset and app navigation

## 🔧 Configuration

### Environment Variables
```env
# API Configuration
API_BASE_URL=https://your-backend-url.com
API_TIMEOUT=30000

# App Settings
APP_NAME=Richard Astronacci
APP_VERSION=1.0.0

# Image Settings
MAX_IMAGE_SIZE=5MB
IMAGE_QUALITY=85
```

### Android Configuration
- **Permissions**: Camera, Storage, Internet
- **Deep Links**: `richardapp://reset-password`
- **Network Security**: Configured for HTTPS and HTTP
- **File Provider**: Image sharing and cropping

### iOS Configuration
- **Info.plist**: Camera and photo library permissions
- **URL Schemes**: Deep link support
- **App Transport Security**: Network configuration

## 🎨 UI Components

### Custom Widgets
- **SafeAvatar** - Robust avatar display with fallbacks
- **ModalService** - Centralized modal dialogs
- **Form Fields** - Validated input components
- **Loading States** - Consistent loading indicators

### Screens
- **Splash Screen** - App initialization and auth check
- **Login/Register** - Authentication forms
- **Home Screen** - Dashboard with role-based content
- **Profile Management** - Edit profile and avatar
- **User Management** - Admin-only user list and creation
- **User Details** - Individual user information

## 🔒 Security Features

### Authentication
- JWT token management with automatic refresh
- Secure token storage using flutter_secure_storage
- Role-based access control throughout the app
- Automatic logout on token expiration

### Data Protection
- Encrypted local storage
- Secure API communication
- Input validation and sanitization
- Error handling without sensitive data exposure

### Network Security
- HTTPS-only API communication
- Certificate pinning (configurable)
- Request/response logging for debugging
- Timeout handling and retry logic

## 📊 User Roles & Permissions

### Admin Users
- ✅ View and manage all users
- ✅ Create new users (admin or regular)
- ✅ Access user management features
- ✅ Edit own profile
- ✅ All regular user features

### Regular Users
- ✅ View own profile
- ✅ Edit own profile and avatar
- ✅ Change password
- ❌ Cannot access user management
- ❌ Cannot create other users

## 🚀 Performance Optimizations

### Image Handling
- Base64 encoding for efficient storage
- Image compression before upload
- Lazy loading for user avatars
- Fallback to initials for missing images

### State Management
- HydratedBloc for state persistence
- Efficient pagination with caching
- Minimal API calls with smart caching
- Optimized widget rebuilds

### Network Optimization
- Request/response interceptors
- Automatic token refresh
- Connection timeout handling
- Error retry mechanisms

## 🧪 Testing

### Manual Testing
1. **Authentication Flow**
   - Register new account
   - Login with credentials
   - Password reset functionality
   - Auto-logout on token expiry

2. **User Management**
   - Edit profile and avatar
   - Admin user creation
   - User list pagination
   - Search and filtering

3. **Role-Based Access**
   - Admin vs user permissions
   - Route protection
   - UI element visibility

### Debug Features
- Network request logging
- State management debugging
- Error tracking and reporting
- Performance monitoring

## 🔧 Troubleshooting

### Common Issues

1. **Build Errors**
   ```bash
   flutter clean
   flutter pub get
   flutter build apk --release
   ```

2. **Network Issues**
   - Check API_BASE_URL in .env
   - Verify internet connection
   - Check backend server status

3. **Image Issues**
   - Ensure camera permissions
   - Check image file size limits
   - Verify base64 encoding

4. **Authentication Issues**
   - Clear app data and re-login
   - Check token expiration
   - Verify backend authentication

### Debug Commands
```bash
# Check Flutter installation
flutter doctor

# Clean and rebuild
flutter clean && flutter pub get

# Run in debug mode
flutter run --debug

# Check logs
flutter logs
```

## 📱 Platform-Specific Features

### Android
- Material Design components
- Camera and gallery integration
- File provider for image sharing
- Deep link handling
- Network security configuration

### iOS
- Cupertino design elements
- Photo library access
- URL scheme handling
- App Transport Security
- iOS-specific permissions

## 🚀 Deployment

### Android
1. **Generate Keystore**
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. **Configure Signing**
   - Update `android/key.properties`
   - Configure `android/app/build.gradle`

3. **Build Release**
   ```bash
   flutter build appbundle --release
   ```

### iOS
1. **Configure Signing**
   - Open `ios/Runner.xcworkspace`
   - Set team and bundle identifier
   - Configure capabilities

2. **Build for App Store**
   ```bash
   flutter build ios --release
   ```

## 📄 License

This project is licensed under the MIT License.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📞 Support

For support and questions:
- Create an issue on GitHub
- Check the troubleshooting section
- Review the Flutter documentation

## 🎯 Roadmap

### Planned Features
- [ ] Push notifications
- [ ] Offline support
- [ ] Dark theme toggle
- [ ] User settings
- [ ] Advanced search
- [ ] Export functionality
- [ ] Multi-language support

### Performance Improvements
- [ ] Image caching optimization
- [ ] State management refactoring
- [ ] Network layer improvements
- [ ] Memory usage optimization

---

**Built with ❤️ for the Richard Astronacci project**

*Flutter • Bloc • Clean Architecture • Modern UI/UX*