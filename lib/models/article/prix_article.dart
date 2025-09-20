class ArticleBoutique {
  String? id;
  String? article_id;
  String? boutique_id;
  double? price_buy;
  double? price_seller;
  int? synchronise;

  ArticleBoutique(
      {required this.id,
      required this.article_id,
      required this.boutique_id,
      required this.price_buy,
      required this.price_seller,
      required this.synchronise});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'article_id': article_id,
      'boutique_id': boutique_id,
      'price_buy': price_buy,
      'price_seller': price_seller,
      'synchronise': synchronise
    };
  }
}
