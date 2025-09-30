import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/connetcion_status.dart';
import 'current_user_provider.dart';
import 'message_provider.dart';
import 'websocket_provider.dart';
import 'dart:async';

// 에러 메시지 Provider
final errorMessageProvider = StateProvider<String?>((ref) => null);

// Chat Controller (비즈니스 로직)
final chatControllerProvider = Provider<ChatController>((ref) {
  return ChatController(ref);
});

class ChatController {
  final Ref ref;

  ChatController(this.ref);

  Future<void> connect() async {
    try {
      ref.read(connectionStatusNotifierProvider.notifier).setConnecting();
      ref.read(errorMessageProvider.notifier).state = null;

      final service = ref.read(websocketServiceProvider);
      await service.connect();

    } catch (e) {
      ref.read(errorMessageProvider.notifier).state = e.toString();
      ref.read(connectionStatusNotifierProvider.notifier).state =
          ConnectionStatus.error;

      // 3초 후 재연결 시도
      Future.delayed(Duration(seconds: 3), () => reconnect());
    }
  }

  Future<void> reconnect() async {
    ref.read(connectionStatusNotifierProvider.notifier).setReconnecting();
    await Future.delayed(Duration(seconds: 2));
    await connect();
  }

  void disconnect() {
    final service = ref.read(websocketServiceProvider);
    service.disconnect();
  }

  Future<void> sendMessage(String text) async {
    try {
      await ref.read(messagesProvider.notifier).sendMessage(text);
      ref.read(errorMessageProvider.notifier).state = null;
    } catch (e) {
      ref.read(errorMessageProvider.notifier).state =
      '메시지 전송 실패: ${e.toString()}';
    }
  }

  void setUsername(String username) {
    ref.read(currentUserProvider.notifier).state = username;
  }
}