import 'package:flutter/material.dart';
import 'package:dog_ai_app/widgets/ai_loading_text.dart';

class AiNotificationLoadingWidget extends StatelessWidget {
  const AiNotificationLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: AiLoadingText(
        isLoading: true,
        texts: [
          'Online Suche läuft',
          'Erstelle deine Erinnerungen',
        ],
      ),
    );
  }
}
