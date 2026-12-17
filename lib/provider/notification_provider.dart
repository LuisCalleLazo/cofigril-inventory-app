import 'dart:async';

import 'package:cofigril_app/models/user/notification_model.dart';
import 'package:cofigril_app/services/local_storage_service.dart';
import 'package:cofigril_app/services/notification_hub.dart';
import 'package:cofigril_app/services/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationState {
  final List<NotificationModel> items;
  final Set<int> readIds;
  final bool loading;

  const NotificationState({
    this.items = const [],
    this.readIds = const {},
    this.loading = false,
  });

  int get unreadCount => items.where((n) => !readIds.contains(n.id)).length;

  bool isRead(NotificationModel n) => readIds.contains(n.id);

  NotificationState copyWith({
    List<NotificationModel>? items,
    Set<int>? readIds,
    bool? loading,
  }) {
    return NotificationState(
      items: items ?? this.items,
      readIds: readIds ?? this.readIds,
      loading: loading ?? this.loading,
    );
  }
}

/// Bandeja de notificaciones del usuario logueado.
///
/// - Mientras el layout está visible escucha el hub de SignalR
///   ([NotificationHub]): cuando el servidor avisa que hay notificaciones
///   nuevas, recarga la bandeja al momento. Además consulta la API cada
///   [pollInterval] como respaldo por si el socket se cae sin avisar
///   (autoDispose: al cerrar sesión se desconecta y al entrar otro usuario se
///   crea de nuevo con sus propios datos locales).
/// - La primera vez que un usuario la usa en este dispositivo guarda el Id de
///   la última notificación existente: las anteriores no se le muestran.
/// - El "leído" se guarda en el dispositivo (Ids), no en la base de datos.
final notificationProvider =
    NotifierProvider.autoDispose<NotificationNotifier, NotificationState>(
      NotificationNotifier.new,
    );

class NotificationNotifier extends Notifier<NotificationState> {
  /// Sondeo de respaldo; el aviso normal llega por SignalR.
  static const Duration pollInterval = Duration(minutes: 5);

  final NotificationService _service = NotificationService();
  Timer? _timer;
  String? _user;
  bool _refreshing = false;

  /// Llegó otro aviso mientras se recargaba: se recarga de nuevo al terminar
  /// para no perder la notificación recién creada.
  bool _refreshAgain = false;

  @override
  NotificationState build() {
    final hub = NotificationHub(onChanged: refresh);
    ref.onDispose(() {
      _timer?.cancel();
      hub.dispose();
    });
    _timer = Timer.periodic(pollInterval, (_) => refresh());
    Future.microtask(refresh);
    Future.microtask(hub.connect);
    return const NotificationState(loading: true);
  }

  Future<void> refresh() async {
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    try {
      if (!await LocalStorageService.isAuthenticated()) return;

      final user = _user ??= await LocalStorageService.getUserDisplayName();
      var sinceId = await LocalStorageService.getNotificationSinceId(user);

      // Primera vez de este usuario: solo se toma el punto de partida.
      if (sinceId == null) {
        final inbox = await _service.getInbox(
          afterId: NotificationService.onlyLastId,
        );
        sinceId = inbox.lastId;
        await LocalStorageService.saveNotificationSinceId(user, sinceId);
      }

      final inbox = await _service.getInbox(afterId: sinceId);
      final items = inbox.items;

      // Se descartan Ids leídos que ya no están en la bandeja
      final stored = await LocalStorageService.getReadNotificationIds(user);
      final minId = items.isEmpty ? null : items.last.id;
      final readIds = minId == null
          ? <int>{}
          : stored.where((id) => id >= minId).toSet();
      if (readIds.length != stored.length) {
        await LocalStorageService.saveReadNotificationIds(user, readIds);
      }

      if (!ref.mounted) return;
      state = NotificationState(items: items, readIds: readIds);
    } catch (e) {
      // Sondeo silencioso: se reintenta en el siguiente ciclo
      debugPrint('[NotificationNotifier] $e');
      if (ref.mounted && state.loading) {
        state = state.copyWith(loading: false);
      }
    } finally {
      _refreshing = false;
      if (_refreshAgain && ref.mounted) {
        _refreshAgain = false;
        unawaited(refresh());
      }
    }
  }

  Future<void> markAsRead(int id) => _markRead({id});

  Future<void> markAllAsRead() => _markRead(state.items.map((n) => n.id));

  Future<void> _markRead(Iterable<int> ids) async {
    final readIds = {...state.readIds, ...ids};
    if (readIds.length == state.readIds.length) return;
    state = state.copyWith(readIds: readIds);

    final user = _user ?? await LocalStorageService.getUserDisplayName();
    await LocalStorageService.saveReadNotificationIds(user, readIds);
  }
}
