import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../core/constants/app_constants.dart';

typedef SocketEventCallback = void Function(dynamic data);

class SocketService {
  io.Socket? _socket;
  final _connectionController = StreamController<bool>.broadcast();
  final Map<String, Set<SocketEventCallback>> _handlers = {};

  Stream<bool> get connectionStream => _connectionController.stream;
  bool get isConnected => _socket?.connected == true;

  void connect({required String token}) {
    // If we have an existing socket, dispose it properly
    _socket?.dispose();

    _socket = io.io(
      AppConstants.socketBaseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableReconnection()
          .build(),
    );

    _socket?.onConnect((_) {
      print('Socket connected');
      // Re-attach all registered handlers to the new socket instance
      _handlers.forEach((event, handlers) {
        for (var handler in handlers) {
          _socket?.on(event, handler);
        }
      });
      _connectionController.add(true);
    });

    _socket?.onDisconnect((_) {
      print('Socket disconnected');
      _connectionController.add(false);
    });

    _socket?.onConnectError((err) => print('Socket connection error: $err'));
  }

  void on(String event, SocketEventCallback handler) {
    _handlers.putIfAbsent(event, () => {}).add(handler);
    _socket?.on(event, handler);
  }

  void off(String event, [SocketEventCallback? handler]) {
    if (handler != null) {
      _handlers[event]?.remove(handler);
      _socket?.off(event, handler);
    } else {
      _handlers.remove(event);
      _socket?.off(event);
    }
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _connectionController.add(false);
  }

  void dispose() {
    _handlers.clear();
    _connectionController.close();
  }
}

