# Prompt Generator (Flutter) — Test Task

Features
- Prompt screen with input and disabled Generate button when empty
- Result screen that simulates generation (2–3s), ~50% failure rate
- "Try another" re-generates with the same prompt
- "New prompt" returns to the prompt screen and preserves the text

How to run

1. Ensure you have Flutter 3+ installed.
2. From the project root (`flutter_application_1`) run:

```powershell
flutter pub get
flutter run -d <device_id>
```

What to record (screencast)
1) Enter a prompt and tap "Generate" — show loader then image on success
2) Tap "Try another" — show loader then another image
3) Demonstrate an error (mock API fails ~50%) and tap "Retry"
4) Tap "New prompt" and show the original prompt is still in the input
