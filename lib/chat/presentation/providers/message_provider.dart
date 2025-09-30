import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_project/chat/presentation/providers/websocket_provider.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/chat_message.dart';
import 'current_user_provider.dart';

final messagesProvider =
StateNotifierProvider<MessagesNotifier, List<ChatMessage>>((ref) {
  return MessagesNotifier(ref);
});

class MessagesNotifier extends StateNotifier<List<ChatMessage>> {
  // Provider 접근 도구, 회사 내부 전화번호부
  final Ref ref;
  // WebSocket 메시지 구독
  StreamSubscription? _messageSubscription;
  final _uuid = Uuid();

  static const int maxMessages = 500;

  MessagesNotifier(this.ref) : super([]) {
    _listenToMessages();
  }

  // 메시지 수신 시작
  void _listenToMessages() {
    // Stream 가져오기 및 구독
    // .stream을 통해 실제 Stream에 접근
    _messageSubscription = ref.read(messageStreamProvider.stream).listen(
          (message) {
        _addReceivedMessage(message);
      },
    );
  }

  void _addReceivedMessage(String text) {
    final message = ChatMessage(
      id: _uuid.v4(),
      text: text,
      sender: 'Echo Server',
      timestamp: DateTime.now(),
      status: MessageStatus.delivered,
      isMe: false,
    );

    // state 업데이트 -> UI 자동 업데이트
    state = [message, ...state];
    _limitMessages();
  }

  // 메서지 전송
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final currentUser = ref.read(currentUserProvider);
    final service = ref.read(websocketServiceProvider);

    // 낙관적 업데이트: 로컬에 먼저 추가 -> 서버 완료까지 대기하면 너무 오래걸림
    final message = ChatMessage(
      id: _uuid.v4(),
      text: text,
      sender: currentUser,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      isMe: true,
    );

    state = [message, ...state];

    try {
      // 서버로 전송
      service.sendMessage(text);

      // 상태 업데이트: 전송 완료
      _updateMessageStatus(message.id, MessageStatus.sent);

    } catch (e) {
      // 전송 실패
      _updateMessageStatus(message.id, MessageStatus.failed);
      rethrow;
    }
  }

  void _updateMessageStatus(String messageId, MessageStatus status) {
    state = state.map((msg) {
      if (msg.id == messageId) {
        return msg.copyWith(status: status);
      }
      return msg;
    }).toList();
  }

  Future<void> retryMessage(String messageId) async {
    final message = state.firstWhere((m) => m.id == messageId);

    // 실패한 메시지 삭제
    state = state.where((m) => m.id != messageId).toList();

    // 재전송
    await sendMessage(message.text);
  }

  void _limitMessages() {
    if (state.length > maxMessages) {
      state = state.sublist(0, maxMessages);
    }
  }

  void clearMessages() {
    state = [];
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    super.dispose();
  }
}