import 'package:dog_ai_app/modules/chat/models/general_context_model.dart';
import 'package:dog_ai_app/modules/chat/repository/chat_repository.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/delete_context_confirmation_dialog.dart';
import 'package:dog_ai_app/widgets/pregnancy_share_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class PetProfileController extends GetxController {
  late PetModel pet;
  final String petId;
  final RxList<GeneralContext> generalContexts = <GeneralContext>[].obs;
  final RxBool isLoadingContext = false.obs;
  final RxBool hasLoadedContextOnce = false.obs;
  final RxBool showAllContexts = false.obs;
  final int _displayLimit = 3;
  final ChatRepository _chatRepository = ChatRepositoryImpl();
  PetProfileController({required this.pet}) : petId = pet.petId;

  @override
  void onInit() {
    super.onInit();
    loadGeneralContexts();
  }

  List<GeneralContext> get displayedContexts {
    if (showAllContexts.value) return generalContexts;
    return generalContexts.take(_displayLimit).toList();
  }

  void toggleShowAll() {
    showAllContexts.value = !showAllContexts.value;
  }

  Future<void> loadGeneralContexts({bool forceReload = false}) async {
    if (petId.isEmpty) {
      _resetContextUI();
      return;
    }
    isLoadingContext.value = true;
    update();
    try {
      final result = await _chatRepository.getGeneralContext(petId);
      result.fold(
        (_) => _resetContextUI(),
        (contexts) {
          generalContexts.assignAll(contexts);
          _applyDisplayLimit();
          hasLoadedContextOnce.value = true;
        },
      );
    } catch (_) {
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
    result.fold(
      (_) {},
      (_) {
        generalContexts.removeWhere((c) => c.id == contextId);
        _applyDisplayLimit();
        update();
      },
    );
  }

  Future<void> deleteAllContexts() async {
    if (generalContexts.isEmpty) return;

    // Show confirmation dialog
    final confirmed = await showDeleteContextConfirmationDialog(petName: pet.name);
    if (confirmed != true) {
      return; // User cancelled
    }

    final ids = generalContexts.map((c) => c.id).toList();
    bool hasError = false;
    for (final id in ids) {
      final result = await _chatRepository.deleteGeneralContext(id);
      result.fold(
        (_) => hasError = true,
        (_) {
          generalContexts.removeWhere((c) => c.id == id);
          _applyDisplayLimit();
          update();
        },
      );
    }
  }

  void _applyDisplayLimit() {
    if (generalContexts.length > _displayLimit) {
      showAllContexts.value = false;
    }
  }

  void _resetContextUI() {
    generalContexts.clear();
    showAllContexts.value = false;
    hasLoadedContextOnce.value = true;
  }

  String getFieldValue(String? value, [String defaultValue = 'Data not available']) {
    return (value != null && value.trim().isNotEmpty) ? value : defaultValue;
  }

  String getErrorValue(String? value, String fieldName) {
    return (value == null || value.trim().isEmpty) ? 'Keine Daten verfügbar' : value;
  }
  String calculateDueDateRange(PetModel pet) {
    final start = parsePregnancyDate(pet.pregnancyStartDate);
    if (start == null) return 'Unbekannt';
    final dueStart = start.add(const Duration(days: 57));
    final dueEnd = start.add(const Duration(days: 63));
    return '${DateFormat('d MMM', 'de').format(dueStart)}–${DateFormat('d MMM yyyy', 'de').format(dueEnd)}';
  }
  DateTime? parsePregnancyDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      if (dateStr.contains('/')) {
        final p = dateStr.split('/');
        return DateTime(int.parse(p[2]), int.parse(p[0]), int.parse(p[1]));
      }
      return DateTime.parse(dateStr.split('T').first);
    } catch (_) {
      return null;
    }
  }

  Color getTextColor(String? value) {
    return (value == null || value.isEmpty) ? Colors.red : AppColors.black;
  }
  void sharePregnancyCard(PetModel pet) {
  final dueDateRange = calculateDueDateRange(pet);
  Get.to(() => PetPregnancyShareScreen(pet: pet, dueDateRange: dueDateRange));
}
}