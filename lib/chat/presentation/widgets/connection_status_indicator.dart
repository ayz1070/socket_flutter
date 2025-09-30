import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/connetcion_status.dart';
import '../providers/chat_provider.dart';
import '../providers/current_user_provider.dart';

class ConnectionStatusIndicator extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(connectionStatusNotifierProvider);

    Color color;
    String text;
    IconData icon;

    switch (status) {
      case ConnectionStatus.connected:
        color = Colors.green;
        text = '연결됨';
        icon = Icons.cloud_done;
        break;
      case ConnectionStatus.connecting:
        color = Colors.orange;
        text = '연결 중';
        icon = Icons.cloud_sync;
        break;
      case ConnectionStatus.reconnecting:
        color = Colors.orange;
        text = '재연결 중';
        icon = Icons.sync;
        break;
      case ConnectionStatus.error:
        color = Colors.red;
        text = '오류';
        icon = Icons.cloud_off;
        break;
      case ConnectionStatus.disconnected:
        color = Colors.grey;
        text = '연결 안 됨';
        icon = Icons.cloud_off;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}