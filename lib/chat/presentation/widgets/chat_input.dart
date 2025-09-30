import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/connetcion_status.dart';
import '../providers/chat_provider.dart';
import '../providers/current_user_provider.dart';

class ChatInput extends ConsumerStatefulWidget {
  @override
  ConsumerState<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends ConsumerState<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    ref.read(chatControllerProvider).sendMessage(_controller.text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final connectionStatus = ref.watch(connectionStatusNotifierProvider);
    final isConnected = connectionStatus == ConnectionStatus.connected;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            offset: Offset(0, -2),
            blurRadius: 4,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(8),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: isConnected,
                decoration: InputDecoration(
                  hintText: isConnected
                      ? '메시지 입력...'
                      : '연결되지 않음',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
                textInputAction: TextInputAction.send,
              ),
            ),
            SizedBox(width: 8),
            FloatingActionButton(
              onPressed: isConnected ? _sendMessage : null,
              child: Icon(Icons.send),
              mini: true,
              backgroundColor: isConnected ? null : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}