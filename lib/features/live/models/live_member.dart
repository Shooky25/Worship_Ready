import 'live_role.dart';

class LiveMember {
  final String deviceId;
  final String name;
  final LiveRole role;
  final DateTime joinedAt;
  final bool isConnected;

  LiveMember({
    required this.deviceId,
    this.name = '',
    this.role = LiveRole.musician,
    DateTime? joinedAt,
    this.isConnected = true,
  }) : joinedAt = joinedAt ?? DateTime.now();

  LiveMember copyWith({bool? isConnected, String? name}) => LiveMember(
    deviceId: deviceId,
    name: name ?? this.name,
    role: role,
    joinedAt: joinedAt,
    isConnected: isConnected ?? this.isConnected,
  );

  Map<String, dynamic> toJson() => {
    'deviceId': deviceId,
    'name': name,
    'role': role.name,
    'joinedAt': joinedAt.toIso8601String(),
    'isConnected': isConnected,
  };

  factory LiveMember.fromJson(Map<String, dynamic> json) => LiveMember(
    deviceId: json['deviceId'] as String,
    name: json['name'] as String? ?? '',
    role: LiveRole.values.firstWhere(
      (r) => r.name == json['role'],
      orElse: () => LiveRole.musician,
    ),
    joinedAt: DateTime.tryParse(json['joinedAt'] as String? ?? '') ?? DateTime.now(),
    isConnected: json['isConnected'] as bool? ?? true,
  );
}
