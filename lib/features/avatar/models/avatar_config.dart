
import 'dart:math';

import 'package:equatable/equatable.dart';

class AvatarConfig extends Equatable {
  final int version;
  final int seed;
  
  // Appearance IDs
  final String skinToneId;
  final String hairStyleId;
  final String hairColorId;
  final String faceStyleId;
  final String bodyStyleId;
  
  // Apron
  final String? apronId;
  final String apronColorId;
  final String apronAccentColorId;
  
  // Accessories
  final String? equippedAccessoryId;
  final String poseId;

  const AvatarConfig({
    this.version = 1,
    this.seed = 0,
    required this.skinToneId,
    required this.hairStyleId,
    required this.hairColorId,
    required this.faceStyleId,
    this.bodyStyleId = 'basic_1',
    this.apronId,
    this.apronColorId = 'blue_classic',
    this.apronAccentColorId = 'white',
    this.equippedAccessoryId,
    this.poseId = 'neutral',
  });

  // Factory for a playful default (non-normative)
  factory AvatarConfig.defaultPlayful() {
    return const AvatarConfig(
      skinToneId: 'skin_3', 
      hairStyleId: 'swoop',
      hairColorId: 'hair_brown',
      faceStyleId: 'smile',
      apronId: 'bib_classic',
    );
  }

  // Deterministic randomizer
  factory AvatarConfig.random({int? seed}) {
    final r = Random(seed ?? DateTime.now().millisecondsSinceEpoch);
    final s = seed ?? r.nextInt(100000);
    
    // Simplistic random selection from known "safe" basic lists
    // Real app would pull keys from Catalog, but for model dependency simplicity:
    const skins = ['skin_1', 'skin_2', 'skin_3', 'skin_4', 'skin_5', 'fantasy_blue', 'fantasy_green'];
    const hairs = ['swoop', 'bun', 'curls', 'short'];
    const hairColors = ['hair_black', 'hair_brown', 'hair_blonde', 'hair_red', 'hair_white', 'hair_pink', 'hair_blue'];
    const aprons = ['bib_classic', 'bib_pocket', null];
    const apronColors = ['blue_classic', 'red_classic', 'green_forest', 'yellow_sunny'];
    const accessories = ['whisk', 'rolling_pin', 'spoon', null];

    return AvatarConfig(
      seed: s,
      skinToneId: skins[r.nextInt(skins.length)],
      hairStyleId: hairs[r.nextInt(hairs.length)],
      hairColorId: hairColors[r.nextInt(hairColors.length)],
      faceStyleId: 'smile',
      apronId: aprons[r.nextInt(aprons.length)],
      apronColorId: apronColors[r.nextInt(apronColors.length)],
      equippedAccessoryId: accessories[r.nextInt(accessories.length)],
    );
  }

  AvatarConfig copyWith({
    String? skinToneId,
    String? hairStyleId,
    String? hairColorId,
    String? faceStyleId,
    String? apronId,
    String? apronColorId,
    String? equippedAccessoryId,
  }) {
    return AvatarConfig(
      version: version,
      seed: seed,
      skinToneId: skinToneId ?? this.skinToneId,
      hairStyleId: hairStyleId ?? this.hairStyleId,
      hairColorId: hairColorId ?? this.hairColorId,
      faceStyleId: faceStyleId ?? this.faceStyleId,
      bodyStyleId: bodyStyleId,
      apronId: apronId ?? this.apronId,
      apronColorId: apronColorId ?? this.apronColorId,
      apronAccentColorId: apronAccentColorId,
      equippedAccessoryId: equippedAccessoryId ?? this.equippedAccessoryId,
      poseId: poseId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'version': version,
      'seed': seed,
      'skinToneId': skinToneId,
      'hairStyleId': hairStyleId,
      'hairColorId': hairColorId,
      'faceStyleId': faceStyleId,
      'apronId': apronId,
      'apronColorId': apronColorId,
      'equippedAccessoryId': equippedAccessoryId,
    };
  }

  factory AvatarConfig.fromMap(Map<String, dynamic> map) {
    return AvatarConfig(
      version: map['version'] ?? 1,
      seed: map['seed'] ?? 0,
      skinToneId: map['skinToneId'] ?? 'skin_3',
      hairStyleId: map['hairStyleId'] ?? 'swoop',
      hairColorId: map['hairColorId'] ?? 'hair_brown',
      faceStyleId: map['faceStyleId'] ?? 'smile',
      apronId: map['apronId'],
      apronColorId: map['apronColorId'] ?? 'blue_classic',
      equippedAccessoryId: map['equippedAccessoryId'],
    );
  }
  
  @override
  List<Object?> get props => [
    version, seed, skinToneId, hairStyleId, hairColorId, faceStyleId, 
    apronId, apronColorId, equippedAccessoryId
  ];
}
