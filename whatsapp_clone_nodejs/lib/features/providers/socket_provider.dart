import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/socket_service.dart';
import 'auth_provider.dart';

class SocketState {
  final bool connected;
  const SocketState({required this.connected});
  const SocketState.disconnected() : connected = false;
}

class SocketNotifier extends Notifier<SocketState> {
  late final SocketService _service;

  @override
  SocketState build() {
    _service = SocketService();

    // Check initial state
    final initialAuth = ref.read(authProvider);
    if (initialAuth.token != null) {
      _service.connect(token: initialAuth.token!);
    }

    ref.listen<AuthState>(authProvider, (prev, next) {
      final prevToken = prev?.token;
      final nextToken = next.token;

      if (nextToken != null && nextToken != prevToken) {
        _service.disconnect();
        _service.connect(token: nextToken);
      }

      if (nextToken == null && prevToken != null) {
        _service.disconnect();
      }
    });

    final sub = _service.connectionStream.listen((connected) {
      state = SocketState(connected: connected);
    });

    ref.onDispose(() {
      sub.cancel();
      _service.dispose();
    });

    return SocketState(connected: _service.isConnected);
  }

  SocketService get service => _service;
}

final socketProvider =
    NotifierProvider<SocketNotifier, SocketState>(SocketNotifier.new);

