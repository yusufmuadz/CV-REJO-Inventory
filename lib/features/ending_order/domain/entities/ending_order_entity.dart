class EndingOrderEntity {
  final String? totalPoPendingCheck2;
  final String? totalPoPendingLoader;
  final List<dynamic>? list;

  const EndingOrderEntity({
    this.totalPoPendingCheck2,
    this.totalPoPendingLoader,
    this.list,
  });

  factory EndingOrderEntity.fromJson(Map<String, dynamic> json) {
    return EndingOrderEntity(
      totalPoPendingCheck2: json['totalPoPendingCheck2'],
      totalPoPendingLoader: json['totalPoPendingLoader'],
      list: [],
    );
  }
}
