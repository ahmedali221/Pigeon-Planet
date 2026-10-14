import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../model/pedigree_certificate_template.dart';
import '../../model/pedigree_tree_model.dart';
import 'templates/pedigree_certificate_classic_frame.dart';
import 'templates/pedigree_certificate_detailed.dart';
import 'templates/pedigree_certificate_maroon_ledger.dart';
import 'templates/pedigree_certificate_modern_badge.dart';
import 'templates/pedigree_certificate_origin_ledger.dart';

/// Contact details shown in the certificate header. Loaded from the current
/// user's profile before the certificate is rendered.
class CertificateOwner {
  final String name;
  final String phone;
  final String country;
  final String address;
  final String? loftName;
  final String? email;
  // No separate WhatsApp number in the profile — it's the same phone number,
  // just sent under its own report parameter.
  final String? whatsapp;

  const CertificateOwner({
    required this.name,
    required this.phone,
    required this.country,
    required this.address,
    this.loftName,
    this.email,
    this.whatsapp,
  });

  bool get hasAny =>
      name.isNotEmpty ||
      phone.isNotEmpty ||
      country.isNotEmpty ||
      address.isNotEmpty ||
      loftName?.trim().isNotEmpty == true ||
      email?.trim().isNotEmpty == true ||
      whatsapp?.trim().isNotEmpty == true;
}

/// Print-only certificate, dispatching to whichever visual [template] the
/// user picked in the export flow. Every generation up to [maxGeneration] is
/// always rendered as a full column — slots with no saved bird still show
/// an empty card of the same design so the printed grid stays complete even
/// for a shallow tree.
///
/// Rendered directly (not via an offscreen capture) by the export preview
/// screen so the user sees exactly what will be saved/shared, including any
/// per-card title color customization in [titleColors] (keyed by
/// [PedigreeNode.position] — [detailed] only; the other templates have a
/// fixed color identity).
class PedigreeCertificate extends StatelessWidget {
  final PedigreeCertificateTemplate template;
  final PedigreeTree tree;
  final String treeKey;
  final CertificateOwner? owner;
  final Uint8List? birdImage;
  final Map<String, Color> titleColors;
  // How many generations back (0 = subject only) to render — chosen by the
  // user in the export sheet. Columns beyond the tree's actual data still
  // render, just with empty placeholder cards.
  final int maxGeneration;
  // When set, tapping any card's title header calls this with that card's
  // node position — the preview screen uses it to open the color picker
  // right on the card. Only honored by templates whose
  // [PedigreeCertificateTemplateX.supportsTitleColorCustomization] is true.
  final void Function(String position)? onTitleTap;
  final bool showEditHint;

  const PedigreeCertificate({
    super.key,
    required this.template,
    required this.tree,
    required this.treeKey,
    required this.owner,
    required this.birdImage,
    required this.titleColors,
    required this.maxGeneration,
    this.onTitleTap,
    this.showEditHint = false,
  });

  @override
  Widget build(BuildContext context) {
    return switch (template) {
      PedigreeCertificateTemplate.detailed => DetailedPedigreeCertificate(
        tree: tree,
        treeKey: treeKey,
        owner: owner,
        birdImage: birdImage,
        titleColors: titleColors,
        maxGeneration: maxGeneration,
        onTitleTap: onTitleTap,
        showEditHint: showEditHint,
      ),
      PedigreeCertificateTemplate.classicFrame =>
        ClassicFramePedigreeCertificate(
          tree: tree,
          treeKey: treeKey,
          owner: owner,
          birdImage: birdImage,
          maxGeneration: maxGeneration,
        ),
      PedigreeCertificateTemplate.modernBadge => ModernBadgePedigreeCertificate(
        tree: tree,
        treeKey: treeKey,
        owner: owner,
        birdImage: birdImage,
        maxGeneration: maxGeneration,
      ),
      PedigreeCertificateTemplate.maroonLedger =>
        MaroonLedgerPedigreeCertificate(
          tree: tree,
          treeKey: treeKey,
          owner: owner,
          maxGeneration: maxGeneration,
        ),
      PedigreeCertificateTemplate.originLedger =>
        OriginLedgerPedigreeCertificate(
          tree: tree,
          treeKey: treeKey,
          owner: owner,
          birdImage: birdImage,
          maxGeneration: maxGeneration,
        ),
    };
  }
}
