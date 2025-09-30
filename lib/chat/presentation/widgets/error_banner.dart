import 'package:flutter/material.dart';

class ErrorBanner extends StatelessWidget {
  final String error;
  final VoidCallback? onRetry;

  const ErrorBanner({
    required this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.red[100],
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[900]),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: TextStyle(
                color: Colors.red[900],
                fontSize: 14,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text('재시도'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red[900],
              ),
            ),
        ],
      ),
    );
  }
}