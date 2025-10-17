class User {
  final String id;
  final String username;
  final String email;
  final String? displayName;
  final String? profilePictureUrl;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isOnline;
  final int totalScore;
  final int gamesPlayed;
  final int gamesWon;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.displayName,
    this.profilePictureUrl,
    required this.createdAt,
    this.lastLoginAt,
    required this.isOnline,
    required this.totalScore,
    required this.gamesPlayed,
    required this.gamesWon,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'],
      profilePictureUrl: json['profilePictureUrl'], // Always null from backend for now
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      lastLoginAt: json['lastLoginAt'] != null 
          ? DateTime.parse(json['lastLoginAt']) 
          : null,
      // Backend uses 'isActive', we map it to 'isOnline'
      isOnline: json['isActive'] ?? json['isOnline'] ?? false,
      // These fields not in backend response yet, default to 0
      totalScore: json['totalScore'] ?? 0,
      gamesPlayed: json['gamesPlayed'] ?? 0,
      gamesWon: json['gamesWon'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'displayName': displayName,
      'profilePictureUrl': profilePictureUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'isOnline': isOnline,
      'totalScore': totalScore,
      'gamesPlayed': gamesPlayed,
      'gamesWon': gamesWon,
    };
  }

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? displayName,
    String? profilePictureUrl,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isOnline,
    int? totalScore,
    int? gamesPlayed,
    int? gamesWon,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isOnline: isOnline ?? this.isOnline,
      totalScore: totalScore ?? this.totalScore,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      gamesWon: gamesWon ?? this.gamesWon,
    );
  }
}
