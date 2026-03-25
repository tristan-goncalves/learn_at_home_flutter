class ParticipantInfo {
  final String uid;
  final String displayName;
  final String? photoURL;

  ParticipantInfo({required this.uid, required this.displayName, this.photoURL});

  factory ParticipantInfo.fromMap(Map<String, dynamic> map) => ParticipantInfo(
        uid: map['uid'] ?? '',
        displayName: map['displayName'] ?? '',
        photoURL: map['photoURL'],
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        if (photoURL != null) 'photoURL': photoURL,
      };

  String get initials {
    final parts = displayName.trim().split(' ');
    final first = parts.isNotEmpty ? parts[0][0].toUpperCase() : '';
    final last = parts.length > 1 ? parts.last[0].toUpperCase() : '';
    return '$first$last';
  }
}
