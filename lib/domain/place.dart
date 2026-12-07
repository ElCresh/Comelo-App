enum PlaceType { fridge, freezer, pantry, other }

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.type,
    required this.position,
  });

  final String id;
  final String name;
  final PlaceType type;
  final int position;
}
