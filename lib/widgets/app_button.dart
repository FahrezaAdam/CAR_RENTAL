import 'package:flutter/material.dart';
import '../config/app_theme.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading, outlined;
  final Color? color;
  final IconData? icon;
  final double? width;

  const AppButton({super.key, required this.label, this.onPressed,
      this.isLoading = false, this.outlined = false,
      this.color, this.icon, this.width});

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(width: 20, height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
        : Row(mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
            Text(label),
          ]);

    if (outlined) {
      return SizedBox(width: width ?? double.infinity,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: color ?? AppTheme.primary,
            side: BorderSide(color: color ?? AppTheme.primary, width: 1.5),
            minimumSize: Size(width ?? double.infinity, 52)),
          child: child));
    }
    return SizedBox(width: width ?? double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppTheme.primary,
          minimumSize: Size(width ?? double.infinity, 52)),
        child: child));
  }
}