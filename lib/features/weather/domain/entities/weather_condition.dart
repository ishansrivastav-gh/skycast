/// Simplified weather conditions derived from WMO weather codes
/// (https://open-meteo.com/en/docs, "WMO Weather interpretation codes").
enum WeatherCondition {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  thunderstorm,
  unknown;

  bool get isWet =>
      this == drizzle || this == rain || this == thunderstorm || this == snow;

  static WeatherCondition fromWmoCode(int code) {
    if (code == 0) return clear;
    if (code == 1 || code == 2) return partlyCloudy;
    if (code == 3) return cloudy;
    if (code == 45 || code == 48) return fog;
    if (code >= 51 && code <= 57) return drizzle;
    if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) return rain;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) return snow;
    if (code >= 95 && code <= 99) return thunderstorm;
    return unknown;
  }
}

/// Human-readable label for a WMO code (more specific than the enum).
String describeWmoCode(int code) {
  const labels = <int, String>{
    0: 'Clear sky',
    1: 'Mainly clear',
    2: 'Partly cloudy',
    3: 'Overcast',
    45: 'Fog',
    48: 'Rime fog',
    51: 'Light drizzle',
    53: 'Drizzle',
    55: 'Heavy drizzle',
    56: 'Freezing drizzle',
    57: 'Freezing drizzle',
    61: 'Light rain',
    63: 'Rain',
    65: 'Heavy rain',
    66: 'Freezing rain',
    67: 'Freezing rain',
    71: 'Light snow',
    73: 'Snow',
    75: 'Heavy snow',
    77: 'Snow grains',
    80: 'Rain showers',
    81: 'Rain showers',
    82: 'Violent showers',
    85: 'Snow showers',
    86: 'Snow showers',
    95: 'Thunderstorm',
    96: 'Thunderstorm, hail',
    99: 'Thunderstorm, hail',
  };
  return labels[code] ?? 'Unknown';
}
