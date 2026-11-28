class OrderPlan {
  final int? id;
  final String date;
  final double budget;
  final double totalCost;

  OrderPlan({
    this.id,
    required this.date,
    required this.budget,
    required this.totalCost,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'budget': budget,
      'total_cost': totalCost,
    };
  }

  factory OrderPlan.fromMap(Map<String, dynamic> map) {
    return OrderPlan(
      id: map['id'],
      date: map['date'],
      budget: (map['budget'] as num).toDouble(),
      totalCost: (map['total_cost'] as num).toDouble(),
    );
  }
}