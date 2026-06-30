class CountryModel {
  final String name;
  final String flag;
  final String code;

  CountryModel({
    required this.name,
    required this.flag,
    required this.code,
  });
}

final List<CountryModel> countries = [
  CountryModel(name: 'مصر', flag: '\u{1F1EA}\u{1F1EC}', code: '+20'),
  CountryModel(name: 'السعودية', flag: '\u{1F1F8}\u{1F1E6}', code: '+966'),
  CountryModel(name: 'روسيا', flag: '\u{1F1F7}\u{1F1FA}', code: '+7'),
  CountryModel(name: 'المملكة المتحدة', flag: '\u{1F1EC}\u{1F1E7}', code: '+44'),
  CountryModel(name: 'تركيا', flag: '\u{1F1F9}\u{1F1F7}', code: '+90'),
];
