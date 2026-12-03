class Player {
  final String id;
  final String name;
  final int colorValue;
  int position;
  int money;
  bool isBankrupt;

  Player({
    required this.id,
    required this.name,
    required this.colorValue,
    this.position = 0,
    this.money = 20000,
    this.isBankrupt = false,
  });
}