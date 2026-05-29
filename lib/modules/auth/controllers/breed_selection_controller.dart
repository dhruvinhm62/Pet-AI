import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BreedSelectionController extends GetxController {
  final searchController = TextEditingController();
  final RxString selectedBreed = ''.obs;
  final RxList<String> filteredBreeds = <String>[].obs;

  final List<String> _allBreeds = [
    'Deutscher Schäferhund',
    'Bulldogge', // besser: Englische Bulldogge
    'Golden Retriever',
    'Französische Bulldogge',
    'Labrador Retriever',
    'Pudel', // besser: Großpudel, Kleinpudel, Zwergpudel, Toypudel – aber „Pudel" ist akzeptiert
    'Beagle',
    'Rottweiler',
    'Yorkshire Terrier',
    'Boxer',
    'Dackel', // besser: Deutscher Dachshund (kurz-, rau-, langhaarig)
    'Deutsche Dogge',
    'Sibirischer Husky',
    'Dobermann',
    'Shih Tzu',
    'Chihuahua',
    'Australian Shepherd', // KORREKTUR: war „Australischer Schäferhund" → offiziell „Australian Shepherd"
    'Cocker Spaniel', // besser: American Cocker Spaniel oder English Cocker Spaniel
    'Border Collie',
    'Akita',
    'Malteser',
    'Bichon Frisé',
    'Bernhardiner',
    'Berner Sennenhund',
    'Papillon',
    'Weimaraner',
    'Neufundländer',
    'Zwergspitz', // besser: Deutscher Zwergspitz
    'Englischer Setter',
    'Basenji',
    'Whippet',
    'Bullmastiff',
    'Alaskan Malamute',
    'Schottischer Terrier',
    'Airedale Terrier',
    'Cane Corso',
    'Irischer Setter',
    'Zwergschnauzer',
    'Havaneser',
    'Belgischer Schäferhund Malinois', // KORREKTUR: war „Belgischer Malinois" → offiziell Teil der Rasse „Belgischer Schäferhund"
    'Shiba Inu',
    'Tibet Terrier',
    'Samojede',
    'Greyhound',
    'Deutscher Jagdterrier', // FEHLEND – sehr beliebt in DE
    'Pointer', // besser: English Pointer
    'Lhasa Apso',
    'Japan Chin',
    'Saluki',
    'Afghanischer Windhund',
    'Irischer Wolfshund',
    'Kooikerhondje',
    'Leonberger',
    'Mastiff', // besser: Englische Mastiff
    'Mops',
    'Norwegischer Elchhund',
    'Pharaonenhund',
    'Rhodesian Ridgeback',
    'Russischer Schwarzer Terrier',
    'Schipperke',
    'Sealyham Terrier',
    'Spanischer Wasserhund',
    'Spinone Italiano',
    'Staffordshire Bullterrier',
    'Sussex Spaniel',
    'Belgischer Schäferhund Tervueren', // KORREKTUR: war „Tervueren" → gehört zu „Belgischer Schäferhund"
    'Volpino Italiano',
    'West Highland White Terrier',
    'Wolfsspitz',
    'Xoloitzcuintli',
    'Jack Russell Terrier', // FEHLEND – extrem beliebt in DE
    'Cavalier King Charles Spaniel', // FEHLEND – sehr populär
    'Dalmatiner', // FEHLEND
    'Mittelspitz', // FEHLEND – beliebt in DE
    'Großspitz', // FEHLEND
    'Pomeranian', // oft mit Zwergspitz gleichgesetzt, aber eigenständig
    'Bolonkazwerg', // FEHLEND – aufstrebend
    'Parson Russell Terrier', // FEHLEND
    'Flat Coated Retriever', // FEHLEND
    'Nova Scotia Duck Tolling Retriever', // FEHLEND – beliebt
    'Ich kenne die Hunderasse nicht.',
  ];

  // Getter that returns breeds sorted alphabetically, with "Ich kenne die Hunderasse nicht." at the end
  List<String> get popularBreeds {
    final unknownBreed = 'Ich kenne die Hunderasse nicht.';
    final breedsWithoutUnknown = _allBreeds.where((breed) => breed != unknownBreed).toList();
    breedsWithoutUnknown.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [...breedsWithoutUnknown, unknownBreed];
  }

  final Map<int, AnimationController> animationControllers = {};
  bool hasPlayedEntrance = false;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_filterBreeds);
    filteredBreeds.assignAll(popularBreeds);
  }

  void initialize(String? initialBreed) {
    selectedBreed.value = initialBreed ?? '';
    filteredBreeds.assignAll(popularBreeds);
    hasPlayedEntrance = false;
  }

  void registerAnimationController(int index, AnimationController controller) {
    animationControllers[index] = controller;
  }

  void unregisterAnimationController(int index) {
    animationControllers.remove(index);
  }

  void _filterBreeds() {
    final query = searchController.text.toLowerCase();

    final wasSearching = query.isNotEmpty || searchController.text.isNotEmpty;

    List<String> breeds;
    if (query.isEmpty) {
      breeds = popularBreeds;
    } else {
      final unknownBreed = 'Ich kenne die Hunderasse nicht.';
      final matchingBreeds = popularBreeds.where((breed) => breed.toLowerCase().contains(query)).toList();
      // Sort alphabetically, keeping unknown breed at the end if it matches
      matchingBreeds.sort((a, b) {
        if (a == unknownBreed) return 1;
        if (b == unknownBreed) return -1;
        return a.toLowerCase().compareTo(b.toLowerCase());
      });
      breeds = matchingBreeds;
    }

    filteredBreeds.assignAll(breeds);

    if (wasSearching) {
      for (var entry in animationControllers.entries) {
        entry.value.value = 1.0;
      }
      hasPlayedEntrance = true;
    }
  }

  void updateSelectedBreed(String breed) {
    selectedBreed.value = breed;
  }

  @override
  void onClose() {
    searchController.removeListener(_filterBreeds);
    searchController.dispose();
    for (final controller in animationControllers.values) {
      controller.dispose();
    }
    animationControllers.clear();
    super.onClose();
  }
}
