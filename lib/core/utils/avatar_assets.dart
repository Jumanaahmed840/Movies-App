abstract final class AvatarAssets {
  static const List<String> all = [
    'assets/avatar_1.png',
    'assets/avatar_2.png',
    'assets/avatar_3.png',
    'assets/avatar_4.png',
    'assets/avatar_5.png',
    'assets/avatar_6.png',
    'assets/avatar_7.png',
    'assets/avatar_8.png',
    'assets/avatar_9.png',
  ];

  static String pathFor(int index) {
    final safeIndex = index.clamp(0, all.length - 1);
    return all[safeIndex];
  }
}
