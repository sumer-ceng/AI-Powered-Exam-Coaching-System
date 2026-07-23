class SayisalDenemeDto {
  final double matematik;
  final double fen;

  SayisalDenemeDto({
    required this.matematik,
    required this.fen,
  });

  Map<String, dynamic> toJson() => {
        'matematik': matematik,
        'fen': fen,
      };
}

class SayisalTahminRequest {
  final Map<int, SayisalDenemeDto> denemeler;
  final String sinavTarihi;

  SayisalTahminRequest({
    required this.denemeler,
    this.sinavTarihi = "21.06.2025",
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> denemelerJson = {};
    denemeler.forEach((key, value) {
      denemelerJson[key.toString()] = value.toJson();
    });

    return {
      'denemeler': denemelerJson,
      'sinav_Tarihi': sinavTarihi,
    };
  }
}

class TytDenemeDto {
  final double turkce;
  final double matematik;
  final double fen;
  final double sosyal;

  TytDenemeDto({
    required this.turkce,
    required this.matematik,
    required this.fen,
    required this.sosyal,
  });

  Map<String, dynamic> toJson() => {
        'turkce': turkce,
        'matematik': matematik,
        'fen': fen,
        'sosyal': sosyal,
      };
}

class TytTahminRequest {
  final Map<int, TytDenemeDto> denemeler;
  final String sinavTarihi;

  TytTahminRequest({
    required this.denemeler,
    this.sinavTarihi = "21.06.2025",
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> denemelerJson = {};
    denemeler.forEach((key, value) {
      denemelerJson[key.toString()] = value.toJson();
    });

    return {
      'denemeler': denemelerJson,
      'sinav_Tarihi': sinavTarihi,
    };
  }
}

class TahminResponse {
  final double? turkce;
  final double? matematik;
  final double? fen;
  final double? sosyal;
  final double toplam;

  TahminResponse({
    this.turkce,
    this.matematik,
    this.fen,
    this.sosyal,
    required this.toplam,
  });

  factory TahminResponse.fromJson(Map<String, dynamic> json) {
    return TahminResponse(
      turkce: json['turkce']?.toDouble(),
      matematik: json['matematik']?.toDouble(),
      fen: json['fen']?.toDouble(),
      sosyal: json['sosyal']?.toDouble(),
      toplam: json['toplam']?.toDouble() ?? 0.0,
    );
  }
}
