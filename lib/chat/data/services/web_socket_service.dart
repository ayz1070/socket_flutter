import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';

// 동작 흐름
// 1. WebSocket 연결 시도
// ↓
// 2. 성공하면 _isConnected = true
// ↓
// 3. connectionController에 true 방송
// ↓
// 4. 서버에서 오는 메시지 듣기 시작
// ↓
// 5. 메시지가 오면 messageController로 방송


class WebSocketService {
  // _channel은 전화기 역할, 전화를 걸기 전에는 null
  // 전화 연결 후에는 WebSocketChannel 객체를 가리킴
  WebSocketChannel? _channel;
  final String url;

  // 스트림 컨트롤러 - 방송국
  // StreamController는 이벤트를 발생시키고 다른 곳에서 들을 수 있게 해주는 도구
  // broadcast()는 여러 리스너가 동시에 들을 수 있게 함
  final _messageController = StreamController<String>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();


  Stream<String> get messageStream => _messageController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  // 연결 상태 플래그
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  WebSocketService({required this.url});

  // 연결하기
  Future<void> connect() async {
    try {
      // 1. WebSocket 연결 시도
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _isConnected = true;
      _connectionController.add(true);

      // 2. 메시지 리스닝 시작
      _channel!.stream.listen(
            (message) {
              // 메시지가 오면 방송
              // ex) 상대방이 말할 때
              _messageController.add(message.toString());
        },
        onError: (error) {
          // 에러가 발생하면
          // ex) 통화 품질이 좋지 않을 때
          _isConnected = false;
          _connectionController.add(false);
          _connectionController.addError(error);
        },
        onDone: () {
              // 연결이 끊길 때
              // ex) 전화가 끊길 때
          _isConnected = false;
          _connectionController.add(false);
        },
      );
    } catch (e) {
      // 연결 실패 시
      _isConnected = false;
      _connectionController.add(false);
      rethrow; // 에러를 다시 던짐. 호출한 곳에서 처리하도록
    }
  }

  void sendMessage(String message) {
    if (_isConnected && _channel != null) {
      // 연결되어 있으면 메시지 전달
      // sink는 데이터를 집어넣는 곳
      // - sink : 앱에서 서버로 데이터 보내기
      // 반면, stream은 데이터를 꺼내는 곳
      // - stream : 서버로부터 앱으로 데이터 받기
      _channel!.sink.add(message);
    } else {
      throw Exception('WebSocket이 연결되지 않았습니다');
    }
  }

  void disconnect() {
    // 1. WebSocketc 연결 닫기
    _channel?.sink.close();
    // 2. 상태 업데이트
    _isConnected = false;
    // 3. 방송
    _connectionController.add(false);
  }

  void dispose() {
    // 1. WebSocket 닫기
    _channel?.sink.close();
    // 2. 메시지 방송 종료
    _messageController.close();
    // 3. 연결상태 방송 종료
    _connectionController.close();
  }
}