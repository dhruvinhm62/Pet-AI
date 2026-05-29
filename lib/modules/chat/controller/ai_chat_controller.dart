import 'dart:async';
import 'dart:io';

import 'package:dog_ai_app/modules/chat/models/chat_message_model.dart';
import 'package:dog_ai_app/modules/chat/models/general_context_model.dart';
import 'package:dog_ai_app/modules/chat/repository/chat_repository.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/services/subscription_access_service.dart';
import 'package:dog_ai_app/utils/failures.dart';
import 'package:dog_ai_app/widgets/delete_context_confirmation_dialog.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AiChatController extends GetxController {
  final ChatRepository _chatRepository = ChatRepositoryImpl();
  final SubscriptionAccessService _subscriptionAccessService = SubscriptionAccessService();

  String currentPetId = '';
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isStreaming = false.obs;
  final RxString currentStreamingMessage = ''.obs;
  final RxList<GeneralContext> generalContexts = <GeneralContext>[].obs;
  final RxList<GeneralContext> displayedContexts = <GeneralContext>[].obs;
  final RxList<GeneralContext> contextSuggestions = <GeneralContext>[].obs;
  final RxBool isLoadingContext = true.obs;
  final RxBool hasLoadedContextOnce = false.obs;
  final RxBool showAllContexts = false.obs;

  // Speech bubble state — used by SpeechBubbleWidget + AnalyzeActionButtons
  final RxBool isSpeechBubbleVisible = false.obs;
  final RxBool isSpeechBubbleLoading = false.obs;
  final RxString speechBubbleText = ''.obs;
  final RxBool isRecording = false.obs;
  final RxInt recordingSeconds = 0.obs;
  final RxBool showHoldHint = false.obs;
  // 'photo' while photo is uploading / awaiting AI answer,
  // 'bark'  while bark recording is being analyzed, '' otherwise.
  final RxString analyzingSource = ''.obs;

  static const Duration _minRecordingDuration = Duration(seconds: 2);
  static const Duration _holdHintDisplayDuration = Duration(seconds: 3);

  StreamSubscription? _streamSubscription;
  StreamSubscription? _speechBubbleSubscription;
  AudioRecorder? _audioRecorder;
  Timer? _recordingTimer;
  Timer? _holdHintTimer;
  DateTime? _recordingStartTime;

  @override
  void onInit() {
    super.onInit();
    if (Get.find<HomeController>().pets.isNotEmpty) {
      currentPetId = Get.find<HomeController>().pets[0].petId;
    }
  }

  @override
  void onReady() {
    super.onReady();
    loadGeneralContexts();
  }

  @override
  void onClose() {
    _streamSubscription?.cancel();
    _speechBubbleSubscription?.cancel();
    _recordingTimer?.cancel();
    _holdHintTimer?.cancel();
    _audioRecorder?.dispose();
    super.onClose();
  }

  Future<void> loadGeneralContexts({bool forceReload = false}) async {
    if (currentPetId.isEmpty) {
      _resetContextUI();
      return;
    }

    isLoadingContext.value = true;
    update();

    try {
      final result = await _chatRepository.getGeneralContext(currentPetId);
      result.fold((failure) => _resetContextUI(), (contexts) {
        generalContexts.assignAll(contexts);
        _applyDisplayLimit();
        hasLoadedContextOnce.value = true;
      });
    } catch (e) {
      _resetContextUI();
    } finally {
      isLoadingContext.value = false;
      update();
    }
  }

  Future<void> refreshGeneralContexts() async {
    showAllContexts.value = false;
    await loadGeneralContexts(forceReload: true);
  }

  Future<void> deleteGeneralContext(String contextId) async {
    final result = await _chatRepository.deleteGeneralContext(contextId);
    result.fold((failure) {}, (_) {
      generalContexts.removeWhere((c) => c.id == contextId);
      _applyDisplayLimit();
      update();
    });
  }

  Future<void> deleteAllContexts() async {
    if (generalContexts.isEmpty) return;

    // Get pet name for confirmation dialog
    final homeController = Get.find<HomeController>();
    final currentPet = homeController.pets.firstWhere(
      (p) => p.petId == currentPetId,
      orElse: () => homeController.pets.isNotEmpty ? homeController.pets.first : throw Exception('No pet found'),
    );
    final petName = currentPet.name;

    // Show confirmation dialog
    final confirmed = await showDeleteContextConfirmationDialog(petName: petName);
    if (confirmed != true) {
      return; // User cancelled
    }

    final List<String> ids = generalContexts.map((c) => c.id).toList();
    bool hasError = false;

    for (final id in ids) {
      final result = await _chatRepository.deleteGeneralContext(id);
      result.fold(
        (failure) {
          hasError = true;
          debugPrint('[AiChatController] Failed to delete context $id: ${failure.message}');
        },
        (_) {
          generalContexts.removeWhere((c) => c.id == id);
          _applyDisplayLimit();
          update();
        },
      );
    }

    if (!hasError) {
      debugPrint('[AiChatController] All contexts deleted successfully');
    }
  }

  void _applyDisplayLimit() {
    if (showAllContexts.value) {
      displayedContexts.assignAll(generalContexts);
    } else {
      displayedContexts.assignAll(generalContexts.take(3).toList());
    }
  }

  void _resetContextUI() {
    generalContexts.clear();
    displayedContexts.clear();
    hasLoadedContextOnce.value = true;
    update();
  }

  void toggleShowAll() {
    showAllContexts.toggle();
    _applyDisplayLimit();
    update();
  }

  void setCurrentPet(String petId) {
    currentPetId = petId;
    showAllContexts.value = false;
    loadGeneralContexts();
    contextSuggestions.clear();
    update();
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;
    contextSuggestions.clear();

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: message.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    messages.add(userMessage);
    update();

    // Check if AI access is restricted
    final isRestricted = await _subscriptionAccessService.isAiAccessRestricted();
    if (isRestricted) {
      final aiMessageId = '${DateTime.now().millisecondsSinceEpoch}_ai';
      final aiMessage = ChatMessage(
        id: aiMessageId,
        message: 'Deine gesamten kostenlosen AI-Token wurden aufgebraucht. Leider können wir diese App nicht ohne finanzielle Unterstützung für die KI-Funktionen betreiben. Bitte Premium abonnieren, um das Feature weiterhin verwenden zu können.',
        isUser: false,
        timestamp: DateTime.now(),
        isStreaming: false,
      );
      messages.add(aiMessage);
      update();
      return;
    }

    final aiMessageId = '${DateTime.now().millisecondsSinceEpoch}_ai';
    final aiMessage = ChatMessage(
      id: aiMessageId,
      message: '',
      isUser: false,
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    messages.add(aiMessage);
    update();
    await Future.delayed(Duration(seconds: 3));

    isLoading.value = true;
    isStreaming.value = true;
    currentStreamingMessage.value = '';

    try {
      _streamSubscription = _chatRepository
          .sendMessageStream(message, currentPetId)
          .listen(
            (result) {
              result.fold((failure) => _handleError(failure), (chunk) => _handleStreamChunk(aiMessageId, chunk));
            },
            onError: (error) => _handleStreamError(aiMessageId, error.toString()),
            onDone: () {
              _handleStreamComplete(aiMessageId);
              refreshGeneralContexts();
            },
          );
    } catch (e) {
      _handleStreamError(aiMessageId, e.toString());
    }
  }

  void _handleStreamChunk(String messageId, String chunk) {
    currentStreamingMessage.value += chunk;
    final idx = messages.indexWhere((msg) => msg.id == messageId);
    if (idx != -1) {
      messages[idx] = messages[idx].copyWith(message: currentStreamingMessage.value);
      update();
    }
  }

  void _handleStreamComplete(String messageId) {
    isLoading.value = false;
    isStreaming.value = false;
    final idx = messages.indexWhere((msg) => msg.id == messageId);
    if (idx != -1) {
      messages[idx] = messages[idx].copyWith(message: currentStreamingMessage.value, isStreaming: false);
      update();
    }
    currentStreamingMessage.value = '';
  }

  void _handleStreamError(String messageId, String error) {
    isLoading.value = false;
    isStreaming.value = false;
    final idx = messages.indexWhere((msg) => msg.id == messageId);
    if (idx != -1) {
      messages[idx] = messages[idx].copyWith(
        message: 'Entschuldigung, es ist ein Fehler aufgetreten: $error',
        isStreaming: false,
      );
      update();
    }
    currentStreamingMessage.value = '';
  }

  void _handleError(Failure failure) {
    isLoading.value = false;
    isStreaming.value = false;
    ErrorBanner.show(
      message: failure.message,
      showRetry: true,
      onRetry: () => sendMessage(messages.lastWhere((m) => m.isUser).message),
    );
    update();
  }

  void clearMessages() {
    messages.clear();
    currentStreamingMessage.value = '';
  }

  void stopStreaming() {
    _streamSubscription?.cancel();
    isStreaming.value = false;
    isLoading.value = false;
  }

  // ── Speech Bubble Methods ─────────────────────────────────────────────────

  void hideSpeechBubble() {
    isSpeechBubbleVisible.value = false;
    speechBubbleText.value = '';
    isSpeechBubbleLoading.value = false;
    analyzingSource.value = '';
  }

  void _startSpeechBubbleStream(
    Stream<Either<Failure, String>> stream, {
    required String source,
  }) {
    _speechBubbleSubscription?.cancel();
    isSpeechBubbleVisible.value = true;
    isSpeechBubbleLoading.value = true;
    speechBubbleText.value = '';
    analyzingSource.value = source;

    _speechBubbleSubscription = stream.listen(
      (result) {
        result.fold(
          (failure) {
            isSpeechBubbleLoading.value = false;
            analyzingSource.value = '';
            ErrorBanner.show(message: 'Analyse fehlgeschlagen.');
          },
          (chunk) {
            if (isSpeechBubbleLoading.value) {
              isSpeechBubbleLoading.value = false;
              analyzingSource.value = '';
            }
            speechBubbleText.value += chunk;
          },
        );
      },
      onError: (_) {
        isSpeechBubbleLoading.value = false;
        analyzingSource.value = '';
        ErrorBanner.show(message: 'Analyse fehlgeschlagen.');
      },
      onDone: () {
        isSpeechBubbleLoading.value = false;
        analyzingSource.value = '';
      },
    );
  }

  Future<void> analyzePhotoForSpeechBubble(File imageFile) async {
    const prompt =
        'Analysiere dieses Foto von meinem Hund. Was könnte er sehen, fühlen oder denken? '
        'Antworte kurz und lebendig in der ersten Person als wärst du der Hund. Auf Deutsch.';

    _startSpeechBubbleStream(
      _chatRepository.sendMessageWithImageStream(prompt, currentPetId, imageFile),
      source: 'photo',
    );
  }

  Future<void> startBarkRecording() async {
    try {
      _audioRecorder ??= AudioRecorder();
      final hasPermission = await _audioRecorder!.hasPermission();
      if (!hasPermission) {
        ErrorBanner.show(message: 'Bitte gewähre Zugriff auf das Mikrofon.');
        return;
      }
      // Hide any existing hold-hint as soon as the user starts a new press.
      _holdHintTimer?.cancel();
      showHoldHint.value = false;

      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/bark_${DateTime.now().millisecondsSinceEpoch}.aac';
      await _audioRecorder!.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      isRecording.value = true;
      _recordingStartTime = DateTime.now();
      recordingSeconds.value = 0;
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_recordingStartTime == null) return;
        recordingSeconds.value = DateTime.now().difference(_recordingStartTime!).inSeconds;
      });
    } catch (e) {
      ErrorBanner.show(message: 'Aufnahme konnte nicht gestartet werden.');
    }
  }

  Future<void> stopBarkRecordingAndAnalyze() async {
    if (!isRecording.value) return;
    try {
      await _audioRecorder?.stop();
    } catch (_) {}
    isRecording.value = false;
    _recordingTimer?.cancel();
    _recordingTimer = null;

    final pressedFor = _recordingStartTime == null
        ? Duration.zero
        : DateTime.now().difference(_recordingStartTime!);
    _recordingStartTime = null;

    // If the user released too early, treat it as a tap: show a hint
    // instead of submitting an essentially silent clip.
    if (pressedFor < _minRecordingDuration) {
      recordingSeconds.value = 0;
      _showHoldHint();
      return;
    }

    recordingSeconds.value = 0;

    const prompt =
        'Mein Hund bellt oder kommuniziert gerade. Was versucht er mir zu sagen? '
        'Antworte kurz und lebendig in der ersten Person als wärst du der Hund. Auf Deutsch.';

    _startSpeechBubbleStream(
      _chatRepository.sendMessageStream(prompt, currentPetId),
      source: 'bark',
    );
  }

  void _showHoldHint() {
    showHoldHint.value = true;
    _holdHintTimer?.cancel();
    _holdHintTimer = Timer(_holdHintDisplayDuration, () {
      showHoldHint.value = false;
    });
  }

  /// Public entry point used by the UI when the user taps the bark button
  /// without holding it long enough to start a recording.
  void showHoldHintMessage() => _showHoldHint();

  // ── Existing image message method ─────────────────────────────────────────

  Future<void> sendMessageWithImage(String message, File imageFile) async {
    if (message.trim().isEmpty) return;
    contextSuggestions.clear();

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: message.trim(),
      isUser: true,
      timestamp: DateTime.now(),
      imagePath: imageFile.path,
    );
    messages.add(userMessage);
    update();

    // Check if AI access is restricted
    final isRestricted = await _subscriptionAccessService.isAiAccessRestricted();
    if (isRestricted) {
      final aiMessageId = '${DateTime.now().millisecondsSinceEpoch}_ai';
      final aiMessage = ChatMessage(
        id: aiMessageId,
        message: 'Deine gesamten kostenlosen AI-Token wurden aufgebraucht. Leider können wir diese App nicht ohne finanzielle Unterstützung für die KI-Funktionen betreiben. Bitte Premium abonnieren, um das Feature weiterhin verwenden zu können.',
        isUser: false,
        timestamp: DateTime.now(),
        isStreaming: false,
      );
      messages.add(aiMessage);
      update();
      return;
    }

    final aiMessageId = '${DateTime.now().millisecondsSinceEpoch}_ai';
    final aiMessage = ChatMessage(
      id: aiMessageId,
      message: '',
      isUser: false,
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    messages.add(aiMessage);
    update();

    isLoading.value = true;
    isStreaming.value = true;
    currentStreamingMessage.value = '';

    try {
      _streamSubscription = _chatRepository
          .sendMessageWithImageStream(message, currentPetId, imageFile)
          .listen(
            (result) {
              result.fold((failure) => _handleError(failure), (chunk) => _handleStreamChunk(aiMessageId, chunk));
            },
            onError: (error) => _handleStreamError(aiMessageId, error.toString()),
            onDone: () {
              _handleStreamComplete(aiMessageId);
              refreshGeneralContexts();
            },
          );
    } catch (e) {
      _handleStreamError(aiMessageId, e.toString());
    }
  }
}
