enum Logitemtype { period, fertile, symptom, mood }

class Logitem {
  final String id;
  final String name;
  final Logitemtype type;

  new({required this.id, required this.name, required this.type});
}
