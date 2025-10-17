# 🎮 Multi-Game Platform

A **Flutter gaming platform** với 4 games hoàn chỉnh: Sudoku, 2048, Rubik's Cube (3D), và Battleship (Online Multiplayer). 

**🚀 Fully functional with offline-first architecture, real-time multiplayer, and comprehensive backend integration.**

---

## ✨ Features

### 🎯 Complete Games
- **🧩 Sudoku** ✅ - Number puzzle với hint system, error tracking, timer
- **🎲 2048** ✅ - Tile merging game với undo, smooth animations, score tracking  
- **🧊 Rubik's Cube** ✅ - Full 3D rendering với gestures, realistic physics
- **🚢 Battleship** ✅ - Hasbro-style với **online multiplayer** (SignalR), AI opponent

### 🔐 Authentication & User Management
- **User Registration/Login** - JWT token-based authentication
- **Profile Management** - Avatar, stats, achievements
- **Auto-login** - Secure token persistence
- **Settings Sync** - Cloud synchronization

### 🌐 Social Features
- **Friend System** - Add friends, send requests, manage connections
- **Real-time Chat** - One-on-one messaging with friends
- **Global Leaderboards** - Rankings across all games
- **Game Statistics** - Win/loss tracking, best scores, achievements

### 📱 Multi-language Support
- **5 Languages**: English, Vietnamese, Japanese, Korean, Chinese
- **Dynamic Switching** - Change language without restart
- **Complete Translation** - All UI elements translated

### 🎨 Premium UI/UX
- **Glassmorphism Design** - Modern glass-like effects
- **Smooth Animations** - Flutter Animate for delightful interactions
- **Dark Theme** - Eye-friendly gaming experience
- **Responsive Design** - Perfect on all screen sizes
- **Custom Components** - Reusable widgets with consistent styling

### 💾 Offline-First Architecture
- **Play Offline** - All games work without internet
- **Auto-sync** - Results sync when connection restored
- **Data Persistence** - Never lose progress
- **Smart Queue** - Pending results sync automatically

---

## 🛠 Technical Stack

### Frontend (Flutter)
- **Flutter SDK**: ^3.0.0
- **State Management**: Provider
- **Navigation**: go_router
- **Animations**: flutter_animate, confetti
- **UI Components**: google_fonts, shimmer, lottie
- **HTTP Client**: dio
- **Local Storage**: shared_preferences, flutter_secure_storage
- **Real-time**: signalr_netcore
- **Localization**: easy_localization

### Backend Integration
- **RESTful APIs** - Complete CRUD operations
- **Real-time SignalR** - Live multiplayer battleship
- **JWT Authentication** - Secure user sessions
- **Game State Sync** - Offline-first with cloud backup

---

## 🚀 Getting Started

### Prerequisites
- **Flutter SDK**: >=3.0.0
- **Dart SDK**: Included with Flutter
- **IDE**: Android Studio / VS Code
- **Backend API**: Required for full functionality

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/multi-game-platform.git
cd multi-game-platform
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Backend**
   - Update `lib/core/config/environment.dart` with your API URL
   - Ensure backend server is running on the specified port

4. **Run the app**
```bash
flutter run
```

### Backend Setup
The app requires a .NET backend with the following features:
- User authentication (JWT)
- Game result tracking
- Real-time SignalR hub for multiplayer
- Chat system APIs
- Leaderboard system

See `BACKEND_OFFLINE_FIRST_GAME_SYNC_API.md` for complete backend requirements.

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── config/              # Environment configuration
│   ├── constants/           # App constants, API endpoints
│   ├── router/             # Navigation routing
│   └── theme/              # App theme and styling
├── models/                 # Data models
│   ├── battleship_models.dart
│   ├── game2048_models.dart
│   ├── pending_game_result.dart
│   ├── rubik_models.dart
│   ├── sudoku_models.dart
│   ├── user_model.dart
│   └── user_settings.dart
├── providers/              # State management
│   ├── auth_provider.dart
│   └── settings_provider.dart
├── screens/                # UI screens
│   ├── auth/              # Login/Register
│   ├── games/             # Game implementations
│   │   ├── battleship/    # Online multiplayer battleship
│   │   ├── game2048/      # 2048 tile game
│   │   ├── rubik/         # 3D Rubik's cube
│   │   └── sudoku/        # Sudoku puzzle
│   ├── leaderboard/       # Global rankings
│   ├── profile/           # User profile
│   ├── settings/          # App settings
│   └── social/            # Friends & chat
├── services/              # Business logic
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── battleship_realtime_service.dart
│   ├── chat_service.dart
│   ├── game_result_sync_service.dart
│   ├── game_progress_service.dart
│   └── network_service.dart
├── widgets/               # Reusable components
└── main.dart             # App entry point

assets/
├── images/               # Image assets
├── icons/                # Custom icons
├── animations/           # Lottie animations
├── sounds/               # Sound effects & music
│   ├── music/           # Background music
│   └── sfx/             # Sound effects
└── translations/         # Multi-language files
    ├── en.json          # English
    ├── vi.json          # Vietnamese
    ├── ja.json          # Japanese
    ├── ko.json          # Korean
    └── zh.json          # Chinese
