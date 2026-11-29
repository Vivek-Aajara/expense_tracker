import 'package:flutter/material.dart';

class AppCategory {
  final String name;
  final IconData icon;
  final Color color;
  final bool isIncome;

  const AppCategory(this.name, this.icon, this.color, {this.isIncome = false});
}

class Categories {
  static const List<AppCategory> expense = [
    AppCategory('Food', Icons.restaurant, Colors.deepOrange),
    AppCategory('Transport', Icons.directions_car, Colors.blue),
    AppCategory('Shopping', Icons.shopping_bag, Colors.pink),
    AppCategory('Bills', Icons.receipt_long, Colors.teal),
    AppCategory('Entertainment', Icons.movie, Colors.purple),
    AppCategory('Health', Icons.favorite, Colors.red),
    AppCategory('Education', Icons.school, Colors.indigo),
    AppCategory('Other', Icons.category, Colors.blueGrey),
  ];

  static const List<AppCategory> income = [
    AppCategory('Salary', Icons.payments, Colors.green, isIncome: true),
    AppCategory('Freelance', Icons.laptop_mac, Colors.lightGreen,
        isIncome: true),
    AppCategory('Gift', Icons.card_giftcard, Colors.amber, isIncome: true),
    AppCategory('Other Income', Icons.savings, Colors.cyan, isIncome: true),
  ];

  static AppCategory byName(String name) {
    return [...expense, ...income].firstWhere(
      (c) => c.name == name,
      orElse: () => expense.last,
    );
  }
}
