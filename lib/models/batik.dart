import 'dart:typed_data';

class Batik {
  final int id;
  final String name;
  final String origin;
  final String description;
  final String philosophy;
  final String image;
  final Uint8List? imageBytes;
  final String technique;
  final String fabric;
  final int pricePerMeter;

  const Batik({
    this.id = 0,
    required this.name,
    required this.origin,
    required this.description,
    required this.philosophy,
    this.image = '',
    this.imageBytes,
    required this.technique,
    required this.fabric,
    required this.pricePerMeter,
  });

  String get priceText {
    final price = pricePerMeter.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.',
    );
    return 'Rp$price/meter';
  }

  Map<String, Object?> toMap() => {
    'name': name,
    'origin': origin,
    'description': description,
    'philosophy': philosophy,
    'image': image,
    'image_bytes': imageBytes,
    'technique': technique,
    'fabric': fabric,
    'price_per_meter': pricePerMeter,
  };

  factory Batik.fromMap(Map<String, Object?> map) => Batik(
    id: map['id'] as int,
    name: map['name'] as String,
    origin: map['origin'] as String,
    description: map['description'] as String,
    philosophy: map['philosophy'] as String,
    image: map['image'] as String,
    imageBytes: map['image_bytes'] as Uint8List?,
    technique: map['technique'] as String,
    fabric: map['fabric'] as String,
    pricePerMeter: map['price_per_meter'] as int,
  );
}
