class ContactInfo {
  final String uid;
  final String displayName;
  final String? photoURL;

  ContactInfo({required this.uid, required this.displayName, this.photoURL});

  String get initials {
    final parts = displayName.trim().split(' ');
    final first = parts.isNotEmpty && parts[0].isNotEmpty ? parts[0][0].toUpperCase() : '';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0].toUpperCase() : '';
    return '$first$last';
  }
}
