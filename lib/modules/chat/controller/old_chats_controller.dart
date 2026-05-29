import 'dart:async';
import 'dart:developer' as developer;
import 'package:dog_ai_app/modules/chat/models/chat_message_model.dart';
import 'package:dog_ai_app/modules/chat/repository/chat_repository.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OldChatsController extends GetxController {
  final ChatRepository _chatRepository = ChatRepositoryImpl();
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxMap<String, bool> showMoreMap = <String, bool>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchChatMessages();
  }

  Future<void> fetchChatMessages() async {
    developer.log('Fetching chat messages', name: 'OldChatsController');
    isLoading.value = true;
    final result = await _chatRepository.getChatMessages(limit: 100);
    isLoading.value = false;

    result.fold(
      (failure) {
        developer.log(
          'Error fetching chat messages: ${failure.message}',
          name: 'OldChatsController',
          error: failure,
        );

        Fluttertoast.showToast(
          msg: failure.message,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      },
      (chatMessages) {
        developer.log(
          'Successfully fetched ${chatMessages.length} chat messages',
          name: 'OldChatsController',
        );

        messages.assignAll(chatMessages);
        final uniqueDates = chatMessages
            .map((msg) => DateFormat('dd.MM.yyyy').format(msg.timestamp))
            .toSet();

        showMoreMap.assignAll({for (var date in uniqueDates) date: false});
      },
    );
  }

  Map<String, List<ChatMessage>> getGroupedMessages() {
    final grouped = <String, List<ChatMessage>>{};
    for (var message in messages) {
      final dateKey = DateFormat('dd.MM.yyyy').format(message.timestamp);
      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(message);
    }
    return grouped;
  }

  void toggleShowMore(String date) {
    developer.log('Toggling show more for date: $date', name: 'OldChatsController');
    showMoreMap[date] = !(showMoreMap[date] ?? false);
    showMoreMap.refresh();
  }
}
