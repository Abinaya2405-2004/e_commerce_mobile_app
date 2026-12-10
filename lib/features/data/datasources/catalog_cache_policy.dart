class CatalogCachePolicy {
  const CatalogCachePolicy({this.maxAge = const Duration(minutes: 15)});

  final Duration maxAge;

  bool isFresh(DateTime? savedAt, {DateTime? now}) {
    if (savedAt == null) return false;
    final age = (now ?? DateTime.now()).difference(savedAt);
    return age >= Duration.zero && age < maxAge;
  }
}
