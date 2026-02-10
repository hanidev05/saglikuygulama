class Doktor {
  final int dId;
  final String isim;
  final String uzmanlik;
  final String? cinsiyet;

  Doktor({
    required this.dId,
    required this.isim,
    required this.uzmanlik,
    this.cinsiyet,
  });

  factory Doktor.fromJson(Map<String, dynamic> json) {
    return Doktor(
      dId: json['d_id'],
      isim: json['d_isim'],
      uzmanlik: json['uzmanlik'],
      cinsiyet: json['cinsiyet'],
    );
  }
}