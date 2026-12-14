import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Text(
          '$title Screen',
          style: const TextStyle(
            fontSize: 24,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
