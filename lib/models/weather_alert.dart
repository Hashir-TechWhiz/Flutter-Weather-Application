class WeatherAlert {
  final int? id;
  final String title;
  final String description;
  final String severity; // "High", "Medium", "Low"
  final String icon;

  WeatherAlert({
    this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'severity': severity,
      'icon': icon,
    };
  }

  factory WeatherAlert.fromMap(Map<String, dynamic> map) {
    return WeatherAlert(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      severity: map['severity'],
      icon: map['icon'],
    );
  }
}
