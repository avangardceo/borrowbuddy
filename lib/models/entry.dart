import 'dart:convert';

class Entry {
  final String id;
  final String name;
  final double amount;
  final String note;
  final DateTime createdAt;

  Entry({
    required this.id,
    required this.name,
    required this.amount,
    this.note = '',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Entry.fromJson(Map<String, dynamic> json) => Entry(
        id: json['id'],
        name: json['name'],
        amount: (json['amount'] as num).toDouble(),
        note: json['note'] ?? '',
        createdAt: DateTime.parse(json['createdAt']),
      );

  static List<Entry> listFromJson(String jsonStr) {
    final List decoded = jsonDecode(jsonStr);
    return decoded.map((e) => Entry.fromJson(e)).toList();
  }

  static String listToJson(List<Entry> entries) =>
      jsonEncode(entries.map((e) => e.toJson()).toList());
}
