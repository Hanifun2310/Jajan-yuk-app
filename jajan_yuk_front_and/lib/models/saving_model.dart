class SavingModel {
  final int id;
  final String name;
  final double targetAmount;
  final double currentAmount;

  SavingModel({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
  });

  factory SavingModel.fromJson(Map<String, dynamic> json) {
    return SavingModel(
      id: json['id'],
      name: json['name'],
      // Pastikan konversi ke double aman (handle int atau String dari API)
      targetAmount: double.parse(json['target_amount'].toString()),
      currentAmount: double.parse(json['current_amount'].toString()),
    );
  }
}
