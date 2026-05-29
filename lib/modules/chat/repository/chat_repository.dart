import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:dog_ai_app/modules/chat/controller/ai_chat_controller.dart';
import 'package:dog_ai_app/modules/chat/models/chat_message_model.dart';
import 'package:dog_ai_app/modules/chat/models/general_context_model.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:dog_ai_app/utils/api_endpoints.dart';
import 'package:dog_ai_app/utils/failures.dart';
import 'package:dog_ai_app/utils/methods.dart';
import 'package:get/get.dart' as getx;

abstract class ChatRepository {
  Stream<Either<Failure, String>> sendMessageStream(
    String message,
    String petId,
  );
  Stream<Either<Failure, String>> sendMessageWithImageStream(
    String message,
    String petId,
    File imageFile,
  );
  Future<Either<Failure, List<ChatMessage>>> getChatMessages({
    String? petId,
    int? limit,
    int? offset,
  });
  Future<Either<Failure, List<GeneralContext>>> getGeneralContext(String petId);
  Future<Either<Failure, void>> deleteGeneralContext(String contextId);
}

class ChatRepositoryImpl implements ChatRepository {
  final ApiService _apiService;
  ChatRepositoryImpl({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  /// Clean content string to remove any JSON artifacts that might have leaked in
  String _cleanContent(String content) {
    // Remove any JSON-like patterns that might be embedded in the content
    String cleaned = content;
    
    // Remove patterns like: {"type":"content","data":"... or {"type":"context","data":"...
    cleaned = cleaned.replaceAll(RegExp(r'\{"type":"(?:content|context)","data":"'), '');
    
    // Remove any remaining JSON artifacts at the start
    if (cleaned.trim().startsWith('{') && cleaned.contains('"type":"')) {
      // Try to find where the actual content starts after the JSON
      final match = RegExp(r'\{"type":"[^"]+","data":"([^"]*)"').firstMatch(cleaned);
      if (match != null && match.groupCount > 0) {
        cleaned = match.group(1) ?? cleaned;
      } else {
        // If we can't parse it, try to extract text after the JSON structure
        final jsonEnd = cleaned.indexOf('"}');
        if (jsonEnd > 0) {
          cleaned = cleaned.substring(jsonEnd + 2);
        }
      }
    }
    
    return cleaned;
  }

  @override
  Stream<Either<Failure, String>> sendMessageStream(
    String message, [
    String? petId,
  ]) async* {
    try {
      final germanMessage = message;
      final Map<String, dynamic> formDataMap = {'message': germanMessage};
      if (petId != null && petId.isNotEmpty) {
        formDataMap['petId'] = petId;
      }
      final formData = FormData.fromMap(formDataMap);
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final response = await _apiService.dio.post(
        ApiEndpoints.chat,
        data: formData,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 120),
          headers: {
            'Accept': 'text/event-stream',
            'X-Device-ID': device.data['identifierForVendor'],
          },
        ),
      );

      if (response.statusCode == 200) {
        final stream = response.data as ResponseBody;
        final controller = StreamController<Either<Failure, String>>();
        StringBuffer buffer = StringBuffer();

        stream.stream.listen(
          (chunk) {
            try {
              final chunkString = utf8.decode(chunk);
              final events = chunkString.split('\n\n');

              for (final event in events) {
                if (event.trim().isEmpty) continue;
                final lines = event.split('\n');
                String? eventType;
                String? eventData;

                for (final line in lines) {
                  if (line.startsWith('event: ')) {
                    eventType = line.substring(7).trim();
                  } else if (line.startsWith('data: ')) {
                    eventData = line.substring(6).trim();
                  }
                }

                if (eventType == 'message' && eventData != null) {
                  if (eventData.contains('"type":"done"')) {
                    controller.close();
                    return;
                  }

                  try {
                    final jsonData = json.decode(eventData);
                    final eventJsonType = jsonData['type'] as String?;
                    
                    // Handle different event types
                    if (eventJsonType == 'content') {
                      // Extract data field from content events - this is the actual message
                      final content = jsonData['data'];
                      if (content != null && content.toString().isNotEmpty) {
                        var contentString = content.toString();
                        // Clean any JSON artifacts from the content
                        contentString = _cleanContent(contentString);
                        // Only add if it's valid content (not JSON structure)
                        if (contentString.isNotEmpty &&
                            !contentString.trim().startsWith('{') &&
                            !contentString.contains('"type":"')) {
                          buffer.write(contentString);
                          controller.add(Right(contentString));
                        }
                      }
                    } else if (eventJsonType == 'context') {
                      // Skip context events - they're metadata, not for display
                      continue;
                    } else if (eventJsonType == 'error') {
                      // Handle error events
                      final errorMessage = jsonData['error'] ?? jsonData['data'] ?? 'Unknown error';
                      controller.add(Left(ServerFailure(errorMessage.toString())));
                    } else {
                      // For other types or if type is missing, try to extract data field
                      final content = jsonData['data'];
                      if (content != null && content.toString().isNotEmpty) {
                        var contentString = content.toString();
                        contentString = _cleanContent(contentString);
                        if (contentString.isNotEmpty &&
                            !contentString.trim().startsWith('{') &&
                            !contentString.contains('"type":"')) {
                          buffer.write(contentString);
                          controller.add(Right(contentString));
                        }
                      }
                    }
                  } catch (e) {
                    // If JSON parsing fails, check if it looks like a JSON structure
                    // If it does, skip it to prevent JSON artifacts from appearing
                    if (eventData.trim().startsWith('{') && 
                        (eventData.contains('"type"') || eventData.contains('"data"'))) {
                      // This looks like a JSON structure - skip it to avoid artifacts
                      continue;
                    }
                    // Check if it contains context/content type strings
                    if (eventData.contains('"type":"context"') ||
                        eventData.contains('"type":"content"')) {
                      continue;
                    }
                    // Only display raw data if it's clearly plain text (not JSON)
                    if (eventData.isNotEmpty && 
                        !eventData.contains('"type":"done"') &&
                        !eventData.trim().startsWith('{')) {
                      buffer.write(eventData);
                      controller.add(Right(eventData));
                    }
                  }
                } else if (eventType == 'context' || eventType == 'content') {
                  // Explicitly ignore context and content events
                  continue;
                }
              }
            } catch (e) {
              final chunkString = String.fromCharCodes(chunk);
              // Filter out context/content-related JSON, allow other content
              if (chunkString.trim().isNotEmpty && 
                  !chunkString.contains('"type":"context"') &&
                  !chunkString.contains('"type":"content"') &&
                  !(chunkString.trim().startsWith('{') && chunkString.contains('"type":"'))) {
                buffer.write(chunkString);
                controller.add(Right(chunkString));
              }
            }
          },
          onError: (error) {
            controller.add(Left(ServerFailure('Stream error: $error')));
            controller.close();
          },
          onDone: () {
            controller.close();
          },
        );

        await for (final result in controller.stream) {
          yield result;
        }
      } else {
        yield Left(ServerFailure('Fehler beim Abrufen der Antwort von der KI'));
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        yield Left(
          NetworkFailure(
            'Zeitüberschreitung bei der Verbindung. Bitte überprüfe deine Internetverbindung.',
          ),
        );
      } else if (e.type == DioExceptionType.connectionError) {
        yield Left(
          NetworkFailure(
            'Keine Internetverbindung. Bitte überprüfe dein Netzwerk.',
          ),
        );
      } else if (e.response != null) {
        final errorMessage = _apiService.extractErrorMessage(e.response?.data);
        yield Left(ServerFailure(errorMessage));
      } else {
        yield Left(
          ServerFailure(
            'Ein unerwarteter Fehler ist aufgetreten: ${e.message}',
          ),
        );
      }
    } catch (e) {
      yield Left(ServerFailure('Ein unerwarteter Fehler ist aufgetreten: $e'));
    }
  }

