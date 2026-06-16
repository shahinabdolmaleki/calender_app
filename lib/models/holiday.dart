class Holiday {
  final String name;
  final DateTime date;
  final String country;
  final String countryCode;

  const Holiday({required this.name, required this.date, required this.country, required this.countryCode});
}

class HolidayData {
  static List<Holiday> getHolidays(int year, List<String> countryCodes) {
    final all = <Holiday>[];
    for (final code in countryCodes) all.addAll(_getCountryHolidays(year, code));
    return all;
  }

  static List<Holiday> _getCountryHolidays(int year, String code) {
    switch (code) {
      case 'DE': return _germany(year);
      case 'FR': return _france(year);
      case 'NL': return _netherlands(year);
      case 'AT': return _austria(year);
      case 'CH': return _switzerland(year);
      case 'IT': return _italy(year);
      case 'ES': return _spain(year);
      case 'PL': return _poland(year);
      default: return [];
    }
  }

  static DateTime _easter(int year) {
    final a = year % 19, b = year ~/ 100, c = year % 100;
    final d = b ~/ 4, e = b % 4, f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4, k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(year, month, day);
  }

  static List<Holiday> _germany(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'Good Friday', date: e.subtract(const Duration(days:2)), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'Easter Monday', date: e.add(const Duration(days:1)), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'Labour Day', date: DateTime(year,5,1), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'Ascension Day', date: e.add(const Duration(days:39)), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'Whit Monday', date: e.add(const Duration(days:50)), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'German Unity Day', date: DateTime(year,10,3), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'Germany', countryCode: 'DE'),
      Holiday(name: 'Boxing Day', date: DateTime(year,12,26), country: 'Germany', countryCode: 'DE'),
    ];
  }

  static List<Holiday> _france(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Easter Monday', date: e.add(const Duration(days:1)), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Labour Day', date: DateTime(year,5,1), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Victory in Europe Day', date: DateTime(year,5,8), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Ascension Day', date: e.add(const Duration(days:39)), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Whit Monday', date: e.add(const Duration(days:50)), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Bastille Day', date: DateTime(year,7,14), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Assumption of Mary', date: DateTime(year,8,15), country: 'France', countryCode: 'FR'),
      Holiday(name: "All Saints' Day", date: DateTime(year,11,1), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Armistice Day', date: DateTime(year,11,11), country: 'France', countryCode: 'FR'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'France', countryCode: 'FR'),
    ];
  }

  static List<Holiday> _netherlands(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: 'Good Friday', date: e.subtract(const Duration(days:2)), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: 'Easter Monday', date: e.add(const Duration(days:1)), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: "King's Day", date: DateTime(year,4,27), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: 'Liberation Day', date: DateTime(year,5,5), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: 'Ascension Day', date: e.add(const Duration(days:39)), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: 'Whit Monday', date: e.add(const Duration(days:50)), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'Netherlands', countryCode: 'NL'),
      Holiday(name: 'Boxing Day', date: DateTime(year,12,26), country: 'Netherlands', countryCode: 'NL'),
    ];
  }

  static List<Holiday> _austria(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Epiphany', date: DateTime(year,1,6), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Easter Monday', date: e.add(const Duration(days:1)), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Labour Day', date: DateTime(year,5,1), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Ascension Day', date: e.add(const Duration(days:39)), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Whit Monday', date: e.add(const Duration(days:50)), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Corpus Christi', date: e.add(const Duration(days:60)), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Assumption of Mary', date: DateTime(year,8,15), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'National Day', date: DateTime(year,10,26), country: 'Austria', countryCode: 'AT'),
      Holiday(name: "All Saints' Day", date: DateTime(year,11,1), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'Austria', countryCode: 'AT'),
      Holiday(name: 'Boxing Day', date: DateTime(year,12,26), country: 'Austria', countryCode: 'AT'),
    ];
  }

  static List<Holiday> _switzerland(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'Switzerland', countryCode: 'CH'),
      Holiday(name: 'Good Friday', date: e.subtract(const Duration(days:2)), country: 'Switzerland', countryCode: 'CH'),
      Holiday(name: 'Easter Monday', date: e.add(const Duration(days:1)), country: 'Switzerland', countryCode: 'CH'),
      Holiday(name: 'Ascension Day', date: e.add(const Duration(days:39)), country: 'Switzerland', countryCode: 'CH'),
      Holiday(name: 'Whit Monday', date: e.add(const Duration(days:50)), country: 'Switzerland', countryCode: 'CH'),
      Holiday(name: 'Swiss National Day', date: DateTime(year,8,1), country: 'Switzerland', countryCode: 'CH'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'Switzerland', countryCode: 'CH'),
      Holiday(name: 'Boxing Day', date: DateTime(year,12,26), country: 'Switzerland', countryCode: 'CH'),
    ];
  }

  static List<Holiday> _italy(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Epiphany', date: DateTime(year,1,6), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Easter Monday', date: e.add(const Duration(days:1)), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Liberation Day', date: DateTime(year,4,25), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Labour Day', date: DateTime(year,5,1), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Republic Day', date: DateTime(year,6,2), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Assumption of Mary', date: DateTime(year,8,15), country: 'Italy', countryCode: 'IT'),
      Holiday(name: "All Saints' Day", date: DateTime(year,11,1), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'Italy', countryCode: 'IT'),
      Holiday(name: 'Boxing Day', date: DateTime(year,12,26), country: 'Italy', countryCode: 'IT'),
    ];
  }

  static List<Holiday> _spain(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'Spain', countryCode: 'ES'),
      Holiday(name: 'Epiphany', date: DateTime(year,1,6), country: 'Spain', countryCode: 'ES'),
      Holiday(name: 'Good Friday', date: e.subtract(const Duration(days:2)), country: 'Spain', countryCode: 'ES'),
      Holiday(name: 'Labour Day', date: DateTime(year,5,1), country: 'Spain', countryCode: 'ES'),
      Holiday(name: 'Assumption of Mary', date: DateTime(year,8,15), country: 'Spain', countryCode: 'ES'),
      Holiday(name: 'National Day', date: DateTime(year,10,12), country: 'Spain', countryCode: 'ES'),
      Holiday(name: "All Saints' Day", date: DateTime(year,11,1), country: 'Spain', countryCode: 'ES'),
      Holiday(name: 'Constitution Day', date: DateTime(year,12,6), country: 'Spain', countryCode: 'ES'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'Spain', countryCode: 'ES'),
    ];
  }

  static List<Holiday> _poland(int year) {
    final e = _easter(year);
    return [
      Holiday(name: "New Year's Day", date: DateTime(year,1,1), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Epiphany', date: DateTime(year,1,6), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Easter Monday', date: e.add(const Duration(days:1)), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Labour Day', date: DateTime(year,5,1), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Constitution Day', date: DateTime(year,5,3), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Whit Sunday', date: e.add(const Duration(days:49)), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Corpus Christi', date: e.add(const Duration(days:60)), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Assumption of Mary', date: DateTime(year,8,15), country: 'Poland', countryCode: 'PL'),
      Holiday(name: "All Saints' Day", date: DateTime(year,11,1), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Independence Day', date: DateTime(year,11,11), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Christmas Day', date: DateTime(year,12,25), country: 'Poland', countryCode: 'PL'),
      Holiday(name: 'Boxing Day', date: DateTime(year,12,26), country: 'Poland', countryCode: 'PL'),
    ];
  }

  static const Map<String, String> countryFlags = {
    'DE': '🇩🇪', 'FR': '🇫🇷', 'NL': '🇳🇱', 'AT': '🇦🇹',
    'CH': '🇨🇭', 'IT': '🇮🇹', 'ES': '🇪🇸', 'PL': '🇵🇱',
  };

  static const Map<String, String> countryNames = {
    'DE': 'Germany', 'FR': 'France', 'NL': 'Netherlands', 'AT': 'Austria',
    'CH': 'Switzerland', 'IT': 'Italy', 'ES': 'Spain', 'PL': 'Poland',
  };
}
