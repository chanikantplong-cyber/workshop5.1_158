class Expense {
  int? id;
  String title, category, type; // type: 'income' หรือ 'expense'
  double amount;
  DateTime createdAt;

  Expense({
    this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.amount,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'type': type,
      'amount': amount,
      'createdAt': createdAt.toString(),
    };
  }
}

const List<String> kCategories = [
  'อาหาร',
  'เดินทาง',
  'ช้อปปิ้ง',
  'บิล/ของใช้',
  'เงินเดือน',
  'อื่นๆ',
];