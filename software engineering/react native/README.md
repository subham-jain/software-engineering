# 📱 **React Native Development Guide**

## 🎯 **Overview**
This folder contains React Native projects, components, and resources for cross-platform mobile development.

## 🚀 **Quick Start**
```bash
# Install React Native CLI globally
npm install -g @react-native-community/cli

# Create a new project
npx react-native init MyApp --template react-native-template-typescript

# Run on iOS
cd MyApp && npx react-native run-ios

# Run on Android
cd MyApp && npx react-native run-android
```

## 📁 **Project Structure**
```
react-native/
├── projects/           # Individual React Native projects
├── components/         # Reusable UI components
├── templates/          # Project templates and boilerplates
├── examples/           # Code examples and demos
├── resources/          # Icons, images, and assets
├── docs/              # Documentation and guides
└── tools/             # Development tools and scripts
```

## 🛠 **Prerequisites**
- Node.js (v16 or later)
- Watchman (macOS)
- Xcode (iOS development)
- Android Studio (Android development)
- React Native CLI

## 📱 **Platform Support**
- ✅ iOS
- ✅ Android
- 🔄 Web (with react-native-web)
- 🔄 Windows (with react-native-windows)

## 🎨 **UI Frameworks**
- React Native Elements
- NativeBase
- React Native Paper
- UI Kitten

## 📚 **Learning Resources**
- [React Native Official Docs](https://reactnative.dev/)
- [React Native Community](https://github.com/react-native-community)
- [Expo Documentation](https://docs.expo.dev/)

## 🔧 **Common Commands**
```bash
# Start Metro bundler
npx react-native start

# Clean and rebuild
npx react-native clean
npx react-native run-ios --reset-cache

# Generate new component
npx react-native generate component MyComponent
```

## 📊 **Performance Tips**
- Use FlatList for long lists
- Implement proper memoization
- Optimize bundle size
- Use Hermes engine
- Profile with Flipper

## 🧪 **Testing**
- Jest for unit testing
- Detox for E2E testing
- React Native Testing Library
- Flipper for debugging


