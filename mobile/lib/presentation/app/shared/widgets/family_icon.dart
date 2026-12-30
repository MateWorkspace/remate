import 'package:flutter/material.dart';

/// Returns an icon that represents the protocol family.
///
/// Families without a meaningful icon fall back to a generic device icon.
IconData familyIconFor(String? familySlug) {
  final slug = familySlug?.trim().toLowerCase() ?? '';
  return switch (slug) {
    'surround_sound_system' => Icons.speaker_group_outlined,
    'av_receiver' => Icons.settings_input_hdmi,
    'air_conditioner' => Icons.ac_unit,
    'air_cooler' => Icons.air,
    'android_tv_box' => Icons.live_tv,
    'apple_remote' => Icons.tv,
    'blu_ray_player' => Icons.album,
    'cable_equipment' => Icons.cable,
    'cooker_hood' => Icons.kitchen,
    'dvd_player_television' => Icons.tv,
    'fan' || 'fan_driver' => Icons.air,
    'game_console' => Icons.sports_esports,
    'heat_pump' => Icons.ac_unit,
    'hob2_hood_cooktop_and_extractor_hood' => Icons.countertops,
    'interactive_wand' => Icons.auto_fix_high,
    'laser_tag_equipment' || 'laser_tag_phaser' => Icons.track_changes,
    'light' => Icons.lightbulb_outline,
    'motorized_mount' => Icons.open_with,
    'power_functions' => Icons.bolt,
    'projection_screen' => Icons.cast,
    'projector' => Icons.videocam_outlined,
    'robotic_toy' => Icons.smart_toy_outlined,
    'satellite_receiver' => Icons.satellite_alt,
    'set_top_box' => Icons.tv,
    'soundbar' => Icons.speaker,
    'television' => Icons.tv,
    'toilet' => Icons.wc,
    'wave_radio' => Icons.radio,
    _ => Icons.devices_other,
  };
}
