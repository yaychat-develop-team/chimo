import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../models/server_client/user_realtion.pb.dart';

/// 关系类型展示。对齐 joyride `RelationExtension`（关系 UI 改版后的资源映射）。
extension RelationStyle on Relation {
  String get iconAsset => AppAssets.relationIcon(type);
  String get smallBgAsset => AppAssets.relationBgSmall(type);
  String get bigBgAsset => AppAssets.relationBgBig(type);

  bool get isHearties => type == 0;
  bool get isBeloved => type == 8;

  Color get textColor {
    switch (type) {
      case 0:
        return const Color(0xFFFF323D);
      case 1:
        return const Color(0xFFC28A00);
      case 2:
        return const Color(0xFF62A4FF);
      case 3:
        return const Color(0xFFFF2175);
      case 4:
        return const Color(0xFF02F1FA);
      case 5:
        return const Color(0xFF00C427);
      case 6:
        return const Color(0xFFFF7404);
      case 7:
        return const Color(0xFFFF323D);
      case 8:
        return const Color(0xFFA11EFF);
      case 9:
        return const Color(0xFFFF4EA8);
      default:
        return const Color(0xFFFF323D);
    }
  }

  List<Color> get gradientColors {
    switch (type) {
      case 0:
        return const [Color(0xFFFB375A), Color(0xFFFF8590)];
      case 1:
        return const [Color(0xFFFF9701), Color(0xFFFACB56)];
      case 2:
        return const [Color(0xFF0158F5), Color(0xFF82A9FA)];
      case 3:
        return const [Color(0xFFFA2A77), Color(0xFFFC98B8)];
      case 4:
        return const [Color(0xFF0DB7C0), Color(0xFF0BF2F9)];
      case 5:
        return const [Color(0xFF00C760), Color(0xFF51E596)];
      case 6:
        return const [Color(0xFFF46E00), Color(0xFFFBA553)];
      case 7:
        return const [Color(0xFFFB375A), Color(0xFFFF8590)];
      case 8:
        return const [Color(0xFF9934FF), Color(0xFFC59DFA)];
      case 9:
        return const [Color(0xFFFB59BB), Color(0xFFFB8CD7)];
      default:
        return const [Color(0xFFFB375A), Color(0xFFFF8590)];
    }
  }

  int get daysTogether {
    final ms = startTime.toInt();
    if (ms <= 0) return 0;
    final start = DateTime.fromMillisecondsSinceEpoch(ms < 100000000000 ? ms * 1000 : ms);
    return DateTime.now().difference(start).inDays;
  }
}
