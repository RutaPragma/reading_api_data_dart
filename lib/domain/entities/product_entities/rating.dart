class Rating {
  Rating({required this.rate, required this.count});
  double rate;
  int count;

  @override
  String toString() {
    super.toString();
    return '''

    {
      "rate": $rate,
      "count": $count
    }''';
  }

  static Map<String, dynamic> toMap(Rating? rating) {
    return {'rate': rating?.rate, 'count': rating?.count};
  }
}
