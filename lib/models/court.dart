/// Quadra cadastrada pelo proprietário do espaço.
class Court {
  const Court({
    required this.id,
    required this.name,
    required this.surface,
    this.description = '',
    required this.pricePerHour,
    this.openHour = 6,
    this.closeHour = 23,
    this.active = true,
  });

  /// Tipos de piso sugeridos no cadastro.
  static const surfaces = <String>[
    'Saibro',
    'Rápida (piso duro)',
    'Grama sintética',
    'Areia (beach tennis)',
  ];

  final String id;
  final String name;
  final String surface;
  final String description;

  /// Valor cobrado por hora de locação (usado nos relatórios).
  final double pricePerHour;

  /// Hora do primeiro horário disponível (ex.: 6 = 06:00).
  final int openHour;

  /// Hora de fechamento (exclusiva). Com 23, o último horário é 22:00–23:00.
  final int closeHour;

  /// Quando `false`, a quadra não aparece para os clientes
  /// ("disponibilizar a quadra para agendamento").
  final bool active;

  Court copyWith({
    String? id,
    String? name,
    String? surface,
    String? description,
    double? pricePerHour,
    int? openHour,
    int? closeHour,
    bool? active,
  }) {
    return Court(
      id: id ?? this.id,
      name: name ?? this.name,
      surface: surface ?? this.surface,
      description: description ?? this.description,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      openHour: openHour ?? this.openHour,
      closeHour: closeHour ?? this.closeHour,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'surface': surface,
        'description': description,
        'pricePerHour': pricePerHour,
        'openHour': openHour,
        'closeHour': closeHour,
        'active': active,
      };

  factory Court.fromMap(String id, Map<String, dynamic> map) {
    return Court(
      id: id,
      name: map['name'] as String? ?? '',
      surface: map['surface'] as String? ?? surfaces.first,
      description: map['description'] as String? ?? '',
      pricePerHour: (map['pricePerHour'] as num?)?.toDouble() ?? 0,
      openHour: (map['openHour'] as num?)?.toInt() ?? 6,
      closeHour: (map['closeHour'] as num?)?.toInt() ?? 23,
      active: map['active'] as bool? ?? true,
    );
  }
}
