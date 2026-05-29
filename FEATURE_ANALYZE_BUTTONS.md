# Feature: Foto analysieren & Bellen analysieren

Hinzugefügt in Commit `Milestone-2 Set three completed` (Branch: main).

## Was wurde gebaut

Zwei neue Quick-Action-Buttons unterhalb der Hunde-Illustration in der `AiChatScreen`. Beide senden einen KI-Prompt und zeigen die Antwort als **Speech Bubble über dem Hund** — nicht als Chat-Nachricht. Die Bubble streamt live und schließt sich per Tap.

---

## Neue Dateien (vollständig kopierbar)

### `lib/widgets/speech_bubble_widget.dart`
Comic-Sprechblase mit CustomPaint (Bubble + Schwanz nach unten-rechts).

- **Params:** `isLoading: bool`, `text: String`
- **Loading-State:** zeigt `AiChatThinkingWidget` ("Nachdenken…")
- **Content-State:** streamt Text via `AnimatedSize`
- **Keine externen Dependencies** außer `google_fonts` und dem bereits vorhandenen `AiChatThinkingWidget`

### `lib/widgets/analyze_action_buttons.dart`
Die zwei Pill-Buttons in einer Zeile.

- **"Foto analysieren":** `onTap` → `ImagePicker` → `controller.analyzePhotoForSpeechBubble(File)`
- **"Bellen analysieren":** `onLongPressStart` → `controller.startBarkRecording()`, `onLongPressEnd` → `controller.stopBarkRecordingAndAnalyze()`; Button wird schwarz während Aufnahme (via `Obx + AnimatedContainer`)
- Setzt `Get.find<AiChatController>()` voraus

---

## Geänderte Dateien

### `lib/modules/chat/controller/ai_chat_controller.dart`

**Neue Imports (oben):**
```dart
import 'package:dartz/dartz.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
```

**Neue Felder (in der Klasse):**
```dart
final RxBool isSpeechBubbleVisible = false.obs;
final RxBool isSpeechBubbleLoading = false.obs;
final RxString speechBubbleText = ''.obs;
final RxBool isRecording = false.obs;

StreamSubscription? _speechBubbleSubscription;
AudioRecorder? _audioRecorder;
```

**`onClose()` erweitert:**
```dart
_speechBubbleSubscription?.cancel();
_audioRecorder?.dispose();
```

**Neue Methoden (vollständig, im Abschnitt "Speech Bubble Methods"):**
- `hideSpeechBubble()` — setzt alle Bubble-State zurück
- `_startSpeechBubbleStream(Stream<Either<Failure, String>>)` — interne Stream-Logik für Bubble
- `analyzePhotoForSpeechBubble(File)` — sendet Foto + Prompt an AI, Antwort in Bubble
- `startBarkRecording()` — fragt Mikrofon-Permission, startet AudioRecorder
- `stopBarkRecordingAndAnalyze()` — stoppt Recorder, sendet Bark-Prompt an AI, Antwort in Bubble

### `lib/modules/chat/views/ai_chat_screen.dart`

**Neue Imports:**
```dart
import 'package:dog_ai_app/widgets/analyze_action_buttons.dart';
import 'package:dog_ai_app/widgets/speech_bubble_widget.dart';
```

**In `build()`, nach `SizedBox(height: 25)` und vor `PetSelectorCard`:**
```dart
Obx(() {
  if (!controller.isSpeechBubbleVisible.value) return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: GestureDetector(
      onTap: controller.hideSpeechBubble,
      child: SpeechBubbleWidget(
        isLoading: controller.isSpeechBubbleLoading.value,
        text: controller.speechBubbleText.value,
      ),
    ),
  );
}),
```

**Nach `PetSelectorCard` (ersetzt das alte `SizedBox(height: 18)`):**
```dart
const SizedBox(height: 14),
const AnalyzeActionButtons(),
const SizedBox(height: 4),
```

---

## Platform-Permissions

### iOS — `ios/Runner/Info.plist`
```xml
<key>NSMicrophoneUsageDescription</key>
<string>Pet AI needs access to your microphone to record and analyze your pet's sounds.</string>
```

### Android — `android/app/src/main/AndroidManifest.xml`
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

---

## Neue Dependency

### `pubspec.yaml`
```yaml
record: ^5.1.2
```
Danach: `flutter pub get`

---

## Funktions-Flow

```
Foto analysieren:
  User tippt Button
  → ImagePicker (gallery, max 1024px, q85)
  → analyzePhotoForSpeechBubble(File)
  → _startSpeechBubbleStream(sendMessageWithImageStream(prompt, petId, file))
  → Bubble erscheint mit "Nachdenken…"
  → Chunks streamen in speechBubbleText
  → Tap auf Bubble → hideSpeechBubble()

Bellen analysieren:
  User hält Button gedrückt (≥1s)
  → startBarkRecording() → Mikrofon-Permission → AudioRecorder.start()
  → Button wird schwarz (isRecording = true)
  User lässt los
  → stopBarkRecordingAndAnalyze() → AudioRecorder.stop()
  → _startSpeechBubbleStream(sendMessageStream(barkPrompt, petId))
  → Bubble erscheint mit "Nachdenken…"
  → Antwort aus Hund-Perspektive erscheint
```

---

## Bekannte Einschränkungen / spätere Erweiterungen

- **Audio wird nicht an das Backend gesendet.** Der Bark-Button nimmt Audio auf (für UX-Immersion), sendet aber nur einen Text-Prompt. Sobald das Backend einen Audio-Endpoint unterstützt, kann `_chatRepository.sendMessageWithAudioStream(audioPath, petId)` ergänzt werden.
- **Nur Galerie für Fotos.** Kamera-Direktzugriff kann über `ImageSource.camera` hinzugefügt werden.
- **Bubble schließt nicht automatisch.** Nach Bedarf kann ein Auto-Dismiss-Timer (z.B. 15s) in `_startSpeechBubbleStream` ergänzt werden.
