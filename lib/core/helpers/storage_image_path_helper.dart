import 'dart:math';

class StoragePathHelper {
  static String generateDirectoryCollector({
    required String routeRit,
    required String notaRoute,
  }) {
    final now = DateTime.now();

    final date =
        '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    return 'kolektorpulang/$date-$routeRit-$notaRoute';
  }

  // static String generateDirectoryByRole({required String role}) {
  //   final now = DateTime.now();

  //   final date =
  //       '${now.year}-'
  //       '${now.month.toString().padLeft(2, '0')}-'
  //       '${now.day.toString().padLeft(2, '0')}';

  //   return 'kolektorpulang/$date-$routeRit-$notaRoute';
  // }

  static String generateFileName() {
    final random = Random.secure();

    final id = List.generate(
      14,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();

    return '$id.webp';
  }
}
