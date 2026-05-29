import 'package:dog_ai_app/modules/chat/controller/ai_chat_controller.dart';
import 'package:dog_ai_app/modules/chat/models/chat_message_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatExampleWidget extends StatelessWidget {
  const ChatExampleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AiChatController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Chat'),
        actions: [IconButton(onPressed: controller.clearMessages, icon: const Icon(Icons.clear_all))],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: Obx(
              () => ListView.builder(
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  return _buildMessageBubble(message);
                },
              ),
            ),
          ),

          // Input Section
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(hintText: 'Nachricht eingeben...', border: OutlineInputBorder()),
                    onSubmitted: (text) {
                      if (text.trim().isNotEmpty) {
                        controller.sendMessage(text);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Obx(
                  () => IconButton(
                    onPressed: controller.isLoading.value ? controller.stopStreaming : null,
                    icon: Icon(controller.isLoading.value ? Icons.stop : Icons.send),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(Get.context!).size.width * 0.7),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: message.isUser ? Colors.blue[100] : Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message.message, style: const TextStyle(fontSize: 16)),
                if (message.isStreaming) const SizedBox(width: 20, height: 20, child: CupertinoActivityIndicator()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
