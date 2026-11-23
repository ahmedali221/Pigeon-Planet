/// DTO for the backend `PedigreeBird` — a private, profile-owned pedigree
/// record independent from `assets.Bird`. Mirrors
/// `apps/pedigrees/serializers.py:PedigreeBirdSerializer`.
class PedigreeBirdModel {
  final int id;
  final int? owner;
  final String? publicId;
  final String ringNumber;
  final String? normalizedRingNumber;
  final String ringCode; // country / federation code, e.g. EG, DE
  final String ringColour; // physical band colour, e.g. red, blue
  final String name;
  final String photo; // required Cloudinary photo URL
  final String description;
  final String notes;
  final String? recordDate; // ISO date (yyyy-MM-dd)
  final String? birthday; // ISO date (yyyy-MM-dd)
  final String sex; // male | female | unknown
  final String colour;
  final String lifeStatus; // alive | deceased | missing
  final String ownershipStatus; // owned | sold | gifted
  final String activityStatus; // active | inactive | in_loft_race | ...
  final String
  status; // ancestor | stock | flying | dead | lost | sold | active_olr | lost_olr
  final String? salePrice; // required when status == 'sold'
  final String? approximatePrice; // seller-stated estimated market value
  final String buyerName; // required when status == 'sold'
  final String buyerPhone; // required when status == 'sold'
  final String pointName; // required when status == 'active_olr' | 'lost_olr'
  final String externalOwnerName;
  final int? father;
  final int? mother;
  // Ancestors extracted from an AI/OCR pedigree scan, nested father/mother
  // recursively (`{ring_number, name, ..., father: {...}|null, mother:
  // {...}|null}`). Null for birds with no scanned ancestor data (e.g. birds
  // built via the manual tree editor, which link real ancestor birds via
  // [father]/[mother] instead). See `PedigreeReviewedBirdService` (backend).
  final Map<String, dynamic>? ancestorTree;
  final DateTime? created;
  final DateTime? modified;

  const PedigreeBirdModel({
    required this.id,
    this.owner,
    this.publicId,
    required this.ringNumber,
    this.normalizedRingNumber,
    this.ringCode = '',
    this.ringColour = '',
    this.name = '',
    this.photo = '',
    this.description = '',
    this.notes = '',
    this.recordDate,
    this.birthday,
    this.sex = 'unknown',
    this.colour = 'unknown',
    this.lifeStatus = 'alive',
    this.ownershipStatus = 'owned',
    this.activityStatus = 'active',
    this.status = '',
    this.salePrice,
    this.approximatePrice,
    this.buyerName = '',
    this.buyerPhone = '',
    this.pointName = '',
    this.externalOwnerName = '',
    this.father,
    this.mother,
    this.ancestorTree,
    this.created,
    this.modified,
  });

  factory PedigreeBirdModel.fromJson(Map<String, dynamic> json) {
    return PedigreeBirdModel(
      id: json['id'] as int,
      owner: json['owner'] as int?,
      publicId: json['public_id'] as String?,
      ringNumber: json['ring_number'] as String? ?? '',
      normalizedRingNumber: json['normalized_ring_number'] as String?,
      ringCode: json['ring_code'] as String? ?? '',
      ringColour: json['ring_colour'] as String? ?? '',
      name: json['name'] as String? ?? '',
      photo: json['photo'] as String? ?? '',
      description: json['description'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      recordDate: json['record_date'] as String?,
      birthday: json['birthday'] as String?,
      sex: json['sex'] as String? ?? 'unknown',
      colour: json['colour'] as String? ?? 'unknown',
      lifeStatus: json['life_status'] as String? ?? 'alive',
      ownershipStatus: json['ownership_status'] as String? ?? 'owned',
      activityStatus: json['activity_status'] as String? ?? 'active',
      status: json['status'] as String? ?? '',
      salePrice: json['sale_price'] as String?,
      approximatePrice: json['approximate_price'] as String?,
      buyerName: json['buyer_name'] as String? ?? '',
      buyerPhone: json['buyer_phone'] as String? ?? '',
      pointName: json['point_name'] as String? ?? '',
      externalOwnerName: json['external_owner_name'] as String? ?? '',
      father: json['father'] as int?,
      mother: json['mother'] as int?,
      ancestorTree: json['ancestor_tree'] as Map<String, dynamic>?,
      created: json['created'] != null
          ? DateTime.tryParse(json['created'] as String)
          : null,
      modified: json['modified'] != null
          ? DateTime.tryParse(json['modified'] as String)
          : null,
    );
  }

  /// Writable fields only (owner/public_id/normalized/timestamps are read-only).
  /// `null` father/mother are sent so parents can be cleared.
  Map<String, dynamic> toWriteJson() => {
    'ring_number': ringNumber,
    'ring_code': ringCode,
    'ring_colour': ringColour,
    'name': name,
    if (photo.isNotEmpty) 'photo': photo,
    'description': description,
    'notes': notes,
    'record_date': recordDate,
    'birthday': birthday,
    'sex': sex,
    'colour': colour,
    'life_status': lifeStatus,
    'ownership_status': ownershipStatus,
    'activity_status': activityStatus,
    'status': status,
    'sale_price': status == 'sold' ? salePrice : null,
    'approximate_price': approximatePrice,
    'buyer_name': status == 'sold' ? buyerName : '',
    'buyer_phone': status == 'sold' ? buyerPhone : '',
    'point_name': status == 'active_olr' || status == 'lost_olr'
        ? pointName
        : '',
    'external_owner_name': externalOwnerName,
    'father': father,
    'mother': mother,
  };

  PedigreeBirdModel copyWith({
    String? ringNumber,
    String? ringCode,
    String? ringColour,
    String? name,
    String? photo,
    String? description,
    String? notes,
    String? recordDate,
    String? birthday,
    String? sex,
    String? colour,
    String? lifeStatus,
    String? ownershipStatus,
    String? activityStatus,
    String? status,
    String? salePrice,
    String? approximatePrice,
    String? buyerName,
    String? buyerPhone,
    String? pointName,
    String? externalOwnerName,
    int? father,
    int? mother,
    bool clearFather = false,
    bool clearMother = false,
  }) {
    return PedigreeBirdModel(
      id: id,
      owner: owner,
      publicId: publicId,
      ringNumber: ringNumber ?? this.ringNumber,
      normalizedRingNumber: normalizedRingNumber,
      ringCode: ringCode ?? this.ringCode,
      ringColour: ringColour ?? this.ringColour,
      name: name ?? this.name,
      photo: photo ?? this.photo,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      recordDate: recordDate ?? this.recordDate,
      birthday: birthday ?? this.birthday,
      sex: sex ?? this.sex,
      colour: colour ?? this.colour,
      lifeStatus: lifeStatus ?? this.lifeStatus,
      ownershipStatus: ownershipStatus ?? this.ownershipStatus,
      activityStatus: activityStatus ?? this.activityStatus,
      status: status ?? this.status,
      salePrice: salePrice ?? this.salePrice,
      approximatePrice: approximatePrice ?? this.approximatePrice,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      pointName: pointName ?? this.pointName,
      externalOwnerName: externalOwnerName ?? this.externalOwnerName,
      father: clearFather ? null : father ?? this.father,
      mother: clearMother ? null : mother ?? this.mother,
      ancestorTree: ancestorTree,
      created: created,
      modified: modified,
    );
  }
}
