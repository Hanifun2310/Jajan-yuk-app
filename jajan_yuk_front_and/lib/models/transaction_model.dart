class TransactionModel {
  final int id;
  final String title;
  final double amount;
  final String transactionDate;

  // PERBAIKAN 1: Nama Constructor harus sama dengan nama Class
  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.transactionDate,
  });

  // PERBAIKAN 2: Gunakan 'fromJson' (J besar), bukan 'fromjson'
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      // PERBAIKAN 3: Pakai tanda kutip untuk key 'title'
      title: json['title'], 
      amount: double.parse(json['amount'].toString()),
      transactionDate: json['transaction_date'],
    );
  }
}