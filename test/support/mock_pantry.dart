import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/domain/place.dart';

/// Sample places for the prototype screen.
const List<Place> mockPlaces = [
  Place(
    id: 'fridge-kitchen',
    name: 'Frigo cucina',
    type: PlaceType.fridge,
    position: 0,
  ),
  Place(
    id: 'fridge-tavern',
    name: 'Frigo taverna',
    type: PlaceType.fridge,
    position: 1,
  ),
  Place(id: 'freezer', name: 'Freezer', type: PlaceType.freezer, position: 2),
  Place(id: 'pantry', name: 'Dispensa', type: PlaceType.pantry, position: 3),
];

/// Sample pantry for the prototype screen, with dates relative to [now].
List<PantryItem> mockItems(DateTime now) {
  var counter = 0;

  ExpiryDate day(int offset) =>
      ExpiryDate(DateTime(now.year, now.month, now.day + offset));
  ExpiryDate month(int offset) =>
      ExpiryDate(DateTime(now.year, now.month + offset, 1), monthOnly: true);

  PantryItem item(
    String name,
    String placeId,
    PackageShape shape,
    ExpiryDate? expiry, [
    String? quantity,
  ]) {
    counter++;
    return PantryItem(
      id: 'item-$counter',
      productId: 'product-$counter',
      itemIds: ['item-$counter'],
      name: name,
      placeId: placeId,
      shape: shape,
      expiry: expiry,
      quantity: quantity,
    );
  }

  const kitchen = 'fridge-kitchen';
  const tavern = 'fridge-tavern';
  const freezer = 'freezer';
  const pantry = 'pantry';

  return [
    // Kitchen fridge.
    item(
      'Yogurt alla fragola',
      kitchen,
      PackageShape.jar,
      day(-2),
      '2 vasetti',
    ),
    item('Mozzarella di bufala', kitchen, PackageShape.tray, day(-1), '1 pz'),
    item('Latte intero fresco', kitchen, PackageShape.carton, day(0), '1 l'),
    item('Uova fresche', kitchen, PackageShape.eggCarton, day(1), '6 pz'),
    item('Insalata mista', kitchen, PackageShape.bag, day(3), '1 busta'),
    item('Prosciutto cotto', kitchen, PackageShape.tray, day(4), '120 g'),
    item(
      'Passata di pomodoro datterino biologica rustica',
      kitchen,
      PackageShape.bottle,
      day(5),
      '700 g',
    ),
    item('Ricotta vaccina', kitchen, PackageShape.jar, day(6), '250 g'),
    item('Burro', kitchen, PackageShape.box, day(40), '250 g'),
    item(
      'Parmigiano Reggiano',
      kitchen,
      PackageShape.generic,
      day(60),
      '300 g',
    ),
    item('Fiocchi di latte', kitchen, PackageShape.jar, day(12), '200 g'),
    item('Senape di Digione', kitchen, PackageShape.jar, month(5)),
    item('Maionese', kitchen, PackageShape.jar, day(75)),
    item('Pesto alla genovese', kitchen, PackageShape.jar, day(20), '190 g'),
    item('Succo di arancia', kitchen, PackageShape.carton, day(18), '1 l'),
    item('Limoni', kitchen, PackageShape.bag, null, '4 pz'),
    item('Zucchine', kitchen, PackageShape.tray, day(9), '500 g'),
    item('Stracchino', kitchen, PackageShape.tray, day(10), '100 g'),
    item('Acqua frizzante', kitchen, PackageShape.bottle, null, '6 bottiglie'),
    // Tavern fridge.
    item(
      'Birra artigianale',
      tavern,
      PackageShape.bottle,
      day(120),
      '4 bottiglie',
    ),
    item('Spumante', tavern, PackageShape.bottle, null, '1 bottiglia'),
    item('Latte di mandorla', tavern, PackageShape.carton, day(30), '1 l'),
    item('Salame felino', tavern, PackageShape.generic, day(45)),
    item('Formaggio di capra', tavern, PackageShape.generic, day(14), '1 pz'),
    item('Olive taggiasche', tavern, PackageShape.jar, month(8), '1 barattolo'),
    item('Cola', tavern, PackageShape.can, day(200), '6 lattine'),
    item('Acqua tonica', tavern, PackageShape.can, day(150), '4 lattine'),
    item('Panna da cucina', tavern, PackageShape.carton, day(25), '200 ml'),
    item('Lievito di birra', tavern, PackageShape.box, day(16), '2 cubetti'),
    item('Gorgonzola dolce', tavern, PackageShape.tray, day(11), '200 g'),
    // Freezer.
    item('Piselli surgelati', freezer, PackageShape.bag, month(6), '1 kg'),
    item('Spinaci a cubetti', freezer, PackageShape.bag, month(4), '750 g'),
    item('Bastoncini di pesce', freezer, PackageShape.box, day(90), '12 pz'),
    item('Gelato al pistacchio', freezer, PackageShape.generic, day(160)),
    item('Minestrone surgelato', freezer, PackageShape.bag, day(110), '1 kg'),
    item('Pizza margherita', freezer, PackageShape.box, day(70), '2 pz'),
    item('Filetti di merluzzo', freezer, PackageShape.box, day(95), '400 g'),
    item('Ragù fatto in casa', freezer, PackageShape.tray, null, '2 porzioni'),
    item('Frutti di bosco', freezer, PackageShape.bag, day(130), '300 g'),
    item('Cubetti di ghiaccio', freezer, PackageShape.bag, null),
    item('Polpette', freezer, PackageShape.tray, day(55), '500 g'),
    item('Pane congelato', freezer, PackageShape.bag, day(35), '4 panini'),
    // Pantry.
    item('Riso carnaroli', pantry, PackageShape.box, day(210), '1 kg'),
    item('Spaghetti', pantry, PackageShape.box, day(300), '500 g'),
    item('Penne rigate', pantry, PackageShape.box, day(280), '500 g'),
    item('Farina 00', pantry, PackageShape.bag, day(140), '1 kg'),
    item('Zucchero', pantry, PackageShape.bag, null, '1 kg'),
    item('Caffè macinato', pantry, PackageShape.can, day(180), '250 g'),
    item('Tonno sott\'olio', pantry, PackageShape.can, day(400), '3 lattine'),
    item('Pelati', pantry, PackageShape.can, day(365), '2 lattine'),
    item('Ceci', pantry, PackageShape.can, day(330), '400 g'),
    item('Fagioli borlotti', pantry, PackageShape.can, day(310), '400 g'),
    item('Olio extravergine', pantry, PackageShape.bottle, month(10), '1 l'),
    item('Aceto balsamico', pantry, PackageShape.bottle, day(500), '250 ml'),
    item('Biscotti al burro', pantry, PackageShape.box, day(48), '350 g'),
    item('Fette biscottate', pantry, PackageShape.box, day(65), '1 pacco'),
    item('Pane in cassetta', pantry, PackageShape.bag, day(7), '1 pacco'),
    item('Cereali integrali', pantry, PackageShape.box, day(100), '375 g'),
    item('Miele millefiori', pantry, PackageShape.jar, day(600), '500 g'),
    item(
      'Marmellata di albicocche',
      pantry,
      PackageShape.jar,
      day(220),
      '340 g',
    ),
    item('Lenticchie', pantry, PackageShape.bag, day(250), '500 g'),
    item('Sale grosso', pantry, PackageShape.box, null, '1 kg'),
    item('Cioccolato fondente', pantry, PackageShape.generic, day(85), '100 g'),
    item('Tè nero', pantry, PackageShape.box, day(450), '20 bustine'),
    item('Crackers', pantry, PackageShape.box, day(28), '500 g'),
  ];
}
