/// One reviewed pedigree node submitted to
/// `PATCH /pedigrees/documents/{id}/review/`. `path` is the F/M position
/// ('' = subject, 'F' = father, 'M' = mother, 'FF' = father's father …).
/// Mirrors `PedigreeReviewedBirdNodeSerializer`.
class PedigreeReviewNode {
  final String path;
  final String? boxId;
  final String ringNumber;
  final String? ringCode;
  final String? ringColour;
  final String? name;
  final String? photo;
  final String? description;
  final String? recordDate;
  final String? birthday;
  final String? sex;
  final String? colour;
  final String? lifeStatus;
  final String? ownershipStatus;
  final String? activityStatus;
  final String? status;
  final String? approximatePrice;
  final String? salePrice;
  final String? buyerName;
  final String? buyerPhone;
  final String? pointName;
  final String? externalOwnerName;

  const PedigreeReviewNode({
    required this.path,
    required this.ringNumber,
    this.boxId,
    this.ringCode,
    this.ringColour,
    this.name,
    this.photo,
    this.description,
    this.recordDate,
    this.birthday,
    this.sex,
    this.colour,
    this.lifeStatus,
    this.ownershipStatus,
    this.activityStatus,
    this.status,
    this.approximatePrice,
    this.salePrice,
    this.buyerName,
    this.buyerPhone,
    this.pointName,
    this.externalOwnerName,
  });

  // Only non-null fields are sent (the serializer rejects unknown keys but
  // treats absent optional fields as unset).
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'path': path, 'ring_number': ringNumber};
    void put(String key, Object? value) {
      if (value != null) map[key] = value;
    }

    put('box_id', boxId);
    put('ring_code', ringCode);
    put('ring_colour', ringColour);
    put('name', name);
    put('photo', photo);
    put('description', description);
    put('record_date', recordDate);
    put('birthday', birthday);
    put('sex', sex);
    put('colour', colour);
    put('life_status', lifeStatus);
    put('ownership_status', ownershipStatus);
    put('activity_status', activityStatus);
    put('status', status);
    put('approximate_price', approximatePrice);
    put('sale_price', salePrice);
    put('buyer_name', buyerName);
    put('buyer_phone', buyerPhone);
    put('point_name', pointName);
    put('external_owner_name', externalOwnerName);
    return map;
  }

  PedigreeReviewNode copyWith({
    String? path,
    String? boxId,
    String? ringNumber,
    String? ringCode,
    String? ringColour,
    String? name,
    String? photo,
    String? description,
    String? recordDate,
    String? birthday,
    String? sex,
    String? colour,
    String? status,
    String? externalOwnerName,
  }) {
    return PedigreeReviewNode(
      path: path ?? this.path,
      boxId: boxId ?? this.boxId,
      ringNumber: ringNumber ?? this.ringNumber,
      ringCode: ringCode ?? this.ringCode,
      ringColour: ringColour ?? this.ringColour,
      name: name ?? this.name,
      photo: photo ?? this.photo,
      description: description ?? this.description,
      recordDate: recordDate ?? this.recordDate,
      birthday: birthday ?? this.birthday,
      sex: sex ?? this.sex,
      colour: colour ?? this.colour,
      lifeStatus: lifeStatus,
      ownershipStatus: ownershipStatus,
      activityStatus: activityStatus,
      status: status ?? this.status,
      externalOwnerName: externalOwnerName ?? this.externalOwnerName,
    );
  }
}