```

---

## 🎮 Game Features

### 🧩 Sudoku
- **Multiple Difficulties**: Easy, Medium, Hard, Expert
- **Smart Hints**: AI-powered suggestions with cooldown
- **Error Tracking**: Visual feedback for mistakes
- **Notes System**: Write candidate numbers
- **Timer**: Track solving speed
- **Beautiful Grid**: 3x3 block highlighting with smooth animations
- **Settings Integration**: Audio, haptic feedback, auto-save

### 🎲 2048
- **Smooth Animations**: Tile movements and merging effects
- **Undo Functionality**: Take back your last move
- **Score Tracking**: Real-time score updates with best score
- **Gesture Controls**: Swipe to move tiles
- **Win/Lose Detection**: Automatic game state management
- **Tile Statistics**: Track which tiles you create most
- **Continue After Win**: Keep playing for higher scores

### 🧊 Rubik's Cube
- **3D Rendering**: Full 3D interactive cube with realistic physics
- **Gesture Controls**: Rotate cube, swipe faces to turn
- **Multiple Sizes**: 2x2, 3x3, 4x4 cubes
- **Progress Tracking**: Cross, F2L, OLL, PLL stages
- **Timer**: Track solving speed
- **Move History**: See all your moves
- **Visual Feedback**: Smooth animations for all rotations

### 🚢 Battleship
- **Online Multiplayer**: Real-time battles with friends
- **AI Opponent**: Play against computer
- **Ship Placement**: Drag and drop ships on your grid
- **Smart Targeting**: Visual feedback for hits/misses
- **Turn-based Gameplay**: Classic battleship rules
- **Chat System**: Communicate with opponents
- **Disconnect Handling**: Auto-win if opponent leaves
- **Commander Abilities**: Special skills for advanced gameplay

---

## 🌐 Multi-language Support

The app supports 5 languages with complete translation:

| Language | Code | Status |
|----------|------|--------|
| 🇺🇸 English | `en` | ✅ Complete |
| 🇻🇳 Vietnamese | `vi` | ✅ Complete |
| 🇯🇵 Japanese | `ja` | ✅ Complete |
| 🇰🇷 Korean | `ko` | ✅ Complete |
| 🇨🇳 Chinese | `zh` | ✅ Complete |

**265+ translation keys** covering all UI elements, game instructions, and system messages.

---

## 💾 Offline-First Architecture

### How It Works
1. **Play Offline**: All games work without internet connection
2. **Local Storage**: Results saved immediately to device storage
3. **Auto-sync**: When connection restored, results sync automatically
4. **Smart Queue**: Only keeps latest result per game type
5. **Never Lose Data**: Results persist even if app crashes

### Supported Offline Features
- ✅ All 4 games fully playable
- ✅ Game progress saved locally
- ✅ Settings and preferences
- ✅ User profile data
- ✅ Win/loss tracking
- ✅ Score and statistics

---

## 🎨 Design System

### Color Palette
- **Primary**: Purple gradient (#6C5CE7 → #A29BFE)
- **Accent**: Turquoise (#00CEC9)
- **Background**: Dark gradient (#0F0C29 → #302B63 → #24243E)
- **Success**: Green (#00B894)
- **Warning**: Yellow (#FDCB6E)
- **Error**: Red (#E17055)

### Typography
- **Headers**: Orbitron (Futuristic gaming font)
- **Body**: Poppins (Clean and readable)
- **Game Numbers**: Orbitron (Consistent gaming aesthetic)

### Animations
- **Page Transitions**: Smooth slide and fade effects
- **Game Interactions**: Bounce, scale, and rotation animations
- **Loading States**: Shimmer effects and spinners
- **Success Feedback**: Confetti celebrations
- **Haptic Feedback**: Tactile responses for better UX

---

## 🔧 Configuration

### Environment Setup
Update `lib/core/config/environment.dart`:
```dart
class Environment {
  static const String ngrokUrl = 'https://your-ngrok-url.ngrok.io';
  static const bool isDevelopment = true;
  static const bool usingNgrok = true;
}
```

### API Configuration
Update `lib/core/constants/app_constants.dart`:
```dart
class AppConstants {
  static const String baseUrl = 'https://your-api.com';
  static const String tokenKey = 'auth_token';
}
```

### Backend Requirements
The app requires a .NET backend with these APIs:
- User authentication (JWT)
- Game result tracking (`POST /api/games/submit-result`)
- Real-time SignalR hub (`/hubs/realtime`)
- Chat system (`/api/social/chat/*`)
- Leaderboard (`/api/games/leaderboard`)
- Friend management (`/api/social/friends/*`)

---

## 🧪 Testing

### Manual Testing
1. **Offline Mode**: Turn off WiFi, play games, verify data persistence
2. **Online Sync**: Turn on WiFi, verify results sync to server
3. **Multiplayer**: Test Battleship with two devices
4. **Language Switching**: Test all 5 languages
5. **Settings**: Verify all settings persist and sync

### Test Scenarios
- ✅ Play all games offline → Results saved locally
- ✅ Restore internet → Results sync automatically
- ✅ Disconnect during multiplayer → Opponent wins
- ✅ Switch languages → UI updates immediately
- ✅ Change settings → Persist across app restarts

---

## 📱 Screenshots

*Add screenshots of your beautiful UI here*

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Game design inspirations from classic games
- Community contributors and testers
- Backend developers for API integration

---

## 📞 Support

If you encounter any issues:
1. Check the backend is running and accessible
2. Verify your API configuration in `environment.dart`
3. Check network connectivity for online features
4. Review logs in debug console for error messages

---

**Happy Gaming! 🎮✨**

**Built with ❤️ using Flutter**

*Experience the future of mobile gaming with offline-first architecture!* 🚀