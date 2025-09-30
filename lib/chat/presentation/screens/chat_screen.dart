import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/connetcion_status.dart';
import '../providers/chat_provider.dart';
import '../providers/current_user_provider.dart';
import '../widgets/message_list.dart';
import '../widgets/chat_input.dart';
import '../widgets/connection_status_indicator.dart';
import '../widgets/error_banner.dart';

class ChatScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  @override
  void initState() {
    super.initState();
    // 화면 로드 시 자동 연결
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatControllerProvider).connect();
    });
  }

  @override
  Widget build(BuildContext context) {
    final connectionStatus = ref.watch(connectionStatusNotifierProvider);
    final errorMessage = ref.watch(errorMessageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('WebSocket 채팅'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: ConnectionStatusIndicator(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 에러 배너
          if (errorMessage != null)
            ErrorBanner(
              error: errorMessage,
              onRetry: () {
                ref.read(chatControllerProvider).reconnect();
              },
            ),

          // 메시지 목록
          Expanded(
            child: MessageList(),
          ),

          // 입력창
          ChatInput(),
        ],
      ),

      // 연결 안 됐을 때 재연결 버튼
      floatingActionButton: connectionStatus == ConnectionStatus.disconnected ||
          connectionStatus == ConnectionStatus.error
          ? FloatingActionButton(
        onPressed: () {
          ref.read(chatControllerProvider).connect();
        },
        child: Icon(Icons.refresh),
        tooltip: '재연결',
      )
          : null,
    );
  }
}