import 'package:flutter/material.dart';

import 'transaction_model.dart';

class CategoryInfo {
  final String name;
  final IconData icon;
  final Color color;
  final TransactionType type;

  const CategoryInfo(this.name, this.icon, this.color, this.type);
}

/// Fixed list of categories available for each transaction type.
class Categories {
  Categories._();

  static const List<CategoryInfo> expense = [
    CategoryInfo('Food', Icons.restaurant_rounded, Color(0xFFFF7043), TransactionType.expense),
    CategoryInfo('Transport', Icons.directions_car_rounded, Color(0xFF42A5F5), TransactionType.expense),
    CategoryInfo('Shopping', Icons.shopping_bag_rounded, Color(0xFFAB47BC), TransactionType.expense),
    CategoryInfo('Bills', Icons.receipt_long_rounded, Color(0xFFFFCA28), TransactionType.expense),
    CategoryInfo('Rent', Icons.home_rounded, Color(0xFF8D6E63), TransactionType.expense),
    CategoryInfo('Health', Icons.local_hospital_rounded, Color(0xFFEF5350), TransactionType.expense),
    CategoryInfo('Education', Icons.school_rounded, Color(0xFF5C6BC0), TransactionType.expense),
    CategoryInfo('Entertainment', Icons.movie_rounded, Color(0xFFEC407A), TransactionType.expense),
    CategoryInfo('Other', Icons.more_horiz_rounded, Color(0xFF78909C), TransactionType.expense),
  ];

  static const List<CategoryInfo> income = [
    CategoryInfo('Salary', Icons.work_rounded, Color(0xFF26A69A), TransactionType.income),
    CategoryInfo('Freelance', Icons.laptop_mac_rounded, Color(0xFF66BB6A), TransactionType.income),
    CategoryInfo('Business', Icons.storefront_rounded, Color(0xFF29B6F6), TransactionType.income),
    CategoryInfo('Investment', Icons.trending_up_rounded, Color(0xFF9CCC65), TransactionType.income),
    CategoryInfo('Gift', Icons.card_giftcard_rounded, Color(0xFFFFA726), TransactionType.income),
    CategoryInfo('Other Income', Icons.attach_money_rounded, Color(0xFF8D9DA6), TransactionType.income),
  ];

  static List<CategoryInfo> forType(TransactionType type) =>
      type == TransactionType.income ? income : expense;

  static CategoryInfo find(String name) {
    for (final c in [...expense, ...income]) {
      if (c.name == name) return c;
    }
    return expense.last;
  }
}
