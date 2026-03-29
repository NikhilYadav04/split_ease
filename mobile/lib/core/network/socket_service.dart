import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/app_constants.dart';
import 'auth_service.dart';

/// Singleton wrapper around socket_io_client.
/// Call [connect] once (idempotent), then [joinRoom]/[leaveRoom] per screen.
class SocketService {
  SocketService._();
  static final instance = SocketService._();

  IO.Socket? _socket;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    if (isConnected) return;

    final token = await AuthService.instance.getAccessToken();
    _socket = IO.io(
      AppConstants.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token})   // backend reads socket.handshake.auth.token
          .build(),
    );

    // Wait for actual connection before returning so joinRoom() doesn't fire early
    final completer = Completer<void>();
    _socket!.onConnect((_) {
      debugPrint('[Socket] connected');
      if (!completer.isCompleted) completer.complete();
    });
    _socket!.onConnectError((err) {
      debugPrint('[Socket] connect error: $err');
      if (!completer.isCompleted) completer.complete(); // don't block — caller handles missing socket
    });
    _socket!.on('error', (err) => debugPrint('[Socket] server error: $err'));

    _socket!.connect();
    await completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => debugPrint('[Socket] connect timeout'),
    );
  }

  void joinRoom(String roomId) {
    debugPrint('[Socket] emit join_room $roomId');
    _socket?.emit('join_room', {'roomId': roomId});
  }

  void leaveRoom(String roomId) {
    debugPrint('[Socket] emit leave_room $roomId');
    _socket?.emit('leave_room', {'roomId': roomId});
  }

  void on(String event, Function(dynamic) handler) =>
      _socket?.on(event, handler);

  void off(String event) => _socket?.off(event);

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }
}