  @override
  Stream<Either<Failure, String>> sendMessageWithImageStream(
    String message,
    String petId,
    File imageFile,
  ) async* {
    try {
      final germanMessage = message;
      final formData = FormData.fromMap({
        'message': germanMessage,
        'petId': petId,
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'image_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      });

      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final response = await _apiService.dio.post(
        ApiEndpoints.chat,
        data: formData,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 120),
          headers: {
            'Accept': 'text/event-stream',
            'X-Device-ID': device.data['identifierForVendor'],
          },
        ),
      );

      if (response.statusCode == 200) {
        final stream = response.data as ResponseBody;
        final controller = StreamController<Either<Failure, String>>();
        StringBuffer buffer = StringBuffer();

        stream.stream.listen(
          (chunk) {
            try {
              final chunkString = utf8.decode(chunk);
              final events = chunkString.split('\n\n');

              for (final event in events) {
                if (event.trim().isEmpty) continue;
                final lines = event.split('\n');
                String? eventType;
                String? eventData;

                for (final line in lines) {
                  if (line.startsWith('event: ')) {
                    eventType = line.substring(7).trim();
                  } else if (line.startsWith('data: ')) {
                    eventData = line.substring(6).trim();
                  }
                }

                if (eventType == 'message' && eventData != null) {
                  if (eventData.contains('"type":"done"')) {
                    controller.close();
                    return;
                  }

                  try {
                    final jsonData = json.decode(eventData);
                    final eventJsonType = jsonData['type'] as String?;
                    
                    // Handle different event types
                    if (eventJsonType == 'content') {
                      // Extract data field from content events - this is the actual message
                      final content = jsonData['data'];
                      if (content != null && content.toString().isNotEmpty) {
                        var contentString = content.toString();
                        // Clean any JSON artifacts from the content
                        contentString = _cleanContent(contentString);
                        // Only add if it's valid content (not JSON structure)
                        if (contentString.isNotEmpty &&
                            !contentString.trim().startsWith('{') &&
                            !contentString.contains('"type":"')) {
                          buffer.write(contentString);
                          controller.add(Right(contentString));
                        }
                      }
                    } else if (eventJsonType == 'context') {
                      // Skip context events - they're metadata, not for display
                      continue;
                    } else if (eventJsonType == 'error') {
                      // Handle error events
                      final errorMessage = jsonData['error'] ?? jsonData['data'] ?? 'Unknown error';
                      controller.add(Left(ServerFailure(errorMessage.toString())));
                    } else {
                      // For other types or if type is missing, try to extract data field
                      final content = jsonData['data'];
                      if (content != null && content.toString().isNotEmpty) {
                        var contentString = content.toString();
                        contentString = _cleanContent(contentString);
                        if (contentString.isNotEmpty &&
                            !contentString.trim().startsWith('{') &&
                            !contentString.contains('"type":"')) {
                          buffer.write(contentString);
                          controller.add(Right(contentString));
                        }
                      }
                    }
                  } catch (e) {
                    // If JSON parsing fails, check if it looks like a JSON structure
                    // If it does, skip it to prevent JSON artifacts from appearing
                    if (eventData.trim().startsWith('{') && 
                        (eventData.contains('"type"') || eventData.contains('"data"'))) {
                      // This looks like a JSON structure - skip it to avoid artifacts
                      continue;
                    }
                    // Check if it contains context/content type strings
                    if (eventData.contains('"type":"context"') ||
                        eventData.contains('"type":"content"')) {
                      continue;
                    }
                    // Only display raw data if it's clearly plain text (not JSON)
                    if (eventData.isNotEmpty && 
                        !eventData.contains('"type":"done"') &&
                        !eventData.trim().startsWith('{')) {
                      buffer.write(eventData);
                      controller.add(Right(eventData));
                    }
                  }
                } else if (eventType == 'context' || eventType == 'content') {
                  // Explicitly ignore context and content events
                  continue;
                }
              }
            } catch (e) {
              final chunkString = String.fromCharCodes(chunk);
              // Filter out context/content-related JSON, allow other content
              if (chunkString.trim().isNotEmpty && 
                  !chunkString.contains('"type":"context"') &&
                  !chunkString.contains('"type":"content"') &&
                  !(chunkString.trim().startsWith('{') && chunkString.contains('"type":"'))) {
                buffer.write(chunkString);
                controller.add(Right(chunkString));
              }
            }
          },
          onError: (error) {
            controller.add(
              Left(ServerFailure('Stream error with image: $error')),
            );
            controller.close();
          },
          onDone: () {
            controller.close();
          },
        );

        await for (final result in controller.stream) {
          yield result;
        }
      } else {
        yield Left(
          ServerFailure('Fehler beim Abrufen der Antwort von der KI mit Bild'),
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        yield Left(
          NetworkFailure(
            'Zeitüberschreitung bei der Verbindung. Bitte überprüfe deine Internetverbindung.',
          ),
        );
      } else if (e.type == DioExceptionType.connectionError) {
        yield Left(
          NetworkFailure(
            'Keine Internetverbindung. Bitte überprüfe dein Netzwerk.',
          ),
        );
      } else if (e.response != null) {
        final errorMessage = _apiService.extractErrorMessage(e.response?.data);
        yield Left(ServerFailure(errorMessage));
      } else {
        yield Left(
          ServerFailure(
            'Ein unerwarteter Fehler ist aufgetreten: ${e.message}',
          ),
        );
      }
    } catch (e) {
      yield Left(ServerFailure('Ein unerwarteter Fehler ist aufgetreten: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ChatMessage>>> getChatMessages({
    String? petId,
    int? limit,
    int? offset,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (petId != null && petId.isNotEmpty) {
        queryParams['petId'] = petId;
      }
      if (limit != null) {
        queryParams['limit'] = limit.toString();
      }
      if (offset != null) {
        queryParams['offset'] = offset.toString();
      }
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final response = await _apiService.dio.get(
        ApiEndpoints.chatMessages,
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'X-Device-ID': device.data['identifierForVendor'],
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>;
        final messages = data
            .map((item) => ChatMessage.fromJson(item))
            .toList();
        return Right(messages);
      } else {
        return Left(ServerFailure('Fehler beim Abrufen der Chat-Nachrichten'));
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        return Left(
          NetworkFailure(
            'Zeitüberschreitung bei der Verbindung. Bitte überprüfe deine Internetverbindung.',
          ),
        );
      } else if (e.type == DioExceptionType.connectionError) {
        return Left(
          NetworkFailure(
            'Keine Internetverbindung. Bitte überprüfe dein Netzwerk.',
          ),
        );
      } else if (e.response != null) {
        if (e.response?.statusCode == 400) {
          return Left(ServerFailure('Ungültige Anfrageparameter'));
        } else if (e.response?.statusCode == 401) {
          return Left(
            ServerFailure('Unautorisiert: Ungültiger oder fehlender Token'),
          );
        } else if (e.response?.statusCode == 404) {
          return Left(
            ServerFailure(
              'Haustier nicht gefunden oder Benutzer hat keinen Zugriff',
            ),
          );
        } else if (e.response?.statusCode == 500) {
          return Left(
            ServerFailure('Fehler beim Abrufen der Chat-Nachrichten'),
          );
        }
        final errorMessage = _apiService.extractErrorMessage(e.response?.data);
        return Left(ServerFailure(errorMessage));
      } else {
        return Left(
          ServerFailure(
            'Ein unerwarteter Fehler ist aufgetreten: ${e.message}',
          ),
        );
      }
    } catch (e) {
      return Left(ServerFailure('Ein unerwarteter Fehler ist aufgetreten: $e'));
    }
  }

  @override
  Future<Either<Failure, List<GeneralContext>>> getGeneralContext(
    String petId,
  ) async {
    try {
      final response = await _apiService.dio.get(
        ApiEndpoints.petContexts(petId),
        options: Options(headers: {'Accept': 'application/json'}),
      );
      if (response.statusCode == 200) {
        final List data = response.data['data'] as List;
        final contexts = data.map((e) => GeneralContext.fromJson(e)).toList();
        return right(contexts);
      }
      return left(ServerFailure('Failed to load context'));
    } on DioException catch (e) {
      final msg =
          _apiService.extractErrorMessage(e.response?.data) ??
          e.message ??
          'Network error';
      return left(ServerFailure(msg));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteGeneralContext(String contextId) async {
    try {
      final petId = getx.Get.find<AiChatController>().currentPetId;
      await _apiService.dio.delete(
        ApiEndpoints.petContextDetail(petId, contextId),
        options: Options(headers: {'Accept': 'application/json'}),
      );
      return right(null);
    } on DioException catch (e) {
      final msg =
          _apiService.extractErrorMessage(e.response?.data) ??
          e.message ??
          'Network error';
      return left(ServerFailure(msg));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
  
}
