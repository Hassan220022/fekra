# Fekra - Voice-Powered Idea Capture App

Transform your spoken ideas into structured Product Requirements Documents (PRDs) and implementation guides using AI.

## Features

- 🎤 Voice recording with high-quality audio capture
- 🔤 OpenAI Whisper-powered transcription
- 🤖 AI-generated PRDs and implementation guides
- 📱 Modern, clean UI inspired by expense tracking apps
- 🔐 Secure authentication with Apple and Google OAuth
- ☁️ Cloud sync with Supabase backend
- 📂 Idea organization with categories and search

## Setup

1. **Environment Configuration**
   
   Create a `.env` file in the root directory with the following variables:
   ```
   SUPABASE_URL=your_supabase_url_here
   SUPABASE_ANON_KEY=your_supabase_anon_key_here
   OPENAI_API_KEY=your_openai_api_key_here
   APP_NAME=Fekra
   APP_VERSION=1.0.0
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the App**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── constants/          # App constants, colors, and theme
├── models/            # Data models
├── services/          # Business logic and API services
├── repositories/      # Data access layer
├── providers/         # State management
├── screens/           # UI screens
├── widgets/           # Reusable UI components
├── utils/             # Utility functions and helpers
└── main.dart          # App entry point
```

## Dependencies

- **supabase_flutter**: Backend and authentication
- **provider**: State management
- **record**: Audio recording
- **http/dio**: API communication
- **permission_handler**: Device permissions
- **flutter_dotenv**: Environment configuration

## Development Status

✅ Project structure and dependencies setup
⏳ Authentication implementation
⏳ Voice recording functionality
⏳ OpenAI integration
⏳ UI implementation

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
