# AR Shop - Cross-Platform AR/VR Shopping Application

A feature-rich Flutter application for immersive AR/VR shopping experiences. Preview products in your real environment using Augmented Reality before purchasing.

## Features

### Core Features
- **Product Catalog**: Browse products with filtering, sorting, and search
- **AR Product Preview**: View products in your space using AR
  - 2D AR: Products displayed on flat planes
  - 3D AR: Full GLB/GLTF model rendering with realistic lighting
- **AR Interactions**: Scale, rotate, and reposition products
- **Plane Detection**: Automatic floor, wall, and table detection
- **AR Snapshots**: Capture and share AR previews
- **Cart & Wishlist**: Full e-commerce functionality from AR mode
- **VR Showroom**: Immersive virtual browsing experience

### Technical Features
- Cross-platform (iOS & Android)
- ARCore (Android) & ARKit (iOS) integration
- Offline-first architecture
- Modular and scalable codebase
- Provider state management

## Technology Stack

| Component | Technology |
|-----------|------------|
| Framework | Flutter 3.x |
| State Management | Provider |
| AR Integration | ar_flutter_plugin |
| 3D Rendering | model_viewer_plus |
| Navigation | Custom routing |
| HTTP Client | Dio |
| Local Storage | SharedPreferences, Hive |
| Icons | Lucide Icons |

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── core/                        # Core utilities
│   ├── constants/               # App constants
│   ├── theme/                   # Theme configuration
│   └── utils/                   # Helper functions
├── data/                        # Data layer
│   ├── models/                  # Data models
│   └── services/                # API & storage services
├── features/                    # Feature modules
│   ├── product/                 # Product catalog
│   ├── ar_viewer/               # AR functionality
│   ├── vr_showroom/             # VR showroom
│   ├── cart/                    # Shopping cart
│   └── wishlist/                # Wishlist
├── shared/                      # Shared components
│   └── widgets/                 # Reusable widgets
└── config/                      # App configuration
    ├── routes.dart              # Route definitions
    └── main_navigation.dart     # Bottom navigation
```

## Getting Started

### Prerequisites
- Flutter SDK 3.9.2+
- Dart SDK 3.0+
- Android Studio / Xcode
- ARCore supported device (Android) or ARKit supported device (iOS)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd ar_vr
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Platform Configuration

#### Android (ARCore)
Add to `android/app/build.gradle`:
```gradle
minSdkVersion 24
```

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-feature android:name="android.hardware.camera.ar" android:required="true"/>
<application>
    <meta-data android:name="com.google.ar.core" android:value="required"/>
</application>
```

#### iOS (ARKit)
Add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required for AR features</string>
<key>UIRequiredDeviceCapabilities</key>
<array>
    <string>arkit</string>
</array>
```

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for detailed system architecture, feature breakdown, and scalability options.

## Screens

| Screen | Description |
|--------|-------------|
| Home | Featured products, categories, AR highlights |
| Catalog | Full product listing with filters |
| Product Detail | Product info, gallery, AR launch |
| AR Viewer | AR product visualization |
| VR Showroom | Immersive product browsing |
| Cart | Shopping cart management |
| Wishlist | Saved products |
| Search | Product search with suggestions |

## Future Enhancements

- [ ] User authentication
- [ ] Order management
- [ ] Payment integration
- [ ] AR try-on for fashion/cosmetics
- [ ] Social sharing features
- [ ] AI-powered recommendations
- [ ] Multi-language support
- [ ] Analytics dashboard

## License

This project is licensed under the MIT License.
