import 'package:flutter/material.dart';

/// Shared color/emoji mapping for the loyalty prize shapes — used by both
/// the Lucky Wheel spin result and the welcome-prize reveal, which grant
/// the exact same `prize_type` values (see backend `LuckyWheelPrizeType`).
Color prizeColorFor(String prizeType) => switch (prizeType) {
  'pp_coins' => const Color(0xFFF59E0B),
  'discount_offer' => const Color(0xFFEC4899),
  'cashback_offer' => const Color(0xFF14B8A6),
  'badge' => const Color(0xFF8B5CF6),
  'free_pedigree_upload' => const Color(0xFF0EA5E9),
  'free_pedigree_scan' => const Color(0xFF14B8A6),
  'no_prize' => const Color(0xFF22C55E),
  _ => const Color(0xFF6366F1),
};

String prizeEmojiFor(String prizeType) => switch (prizeType) {
  'pp_coins' => '🌕',
  'discount_offer' => '✂️',
  'cashback_offer' => '💰',
  'badge' => '🏅',
  'free_pedigree_upload' => '📜',
  'free_pedigree_scan' => '📷',
  'no_prize' => '🍀',
  _ => '🎁',
};
