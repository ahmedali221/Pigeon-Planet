import '../../model/pigeon_model.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Typed demo data for the Pigeon ID feature.
class PigeonDemoData {
  PigeonDemoData._();

  static List<PigeonModel> get pigeons => [
    PigeonModel(
      id: 101,
      ringNumber: 'BE22-5048321',
      breed: localizedText(
        ar: 'بلجيكي - خط Gaby Vandenabeele',
        en: 'Belgian - Gaby Vandenabeele line',
      ),
      gender: PigeonGender.male,
      // hatchDate: DateTime(2022, 3, 15),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق 300 كم - المركز الثالث - 2023',
          en: '300 km race - third place - 2023',
        ),
        localizedText(
          ar: 'سباق 500 كم - المركز الأول  - 2023',
          en: '500 km race - first place - 2023',
        ),
        localizedText(
          ar: 'بطولة الزاجل الوطنية - ذهبية - 2024',
          en: 'National Al-Zajel Championship - Gold - 2024',
        ),
      ],
      qrData: 'PP:BE22-5048321:101',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 102,
      ringNumber: 'NL23-7712345',
      breed: localizedText(
        ar: 'هولندي - خط Van Loon',
        en: 'Dutch - Van Loon Line',
      ),
      gender: PigeonGender.female,
      // hatchDate: DateTime(2023, 1, 20),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق 250 كم - المركز الثاني - 2023',
          en: '250 km race - second place - 2023',
        ),
        localizedText(
          ar: 'كأس هولندا للزاجل - فضية - 2023',
          en: 'Netherlands Cup - Silver - 2023',
        ),
        localizedText(
          ar: 'سباق دولي 600 كم - المركز الخامس - 2024',
          en: 'International race 600 km - fifth place - 2024',
        ),
        localizedText(
          ar: 'البطولة الأوروبية - برونزية - 2024',
          en: 'European Championship - Bronze - 2024',
        ),
      ],
      qrData: 'PP:NL23-7712345:102',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 103,
      ringNumber: 'EG-2024-005678',
      breed: localizedText(
        ar: 'مصري - خط الأبطال',
        en: 'Egyptian - line of heroes',
      ),
      gender: PigeonGender.male,
      // hatchDate: DateTime(2024, 2, 10),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق 200 كم - المركز الأول - 2024',
          en: '200 km race - first place - 2024',
        ),
        localizedText(
          ar: 'كأس النيل للزاجل - ذهبية - 2024',
          en: 'Nile Zajal Cup - Gold - 2024',
        ),
      ],
      qrData: 'PP:EG-2024-005678:103',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 104,
      ringNumber: 'EG-2024-001234',
      breed: localizedText(
        ar: 'مصري هجين - خط بلجيكي مصري',
        en: 'Egyptian Hybrid - Belgian-Egyptian font',
      ),
      gender: PigeonGender.male,
      // hatchDate: DateTime(2024, 4, 5),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق 150 كم - المركز الثاني - 2024',
          en: '150 km race - second place - 2024',
        ),
      ],
      qrData: 'PP:EG-2024-001234:104',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 105,
      ringNumber: 'NL-2023-887744',
      breed: localizedText(
        ar: 'هولندي - خط Van Dyck',
        en: 'Dutch - Van Dyck line',
      ),
      gender: PigeonGender.female,
      // hatchDate: DateTime(2023, 8, 18),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق 400 كم - المركز الأول - 2023',
          en: '400 km race - first place - 2023',
        ),
        localizedText(
          ar: 'بطولة هولندا الكبرى - ذهبية - 2023',
          en: 'Dutch Grand Championship - Gold - 2023',
        ),
        localizedText(
          ar: 'سباق دولي 700 كم - المركز الثاني - 2024',
          en: 'International race 700 km - second place - 2024',
        ),
      ],
      qrData: 'PP:NL-2023-887744:105',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 106,
      ringNumber: 'BE-2024-112233',
      breed: localizedText(
        ar: 'بلجيكي - خط Vandenabeele الأصيل',
        en: 'Belgian - purebred Vandenabeele line',
      ),
      gender: PigeonGender.male,
      // hatchDate: DateTime(2024, 1, 30),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق 350 كم - المركز الأول - 2024',
          en: '350 km race - first place - 2024',
        ),
        localizedText(
          ar: 'كأس بلجيكا - فضية - 2024',
          en: 'Belgian Cup - Silver - 2024',
        ),
      ],
      qrData: 'PP:BE-2024-112233:106',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 107,
      ringNumber: 'SA-2024-009900',
      breed: localizedText(
        ar: 'سعودي - هجين بلجيكي',
        en: 'Saudi-Belgian hybrid',
      ),
      gender: PigeonGender.female,
      // hatchDate: DateTime(2024, 3, 22),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق الخليج 250 كم - المركز الأول - 2024',
          en: 'Gulf Race 250 km - first place - 2024',
        ),
        localizedText(
          ar: 'بطولة المملكة للزاجل - ذهبية - 2024',
          en: 'Kingdom Zajal Championship - Gold - 2024',
        ),
      ],
      qrData: 'PP:SA-2024-009900:107',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 108,
      ringNumber: 'FR-2024-778899',
      breed: localizedText(
        ar: 'فرنسي - خط De Rauw-Sablon',
        en: 'French - De Rauw-Sablon line',
      ),
      gender: PigeonGender.male,
      // hatchDate: DateTime(2024, 5, 1),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'البطولة الفرنسية 300 كم - المركز الأول - 2024',
          en: 'French Championship 300 km - first place - 2024',
        ),
        localizedText(
          ar: 'سباق أوروبي 500 كم - المركز الثاني - 2024',
          en: 'European 500 km race - second place - 2024',
        ),
        localizedText(
          ar: 'كأس الاتحاد الأوروبي - برونزية - 2024',
          en: 'European Cup - Bronze - 2024',
        ),
      ],
      qrData: 'PP:FR-2024-778899:108',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 109,
      ringNumber: 'NL23-1925764',
      breed: localizedText(
        ar: 'هولندي - خط Koopman',
        en: 'Dutch - Koopman line',
      ),
      gender: PigeonGender.female,
      // hatchDate: DateTime(2023, 5, 10),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق وطني 600 كم - المركز الأول - 2023',
          en: 'National race 600 km - first place - 2023',
        ),
        localizedText(
          ar: 'سرعة قياسية 110 كم/ساعة - 2023',
          en: 'Record speed of 110 km/h - 2023',
        ),
        localizedText(
          ar: 'بطولة هولندا - ذهبية - 2024',
          en: 'Dutch Championship - Gold - 2024',
        ),
        localizedText(
          ar: 'السباق الدولي الكبير 800 كم - المركز الثالث - 2024',
          en: 'Grand International Race 800 km - 3rd place - 2024',
        ),
      ],
      qrData: 'PP:NL23-1925764:109',
      thumbnailUrl: null,
    ),

    PigeonModel(
      id: 110,
      ringNumber: 'Egy-20-9378',
      breed: localizedText(
        ar: 'مصري - سلالة قديمة',
        en: 'Egyptian - ancient dynasty',
      ),
      gender: PigeonGender.male,
      // hatchDate: DateTime(2020, 6, 12),
      photoPaths: [],
      raceResults: [
        localizedText(
          ar: 'سباق الإسكندرية 200 كم - المركز الأول - 2021',
          en: 'Alexandria 200 km race - first place - 2021',
        ),
        localizedText(
          ar: 'كأس مصر للزاجل - فضية - 2022',
          en: 'Egypt Zajal Cup - Silver - 2022',
        ),
        localizedText(
          ar: 'سباق المتوسط 400 كم - المركز الرابع - 2023',
          en: 'Intermediate race 400 km - fourth place - 2023',
        ),
      ],
      qrData: 'PP:Egy-20-9378:110',
      thumbnailUrl: null,
    ),
  ];

  /// Find a pigeon by ring number
  static PigeonModel? byRingNumber(String ring) =>
      pigeons.where((p) => p.ringNumber == ring).firstOrNull;

  /// Males only
  static List<PigeonModel> get males =>
      pigeons.where((p) => p.gender == PigeonGender.male).toList();

  /// Females only
  static List<PigeonModel> get females =>
      pigeons.where((p) => p.gender == PigeonGender.female).toList();
}
