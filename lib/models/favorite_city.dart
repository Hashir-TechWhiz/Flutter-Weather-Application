class FavoriteCity {
  final int? id;
  final String name;
  final String country;
  final double temperature;
  final String weatherIcon;

  FavoriteCity({
    this.id,
    required this.name,
    required this.country,
    required this.temperature,
    required this.weatherIcon,
  });

  // Convert DB row → Model
  factory FavoriteCity.fromMap(Map<String, dynamic> json) {
    return FavoriteCity(
      id: json['id'],
      name: json['name'],
      country: json['country'],
      temperature: json['temperature'],
      weatherIcon: json['weatherIcon'],
    );
  }

  // Convert Model → DB row
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'temperature': temperature,
      'weatherIcon': weatherIcon,
    };
  }
}
