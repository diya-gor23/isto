import 'package:flutter/material.dart';

class PlayerInfo {
  final String id;
  String name;
  String color;

  PlayerInfo({
    required this.id,
    this.name = '',
    this.color = '',
  });

  Color get playerColor {
    switch (color.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'blue':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
