import '../../model/auction_bird_model.dart';
import '../../model/auction_item_model.dart';
import '../../model/auction_model.dart';
import '../../model/bid_model.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Typed demo data for the Auctions feature.
/// Use this instead of raw maps wherever AuctionModel / AuctionItemModel is needed.
class AuctionsDemoData {
  AuctionsDemoData._();

  // ── Birds ──────────────────────────────────────────────────────────────────

  static AuctionBirdModel get _bird1 => AuctionBirdModel(
    id: 101,
    name: localizedText(ar: 'الصاعقة الزرقاء', en: 'Blue Thunderbolt'),
    ringNumber: 'BE22-5048321',
    gender: 'male',
    colour: localizedText(ar: 'أزرق رمادي', en: 'Blue grey'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  static AuctionBirdModel get _bird2 => AuctionBirdModel(
    id: 102,
    name: localizedText(ar: 'نجم الشمال', en: 'North Star'),
    ringNumber: 'NL23-7712345',
    gender: 'female',
    colour: localizedText(ar: 'أبيض فضي', en: 'Silver white'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  static AuctionBirdModel get _bird3 => AuctionBirdModel(
    id: 103,
    name: localizedText(ar: 'ملك الصحراء', en: 'King of the desert'),
    ringNumber: 'EG-2024-005678',
    gender: 'male',
    colour: localizedText(ar: 'بني ذهبي', en: 'Golden brown'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  static AuctionBirdModel get _bird4 => AuctionBirdModel(
    id: 104,
    name: localizedText(ar: 'برق الغرب', en: 'West lightning'),
    ringNumber: 'EG-2024-001234',
    gender: 'male',
    colour: localizedText(ar: 'رمادي داكن', en: 'taupe'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  static AuctionBirdModel get _bird5 => AuctionBirdModel(
    id: 105,
    name: localizedText(ar: 'أميرة الريح', en: 'Princess of the Wind'),
    ringNumber: 'NL-2023-887744',
    gender: 'female',
    colour: localizedText(ar: 'أبيض ناصع', en: 'Bright white'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  static AuctionBirdModel get _bird6 => AuctionBirdModel(
    id: 106,
    name: localizedText(ar: 'فارس الأطلس', en: 'Knight of the Atlas'),
    ringNumber: 'BE-2024-112233',
    gender: 'male',
    colour: localizedText(ar: 'أزرق داكن', en: 'Dark blue'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  static AuctionBirdModel get _bird7 => AuctionBirdModel(
    id: 107,
    name: localizedText(ar: 'درة الشرق', en: 'Durrat Al Sharq'),
    ringNumber: 'SA-2024-009900',
    gender: 'female',
    colour: localizedText(ar: 'بني فاتح', en: 'Light brown'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  static AuctionBirdModel get _bird8 => AuctionBirdModel(
    id: 108,
    name: localizedText(ar: 'سيف الريح', en: 'Wind sword'),
    ringNumber: 'FR-2024-778899',
    gender: 'male',
    colour: localizedText(ar: 'أزرق فيروزي', en: 'Turquoise blue'),
    breed: '',
    notes: '',
    mediaUrls: [],
  );

  // ── Bids ───────────────────────────────────────────────────────────────────

  static final _now = DateTime.now();

  static String _currencyForAuction(int auctionId) => switch (auctionId) {
    1 => 'EUR',
    2 => 'EGP',
    3 => 'SAR',
    4 => 'AED',
    5 => 'KWD',
    6 => 'QAR',
    7 => 'EUR',
    _ => throw ArgumentError.value(auctionId, 'auctionId'),
  };

  static List<BidModel> _bidsFor(
    int itemId,
    List<(int, String, double)> entries,
  ) => entries.asMap().entries.map((e) {
    final idx = e.key;
    final (bidder, username, amount) = e.value;
    final isWinning = idx == entries.length - 1;
    return BidModel(
      id: itemId * 100 + idx,
      bidder: bidder,
      bidderUsername: username,
      amount: amount,
      currency: _currencyForAuction(itemId ~/ 10),
      created: _now.subtract(Duration(minutes: (entries.length - idx) * 15)),
      isWinningBid: isWinning,
    );
  }).toList();

  // ── Auction Items ──────────────────────────────────────────────────────────

  static AuctionItemModel _item(
    int id,
    int auctionId,
    String auctionTitle,
    AuctionBirdModel bird,
    double startingPrice,
    double currentPrice,
    String? highestBidder,
    List<(int, String, double)> bids, {
    bool isActive = true,
  }) => AuctionItemModel(
    id: id,
    auctionId: auctionId,
    auctionTitle: auctionTitle,
    status: isActive ? 'active' : 'ended',
    startingPrice: startingPrice,
    currentPrice: currentPrice,
    currency: _currencyForAuction(auctionId),
    currentHighestBidder: highestBidder,
    isActive: isActive,
    bird: bird,
    bids: _bidsFor(id, bids),
  );

  // ── Auctions ───────────────────────────────────────────────────────────────

  static List<AuctionModel> get auctions => [
    // 1 — Single active auction, Belgian champion line
    AuctionModel(
      id: 1,
      currency: _currencyForAuction(1),
      title: localizedText(
        ar: 'مزاد الصاعقة الزرقاء - خط Gaby Vandenabeele',
        en: 'Blue Thunderbolt Auction - Gaby Vandenabeele Line',
      ),
      description:
          localizedText(
            ar: 'طائر نادر من أصول بلجيكية أصيلة. من خط Gaby Vandenabeele الأسطوري. ',
            en: 'A rare bird of pure Belgian origin. From the legendary Gaby Vandenabeele line.',
          ) +
          localizedText(
            ar: 'حقق المركز الثالث في سباق 500 كم الوطني 2023. ',
            en: 'He achieved third place in the 2023 National 500 km race.',
          ) +
          localizedText(
            ar: 'شهادات نسب موثقة كاملة ومعتمدة دولياً.',
            en: 'Completely notarized and internationally accredited lineage certificates.',
          ),
      auctionType: 'single',
      auctionTypeDisplay: localizedText(ar: 'مزاد مفرد', en: 'Single auction'),
      status: 'active',
      statusDisplay: localizedText(ar: 'نشط', en: 'active'),
      sellerNickname: localizedText(
        ar: 'مزرعة الأبطال الأوروبية',
        en: 'European Champion Farm',
      ),
      startTime: _now.subtract(const Duration(hours: 6)),
      endTime: _now.add(const Duration(hours: 18)),
      timeRemaining: 18 * 3600,
      isActive: true,
      isEnded: false,
      minBidIncrement: 250,
      itemCount: 1,
      items: [
        _item(
          11,
          1,
          localizedText(
            ar: 'مزاد الصاعقة الزرقاء - خط Gaby Vandenabeele',
            en: 'Blue Thunderbolt Auction - Gaby Vandenabeele Line',
          ),
          _bird1,
          8000,
          12750,
          localizedText(ar: 'خالد_الحربي', en: 'Khaled_Al-Harbi'),
          [
            (201, localizedText(ar: 'أحمد_الفارس', en: 'Ahmed_Al-Fares'), 8000),
            (
              202,
              localizedText(ar: 'سعود_العتيبي', en: 'Saud_Al-Otaibi'),
              9500,
            ),
            (
              203,
              localizedText(ar: 'محمد_الكريم', en: 'Muhammad_Alkarim'),
              11000,
            ),
            (
              201,
              localizedText(ar: 'أحمد_الفارس', en: 'Ahmed_Al-Fares'),
              12000,
            ),
            (
              204,
              localizedText(ar: 'خالد_الحربي', en: 'Khaled_Al-Harbi'),
              12750,
            ),
          ],
        ),
      ],
    ),

    // 2 — Single active, Dutch champion female
    AuctionModel(
      id: 2,
      currency: _currencyForAuction(2),
      title: localizedText(
        ar: 'مزاد نجم الشمال - سلالة Van Loon الهولندية',
        en: 'North Star Auction - Dutch Van Loon Breed',
      ),
      description:
          localizedText(
            ar: 'أنثى بطولية من خط Van Loon الهولندي الأصيل. ',
            en: 'A heroic female from the purebred Dutch Van Loon line.',
          ) +
          localizedText(
            ar: 'تسعة سباقات دولية في سجلها، منها الميدالية الذهبية في البطولة الهولندية 2022. ',
            en: 'Nine international races to her record, including a gold medal at the 2022 Dutch Championships.',
          ) +
          localizedText(
            ar: 'مثالية لتحسين الخطوط الجينية.',
            en: 'Ideal for improving genetic lines.',
          ),
      auctionType: 'single',
      auctionTypeDisplay: localizedText(ar: 'مزاد مفرد', en: 'Single auction'),
      status: 'active',
      statusDisplay: localizedText(ar: 'نشط', en: 'active'),
      sellerNickname: localizedText(
        ar: 'مزرعة النجوم الهولندية',
        en: 'Dutch Star Farm',
      ),
      startTime: _now.subtract(const Duration(hours: 3)),
      endTime: _now.add(const Duration(hours: 44, minutes: 55)),
      timeRemaining: 44 * 3600 + 55 * 60,
      isActive: true,
      isEnded: false,
      minBidIncrement: 500,
      itemCount: 1,
      items: [
        _item(
          21,
          2,
          localizedText(
            ar: 'مزاد نجم الشمال - سلالة Van Loon الهولندية',
            en: 'North Star Auction - Dutch Van Loon Breed',
          ),
          _bird2,
          5000,
          9500,
          localizedText(ar: 'فهد_المطيري', en: 'Fahd_Al-Mutairi'),
          [
            (205, localizedText(ar: 'نواف_السلطان', en: 'Nawaf_Sultan'), 5000),
            (
              206,
              localizedText(ar: 'يوسف_البكري', en: 'Youssef_Al-Bakry'),
              7000,
            ),
            (
              207,
              localizedText(ar: 'فهد_المطيري', en: 'Fahd_Al-Mutairi'),
              9500,
            ),
          ],
        ),
      ],
    ),

    // 3 — Multi-item auction (Egyptian male + pair)
    AuctionModel(
      id: 3,
      currency: _currencyForAuction(3),
      title: localizedText(
        ar: 'مزاد متعدد - أبطال مصر 2024',
        en: 'Multi Auction - Egypt Champions 2024',
      ),
      description:
          localizedText(
            ar: 'مزاد حصري يضم أفضل الطيور المصرية لهذا العام. ',
            en: 'An exclusive auction featuring the best Egyptian birds of the year.',
          ) +
          localizedText(
            ar: 'ثلاثة طيور بشهادات موثقة من اتحاد الهواة المصري. ',
            en: 'Three birds with certificates authenticated by the Egyptian Amateur Union.',
          ) +
          localizedText(
            ar: 'فرصة نادرة للحصول على سلالات بطولية مصرية أصيلة.',
            en: 'A rare opportunity to acquire purebred Egyptian hero breeds.',
          ),
      auctionType: 'multi',
      auctionTypeDisplay: localizedText(
        ar: 'مزاد متعدد',
        en: 'Multiple auction',
      ),
      status: 'active',
      statusDisplay: localizedText(ar: 'نشط', en: 'active'),
      sellerNickname: localizedText(
        ar: 'نادي الزاجل المصري',
        en: 'Egyptian Zajel Club',
      ),
      startTime: _now.subtract(const Duration(hours: 12)),
      endTime: _now.add(const Duration(days: 2)),
      timeRemaining: 2 * 86400,
      isActive: true,
      isEnded: false,
      minBidIncrement: 200,
      itemCount: 2,
      items: [
        _item(
          31,
          3,
          localizedText(
            ar: 'مزاد متعدد - أبطال مصر 2024',
            en: 'Multi Auction - Egypt Champions 2024',
          ),
          _bird3,
          3000,
          7800,
          localizedText(ar: 'عمر_الشافعي', en: 'Omar_Al-Shafi’i'),
          [
            (
              208,
              localizedText(ar: 'طارق_النجار', en: 'Tariq_Al-Najjar'),
              3000,
            ),
            (209, localizedText(ar: 'علي_السيد', en: 'Ali_Sayed'), 5500),
            (
              208,
              localizedText(ar: 'طارق_النجار', en: 'Tariq_Al-Najjar'),
              7000,
            ),
            (
              210,
              localizedText(ar: 'عمر_الشافعي', en: 'Omar_Al-Shafi’i'),
              7800,
            ),
          ],
        ),
        _item(
          32,
          3,
          localizedText(
            ar: 'مزاد متعدد - أبطال مصر 2024',
            en: 'Multi Auction - Egypt Champions 2024',
          ),
          _bird4,
          2500,
          4600,
          localizedText(ar: 'رامي_عبدالله', en: 'Rami_Abdullah'),
          [
            (211, localizedText(ar: 'رامي_عبدالله', en: 'Rami_Abdullah'), 2500),
            (212, localizedText(ar: 'كريم_الأمين', en: 'Karim_Al-Amin'), 3800),
            (211, localizedText(ar: 'رامي_عبدالله', en: 'Rami_Abdullah'), 4600),
          ],
        ),
      ],
    ),

    // 4 — Breeding pair auction
    AuctionModel(
      id: 4,
      currency: _currencyForAuction(4),
      title: localizedText(
        ar: 'زوج تربية - خط Vandenabeele البلجيكي الأصيل',
        en: 'Breeding pair - purebred Belgian Vandenabeele line',
      ),
      description:
          localizedText(
            ar: 'زوج تربية نادر من أصول Vandenabeele البلجيكية. ',
            en: 'A rare breeding pair of Belgian Vandenabeele pedigree.',
          ) +
          localizedText(
            ar: 'الذكر حائز بطولة 2023، والأنثى من خط إنتاج قياسي. ',
            en: 'The male is a 2023 champion, and the female is from a record production line.',
          ) +
          localizedText(
            ar: 'ضمان صحي سنة كاملة مع شهادات DNA موثقة.',
            en: 'A full year health guarantee with authenticated DNA certificates.',
          ),
      auctionType: 'pair',
      auctionTypeDisplay: localizedText(ar: 'زوج تربية', en: 'Breeding pair'),
      status: 'active',
      statusDisplay: localizedText(ar: 'نشط', en: 'active'),
      sellerNickname: localizedText(
        ar: 'بيت الحمام الذهبي',
        en: 'Golden pigeon house',
      ),
      startTime: _now.subtract(const Duration(days: 1)),
      endTime: _now.add(const Duration(days: 1, hours: 23)),
      timeRemaining: 1 * 86400 + 23 * 3600,
      isActive: true,
      isEnded: false,
      minBidIncrement: 1000,
      itemCount: 2,
      items: [
        _item(
          41,
          4,
          localizedText(
            ar: 'زوج تربية - خط Vandenabeele البلجيكي الأصيل',
            en: 'Breeding pair - purebred Belgian Vandenabeele line',
          ),
          _bird5,
          15000,
          42000,
          localizedText(ar: 'بندر_القحطاني', en: 'Bandar_Al-Qahtani'),
          [
            (
              213,
              localizedText(ar: 'سلطان_العمري', en: 'Sultan_Al-Omari'),
              15000,
            ),
            (
              214,
              localizedText(ar: 'بدر_الزهراني', en: 'Badr_Al-Zahrani'),
              25000,
            ),
            (
              215,
              localizedText(ar: 'بندر_القحطاني', en: 'Bandar_Al-Qahtani'),
              35000,
            ),
            (
              213,
              localizedText(ar: 'سلطان_العمري', en: 'Sultan_Al-Omari'),
              38000,
            ),
            (
              215,
              localizedText(ar: 'بندر_القحطاني', en: 'Bandar_Al-Qahtani'),
              42000,
            ),
          ],
        ),
        _item(
          42,
          4,
          localizedText(
            ar: 'زوج تربية - خط Vandenabeele البلجيكي الأصيل',
            en: 'Breeding pair - purebred Belgian Vandenabeele line',
          ),
          _bird6,
          18000,
          30000,
          localizedText(ar: 'سلطان_العمري', en: 'Sultan_Al-Omari'),
          [
            (
              216,
              localizedText(ar: 'عادل_الرشيد', en: 'Adel_Al-Rasheed'),
              18000,
            ),
            (
              213,
              localizedText(ar: 'سلطان_العمري', en: 'Sultan_Al-Omari'),
              24000,
            ),
            (
              216,
              localizedText(ar: 'عادل_الرشيد', en: 'Adel_Al-Rasheed'),
              28000,
            ),
            (
              213,
              localizedText(ar: 'سلطان_العمري', en: 'Sultan_Al-Omari'),
              30000,
            ),
          ],
        ),
      ],
    ),

    // 5 — Racing single (Saudi)
    AuctionModel(
      id: 5,
      currency: _currencyForAuction(5),
      title: localizedText(
        ar: 'مزاد سباقات - درة الشرق السعودية',
        en: 'Racing Auction - Durrat Al Sharq Saudi Arabia',
      ),
      description:
          localizedText(
            ar: 'طائر سباقات نخبة من سلالة سعودية-بلجيكية مهجنة. ',
            en: 'An elite racing bird of a hybrid Saudi-Belgian breed.',
          ) +
          localizedText(
            ar: 'سرعة قياسية 108 كم/ساعة في مسافة 300 كم. ',
            en: 'Record speed of 108 km/h over a distance of 300 km.',
          ) +
          localizedText(
            ar: 'مسجل في الاتحاد السعودي لهواة تربية الحمام.',
            en: 'Registered in the Saudi Federation of Pigeon Breeders.',
          ),
      auctionType: 'racing',
      auctionTypeDisplay: localizedText(ar: 'سباق', en: 'race'),
      status: 'active',
      statusDisplay: localizedText(ar: 'نشط', en: 'active'),
      sellerNickname: localizedText(
        ar: 'نادي الزاجل السعودي',
        en: 'Saudi Al-Zajel Club',
      ),
      startTime: _now.subtract(const Duration(hours: 8)),
      endTime: _now.add(const Duration(hours: 2, minutes: 55)),
      timeRemaining: 2 * 3600 + 55 * 60,
      isActive: true,
      isEnded: false,
      minBidIncrement: 150,
      itemCount: 1,
      items: [
        _item(
          51,
          5,
          localizedText(
            ar: 'مزاد سباقات - درة الشرق السعودية',
            en: 'Racing Auction - Durrat Al Sharq Saudi Arabia',
          ),
          _bird7,
          2000,
          5500,
          localizedText(ar: 'حسين_الدوسري', en: 'Hussein_Al-Dosari'),
          [
            (
              217,
              localizedText(ar: 'حسين_الدوسري', en: 'Hussein_Al-Dosari'),
              2000,
            ),
            (218, localizedText(ar: 'ماجد_السيف', en: 'Majid_AlSaif'), 3200),
            (
              217,
              localizedText(ar: 'حسين_الدوسري', en: 'Hussein_Al-Dosari'),
              4500,
            ),
            (
              219,
              localizedText(ar: 'وليد_الغامدي', en: 'Walid_Al-Ghamdi'),
              5000,
            ),
            (
              217,
              localizedText(ar: 'حسين_الدوسري', en: 'Hussein_Al-Dosari'),
              5500,
            ),
          ],
        ),
      ],
    ),

    // 6 — High-value French import, few bids
    AuctionModel(
      id: 6,
      currency: _currencyForAuction(6),
      title: localizedText(
        ar: 'مزاد حصري - سيف الريح الفرنسي المستورد',
        en: 'Exclusive Auction - Imported French Wind Sword',
      ),
      description:
          localizedText(
            ar: 'طائر نادر مستورد من فرنسا بشهادة الاتحاد الفرنسي للزاجل. ',
            en: 'A rare bird imported from France with a certificate from the French Homing Federation.',
          ) +
          localizedText(
            ar: 'خط دم De Rauw-Sablon الأصيل. سجل 5 انتصارات دولية في 2023-2024. ',
            en: 'Purebred De Rauw-Sablon bloodline. Record 5 international victories in 2023-2024.',
          ) +
          localizedText(
            ar: 'مناسب لمحبي النخبة والجودة الأوروبية.',
            en: 'Suitable for lovers of elite and European quality.',
          ),
      auctionType: 'single',
      auctionTypeDisplay: localizedText(ar: 'مزاد مفرد', en: 'Single auction'),
      status: 'active',
      statusDisplay: localizedText(ar: 'نشط', en: 'active'),
      sellerNickname: localizedText(
        ar: 'الاتحاد الفرنسي للزاجل',
        en: 'French Racing Pigeon Federation',
      ),
      startTime: _now.subtract(const Duration(hours: 1)),
      endTime: _now.add(const Duration(hours: 6, minutes: 50)),
      timeRemaining: 6 * 3600 + 50 * 60,
      isActive: true,
      isEnded: false,
      minBidIncrement: 500,
      itemCount: 1,
      items: [
        _item(
          61,
          6,
          localizedText(
            ar: 'مزاد حصري - سيف الريح الفرنسي المستورد',
            en: 'Exclusive Auction - Imported French Wind Sword',
          ),
          _bird8,
          10000,
          14000,
          localizedText(ar: 'نبيل_حسن', en: 'Nabil_Hassan'),
          [
            (220, localizedText(ar: 'نبيل_حسن', en: 'Nabil_Hassan'), 10000),
            (
              221,
              localizedText(ar: 'جاسم_الكواري', en: 'Jassim_Al-Kuwari'),
              12500,
            ),
            (220, localizedText(ar: 'نبيل_حسن', en: 'Nabil_Hassan'), 14000),
          ],
        ),
      ],
    ),

    // 7 — Ended auction (for history/ended tab)
    AuctionModel(
      id: 7,
      currency: _currencyForAuction(7),
      title: localizedText(
        ar: 'مزاد منتهي - ملكة السباقات NL23-1925764',
        en: 'Auction Ended - Racing Queen NL23-1925764',
      ),
      description: localizedText(
        ar: 'مزاد انتهى بنجاح. بطلة وطنية بسرعة قياسية 110 كم/ساعة.',
        en: 'Auction ended successfully. National champion with a record speed of 110 km/h.',
      ),
      auctionType: 'single',
      auctionTypeDisplay: localizedText(ar: 'مزاد مفرد', en: 'Single auction'),
      status: 'ended',
      statusDisplay: localizedText(ar: 'منتهي', en: 'finished'),
      sellerNickname: localizedText(
        ar: 'عزيزة النسور الذهبية',
        en: 'Dear Golden Eagles',
      ),
      startTime: _now.subtract(const Duration(days: 3)),
      endTime: _now.subtract(const Duration(hours: 2)),
      timeRemaining: 0,
      isActive: false,
      isEnded: true,
      minBidIncrement: 300,
      itemCount: 1,
      items: [
        _item(
          71,
          7,
          localizedText(
            ar: 'مزاد منتهي - ملكة السباقات NL23-1925764',
            en: 'Auction Ended - Racing Queen NL23-1925764',
          ),
          AuctionBirdModel(
            id: 109,
            name: localizedText(ar: 'ملكة السباقات', en: 'Queen of racing'),
            ringNumber: 'NL23-1925764',
            gender: 'female',
            colour: localizedText(ar: 'أبيض أزرق', en: 'white blue'),
            breed: '',
            notes: '',
            mediaUrls: [],
          ),
          5000,
          9800,
          localizedText(ar: 'أحمد_الفارس', en: 'Ahmed_Al-Fares'),
          [
            (
              222,
              localizedText(ar: 'خالد_الحربي', en: 'Khaled_Al-Harbi'),
              5000,
            ),
            (223, localizedText(ar: 'نواف_السلطان', en: 'Nawaf_Sultan'), 7000),
            (
              222,
              localizedText(ar: 'خالد_الحربي', en: 'Khaled_Al-Harbi'),
              8500,
            ),
            (201, localizedText(ar: 'أحمد_الفارس', en: 'Ahmed_Al-Fares'), 9800),
          ],
          isActive: false,
        ),
      ],
    ),
  ];

  /// Active auctions only
  static List<AuctionModel> get activeAuctions =>
      auctions.where((a) => a.isActive).toList();

  /// Ended auctions only
  static List<AuctionModel> get endedAuctions =>
      auctions.where((a) => a.isEnded).toList();
}
