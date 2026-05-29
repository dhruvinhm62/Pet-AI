import 'package:flutter/material.dart';
import 'package:dog_ai_app/widgets/ai_loading_text.dart';

class AiChatThinkingWidget extends StatelessWidget {
  const AiChatThinkingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: AiLoadingText(
        isLoading: true,
        texts: [
          'Online Suche läuft',
          'Angepasst an deinen Hund',
          'Überprüfe Informationen',
        ],
      ),
    );
  }
}
