import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/web_socket_service.dart';

// WebSocket 서비스 Provider
final websocketServiceProvider = Provider<WebSocketService>((ref) {
  final service = WebSocketService(
    url: 'wss://echo.websocket.org',
  );

  // Provider가 dispose될 때 연결 종료
  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

// 연결 상태 StreamProvider
final connectionStatusProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(websocketServiceProvider);
  return service.connectionStream;
});

// 메시지 StreamProvider
final messageStreamProvider = StreamProvider<String>((ref) {
  final service = ref.watch(websocketServiceProvider);
  return service.messageStream;
});