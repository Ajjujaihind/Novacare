# NovaCare

NovaCare is a Flutter-based **AI healthcare assistant for India**. It provides educational health information through a conversational chat interface powered by the **Google Gemini 2.5 Flash API**. It is **not** a replacement for professional medical advice.

<picture>
  <img src="assets/images/novacarelightlogo.png" alt="NovaCare Logo" width="200">
</picture>

## Features

- 💬 Chat with a health-focused AI assistant (Gemini 2.5 Flash)
- 🧠 Understands symptoms, medications, and general wellness questions
- 📋 Builds a user medical context (age, gender, height, weight, conditions) from the conversation
- 🩺 **India-specific** emergency guidance with national helpline numbers (108, 112, 102, 100, 101)
- 💾 Local chat history & conversations stored on-device with `shared_preferences`
- 📚 Conversation list to browse and resume past chats
- 📱 Clean Material UI with dedicated splash, chat, and conversations screens

## Tech Stack

- **Flutter / Dart** (SDK `^3.10.1`)
- **Riverpod** (`flutter_riverpod`) + code generation (`riverpod_generator`)
- **go_router** — navigation
- **Dio** + `talker_dio_logger` — networking & logging
- **freezed** / **json_serializable** — models & code generation
- **shared_preferences** — local persistence
- **flutter_dotenv** — environment configuration

## Requirements

- Flutter SDK `^3.10.1` (Dart `^3.10.1`)
- Android Studio / Xcode (for running on emulators or devices)
- A **Google Gemini API key** ([get one here](https://aistudio.google.com/apikey))

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/Ajjujaihind/Novacare.git
cd Novacare
```

### 2. Get a Gemini API key

Go to <https://aistudio.google.com/apikey> and create a key for the **Gemini 2.5 Flash** model.

### 3. Set the environment variable

The app reads its configuration from a `.env` file (which is git-ignored and must never be committed).

```bash
cp .env.example .env
```

Then open `.env` and paste your key:

```dotenv
GEMINI_API_KEY=your_gemini_api_key_here
```

> ⚠️ **Security:** `.env` is in `.gitignore`. Never commit it or your API key. If you ever accidentally push a key, revoke/regenerate it on the Google AI Studio dashboard.

### 4. Install dependencies

```bash
flutter pub get
```

### 5. Run code generation

This project uses `freezed` and `riverpod_generator`. Run code generation once (or after pulling the latest code):

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 6. Run the app

```bash
flutter run
```

To build for a specific platform:

```bash
flutter build apk        # Android
flutter build ios        # iOS
flutter build web        # Web
```

## Project Structure

```
lib/
├── core/
│   ├── logger/          # Talker logger setup
│   ├── network/         # Dio client & interceptors
│   ├── router/          # go_router configuration
│   └── theme/           # Colors & theming
├── models/              # Freezed models (Conversation, Message)
├── repositories/        # Data access layer (chat repository)
├── screens/             # UI screens (splash, chat, conversations)
├── services/            # AI (Gemini), storage, context extraction
├── viewmodels/          # Riverpod notifiers
└── main.dart            # App entry point
```

## Architecture

The app follows a layered architecture:

- **Screens** (UI) → **ViewModels** (Riverpod notifiers) → **Services/Repositories** (AI + local storage) → **Models**
- State management is handled entirely through **Riverpod** providers generated with `riverpod_generator`.
- All networking goes through a single **Dio** client with `talker_dio_logger` logging.

## Disclaimer

This project and its AI assistant are provided for **educational and informational purposes only**. They do **not** provide medical diagnosis, treatment, or prescriptions, and do **not** replace professional medical advice. Always consult a qualified healthcare provider for personalized medical care. In an emergency in India, call **108** (ambulance) or **112**.
