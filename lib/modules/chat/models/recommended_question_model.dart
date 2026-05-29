import 'package:dog_ai_app/utils/app_assets.dart';

class RecommendedQuestionModel {
  final String title;
  final String icon;
  final List<String> questions;

  RecommendedQuestionModel({required this.title, required this.icon, required this.questions});
}

List<RecommendedQuestionModel> recommendedQuestions = [
  RecommendedQuestionModel(
    title: 'Ernährung',
    icon: AppAssets.dogFood,
    questions: [
      'Welches Futter ist für meinen Hund am besten geeignet?',
      'Wann und wie oft sollte ich meinen Hund füttern?',
      'Welche Leckerlis darf mein Hund haben und wie viele?',
      '  Trinkt mein Hund genug Wasser?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Gesundheitsvorsorge',
    icon: AppAssets.heart,
    questions: [
      'Wann war mein Hund das letzte Mal beim Tierarzt?',
      'Sind alle Impfungen und Entwurmungen aktuell?',
      'Wie pflege ich die Zähne und das Fell meines Hundes richtig?',
      'Erkenne ich Krankheitsanzeichen bei meinem Hund rechtzeitig?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Bewegung',
    icon: AppAssets.dogFigure,
    questions: [
      'Bekommt mein Hund genug Auslauf pro Tag?',
      'Ist das Bewegungspensum für Rasse und Alter angemessen?',
      'Welche Aktivitäten machen meinem Hund besonders Spaß?',
      'Wie passe ich die Bewegung an das Wetter an?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Erziehung',
    icon: AppAssets.book,
    questions: [
      'Beherrscht mein Hund die wichtigsten Grundkommandos?',
      'Wie kann ich meinen Hund mental fordern und fördern?',
      'Welche Aktivitäten machen meinem Hund besonders Spaß?',
      'Wie passe ich die Bewegung an das Wetter an?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Sozialisation',
    icon: AppAssets.dogOuting,
    questions: [
      'Hat mein Hund genug Kontakt zu anderen Hunden?',
      'Ist mein Hund gut an verschiedene Menschen gewöhnt?',
      'Wie reagiert mein Hund in neuen Umgebungen?',
      'Sollte mein Hund eine Hundeschule besuchen?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Sicherheit',
    icon: AppAssets.security,
    questions: [
      'Halte ich alle Leinen- und Maulkorbbestimmungen ein?',
      'Ist mein Hund im Auto sicher transportiert?',
      'Ist mein Hund richtig gekennzeichnet und registriert?',
      'Sind Garten und Wohnung hundesicher gestaltet?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Rechtliche Verantwortung',
    icon: AppAssets.wait,
    questions: [
      'Ist mein Hund ordnungsgemäß angemeldet und versteuert?',
      'Habe ich eine ausreichende Haftpflichtversicherung?',
      'Kenne ich die örtlichen Hundebestimmungen?',
      'Benötige ich einen Sachkundenachweis für meinen Hund?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Wohlbefinden',
    icon: AppAssets.sadEmoji,
    questions: [
      'Hat mein Hund einen gemütlichen Rückzugsort?',
      'Welches Spielzeug beschäftigt und entspannt meinen Hund?',
      'Wie schütze ich meinen Hund vor Hitze und Kälte?',
      'Erkenne ich Stressanzeichen bei meinem Hund?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Lebensplanung',
    icon: AppAssets.checklist,
    questions: [
      'Wie unterstütze ich meinen Welpen in der Entwicklung?',
      'Was muss ich bei einem älteren Hund beachten?',
      'Wie löse ich die Betreuung während des Urlaubs?',
      'Bin ich auf Notfälle mit meinem Hund vorbereitet?',
    ],
  ),
  RecommendedQuestionModel(
    title: 'Reisen mit Hund',
    icon: AppAssets.docLoc,
    questions: [
      'Brauche ich spezielle Dokumente oder Nachweise?',
      'Was muss ich bei Auslandsreisen beachten (Impfungen, Pässe, Einreisebestimmungen)?',
      'Was mache ich, wenn mein Hund am Reiseziel krank wird?',
      'Wie finde ich vertrauensvolle Hundesitter oder Pensionen?',
    ],
  ),
];
