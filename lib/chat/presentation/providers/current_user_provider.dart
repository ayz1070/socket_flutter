import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_project/chat/presentation/providers/websocket_provider.dart';

import '../../data/models/connetcion_status.dart';


// 사용자명 Provider
// StateProvider 는 간단한 값을 하나 저장하는 상자
final currentUserProvider = StateProvider<String>((ref) {
  return 'User${DateTime.now().millisecond}';
});

// 연결 상태 Provider

final connectionStatusNotifierProvider =
StateNotifierProvider<ConnectionStatusNotifier, ConnectionStatus>((ref) {
  return ConnectionStatusNotifier(ref);
});

class ConnectionStatusNotifier extends StateNotifier<ConnectionStatus> {
  final Ref ref;
  StreamSubscription? _subscription;

  ConnectionStatusNotifier(this.ref) : super(ConnectionStatus.disconnected) {
    _listenToConnection();
  }

  void _listenToConnection() {
    _subscription = ref.read(connectionStatusProvider.stream).listen(
          (isConnected) {
        state = isConnected
            ? ConnectionStatus.connected
            : ConnectionStatus.disconnected;
      },
      onError: (error) {
        state = ConnectionStatus.error;
      },
    );
  }

  void setConnecting() {
    state = ConnectionStatus.connecting;
  }

  void setReconnecting() {
    state = ConnectionStatus.reconnecting;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
