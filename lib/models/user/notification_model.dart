/// Tipos de notificación (mismo valor que `NotificationType` en la API).
enum NotificationType {
  stockAlert(0),
  creditOverdue(1),
  content(2);

  const NotificationType(this.value);
  final int value;

  static NotificationType fromValue(dynamic value) {
    final v = value is int ? value : int.tryParse('$value') ?? 2;
    return NotificationType.values.firstWhere(
      (t) => t.value == v,
      orElse: () => NotificationType.content,
    );
  }
}

class NotificationModel {
  final int id;
  final String title;
  final String content;
  final NotificationType type;
  final int? referenceId;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.referenceId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      type: NotificationType.fromValue(json['type']),
      referenceId: json['referenceId'] as int?,
      // La API guarda la hora local con Kind=Utc: se lee tal cual, sin convertir.
      createdAt:
          DateTime.tryParse(
            (json['createdAt'] as String? ?? '').replaceAll('Z', ''),
          ) ??
          DateTime.now(),
    );
  }
}

class NotificationInboxModel {
  /// Id de la última notificación existente en el sistema.
  final int lastId;
  final List<NotificationModel> items;

  const NotificationInboxModel({required this.lastId, required this.items});

  factory NotificationInboxModel.fromJson(Map<String, dynamic> json) {
    return NotificationInboxModel(
      lastId: json['lastId'] as int? ?? 0,
      items: (json['items'] as List? ?? [])
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
