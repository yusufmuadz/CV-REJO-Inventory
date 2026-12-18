class VersionEntity {
  final String? latestVersion;
  final String? previousVersion;

  const VersionEntity({this.latestVersion, this.previousVersion});

  factory VersionEntity.fromJson(Map<String, dynamic> json) {
    return VersionEntity(
      latestVersion: json['latest_version'] ?? '-',
      previousVersion: json['previous_version'] ?? '-',
    );
  }
}
