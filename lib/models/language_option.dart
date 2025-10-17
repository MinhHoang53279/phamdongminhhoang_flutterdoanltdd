/// 🌍 Language Option Model
class LanguageOption {
  final String code;          // ISO language code (e.g., 'en', 'vi')
  final String name;          // English name (e.g., 'Vietnamese')
  final String nativeName;    // Native name (e.g., 'Tiếng Việt')
  final String flag;          // Flag emoji (e.g., '🇻🇳')
  final bool isDefault;       // Is this the default language?

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
    required this.isDefault,
  });

  /// Create from JSON (from backend)
  factory LanguageOption.fromJson(Map<String, dynamic> json) {
    return LanguageOption(
      code: json['code'] as String,
      name: json['name'] as String,
      nativeName: json['nativeName'] as String,
      flag: json['flag'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'nativeName': nativeName,
      'flag': flag,
      'isDefault': isDefault,
    };
  }

  @override
  String toString() => '$nativeName ($code)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LanguageOption && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;
}






