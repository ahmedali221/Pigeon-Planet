import '../view/widgets/pedigree_certificate.dart' show CertificateOwner;

/// Shared provider-payload shaping for both the template picker's per-row
/// preview calls and the final certificate generate call, so the two stay
/// in sync.
Map<String, dynamic>? pedigreeOwnerPayload(CertificateOwner? owner) {
  if (owner == null) return null;
  return {
    if (owner.name.isNotEmpty) 'name': owner.name,
    if (owner.loftName?.isNotEmpty ?? false) 'loft_name': owner.loftName,
    if (owner.phone.isNotEmpty) 'phone': owner.phone,
    if (owner.email?.isNotEmpty ?? false) 'email': owner.email,
    if (owner.whatsapp?.isNotEmpty ?? false) 'whatsapp': owner.whatsapp,
  };
}

Map<String, dynamic>? pedigreeCustomizationPayload(String? birdImageUrl) {
  if (birdImageUrl == null || birdImageUrl.isEmpty) return null;
  return {'bird_image': birdImageUrl};
}
