class BranchThemeModel {
  final String? key;
  final String? name;
  final String? primaryColor;
  final String? secondaryColor;
  final String? accentColor;
  final String? scaffoldBg;
  final String? cardBg;
  final bool isDark;

  const BranchThemeModel({
    this.key,
    this.name,
    this.primaryColor,
    this.secondaryColor,
    this.accentColor,
    this.scaffoldBg,
    this.cardBg,
    this.isDark = false,
  });

  BranchThemeModel copyWith({
    String? key,
    String? name,
    String? primaryColor,
    String? secondaryColor,
    String? accentColor,
    String? scaffoldBg,
    String? cardBg,
    bool? isDark,
  }) {
    return BranchThemeModel(
      key: key ?? this.key,
      name: name ?? this.name,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      accentColor: accentColor ?? this.accentColor,
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      cardBg: cardBg ?? this.cardBg,
      isDark: isDark ?? this.isDark,
    );
  }

  factory BranchThemeModel.fromJson(Map<String, dynamic> json) {
    final rawIsDark = json['isDark'];
    final bool parsedIsDark;
    if (rawIsDark is bool) {
      parsedIsDark = rawIsDark;
    } else if (rawIsDark is String) {
      parsedIsDark = rawIsDark.toLowerCase() == 'true';
    } else {
      parsedIsDark = false;
    }

    String? parseOptionalString(dynamic value) {
      if (value == null) return null;
      final str = value.toString().trim();
      return str.isEmpty ? null : str;
    }

    return BranchThemeModel(
      key: parseOptionalString(json['key']),
      name: parseOptionalString(json['name']),
      primaryColor: parseOptionalString(json['primaryColor']),
      secondaryColor: parseOptionalString(json['secondaryColor']),
      accentColor: parseOptionalString(json['accentColor']),
      scaffoldBg: parseOptionalString(json['scaffoldBg']),
      cardBg: parseOptionalString(json['cardBg']),
      isDark: parsedIsDark,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (key != null) 'key': key,
      if (name != null) 'name': name,
      if (primaryColor != null) 'primaryColor': primaryColor,
      if (secondaryColor != null) 'secondaryColor': secondaryColor,
      if (accentColor != null) 'accentColor': accentColor,
      if (scaffoldBg != null) 'scaffoldBg': scaffoldBg,
      if (cardBg != null) 'cardBg': cardBg,
      'isDark': isDark,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchThemeModel &&
          runtimeType == other.runtimeType &&
          key == other.key &&
          name == other.name &&
          primaryColor == other.primaryColor &&
          secondaryColor == other.secondaryColor &&
          accentColor == other.accentColor &&
          scaffoldBg == other.scaffoldBg &&
          cardBg == other.cardBg &&
          isDark == other.isDark;

  @override
  int get hashCode => Object.hash(
        key,
        name,
        primaryColor,
        secondaryColor,
        accentColor,
        scaffoldBg,
        cardBg,
        isDark,
      );
}
