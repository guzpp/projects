/// Един уред на площадка, например "Лост" ×3
class EquipmentItem {
  final String name;
  final int quantity;

  const EquipmentItem({required this.name, required this.quantity});

  /// Текстът в чипа: "Лост ×3", или само "Греда" при 1 брой
  String get label => quantity > 1 ? '$name ×$quantity' : name;
}

class Playground {
  final String id;
  final String name;
  final String? description;
  final String? address;
  final double latitude;
  final double longitude;
  final String condition; // 'good' | 'acceptable' | 'poor'
  final List<EquipmentItem> equipment;

  Playground({
    required this.id,
    required this.name,
    this.description,
    this.address,
    required this.latitude,
    required this.longitude,
    required this.condition,
    this.equipment = const [],
  });

  factory Playground.fromMap(Map<String, dynamic> map) {
    // Supabase връща уредите вложени: playground_equipment -> equipment_types
    final rawEquipment =
        (map['playground_equipment'] as List<dynamic>?) ?? const [];

    final equipment = rawEquipment.map((item) {
      final row = item as Map<String, dynamic>;
      final type = row['equipment_types'] as Map<String, dynamic>;
      return EquipmentItem(
        name: type['name'] as String,
        quantity: (row['quantity'] as num).toInt(),
      );
    }).toList();

    return Playground(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      address: map['address'] as String?,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      condition: map['condition'] as String,
      equipment: equipment,
    );
  }
}