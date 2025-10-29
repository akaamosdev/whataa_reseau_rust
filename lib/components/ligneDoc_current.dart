class LigneDocCu {
  String? articleId;
  String? article;
  String? code;
  String? codeBar;
  String? unite;
  double? qty;
  double? priceBuy;
  double? priceSeller;
  double? tauxRemise;
  double? montantRemise;
  double? total;
  int? isStock;
  double? stockDispo;
  int? changePrice; //1 si le prix a changé

  LigneDocCu({
    this.articleId,
    this.article,
    this.code,
    this.codeBar,
    this.unite,
    this.qty,
    this.tauxRemise,
    this.montantRemise,
    this.priceBuy,
    this.priceSeller,
    this.total,
    this.stockDispo,
    required this.isStock,
    this.changePrice,
  });
}
