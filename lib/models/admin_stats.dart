/// Indicadores devolvidos pela função `admin_stats()` do Supabase.
class AdminStats {
  final int users;
  final int newUsers7d;
  final int clubs;
  final int pendingClubs;
  final int bookings7d;
  final Map<String, int> bookingsBySport;

  const AdminStats({
    required this.users,
    required this.newUsers7d,
    required this.clubs,
    required this.pendingClubs,
    required this.bookings7d,
    required this.bookingsBySport,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    final bySport = (json['bookings_by_sport'] as Map<String, dynamic>? ?? {})
        .map((sport, n) => MapEntry(sport, (n as num).toInt()));

    return AdminStats(
      users: (json['users'] as num).toInt(),
      newUsers7d: (json['new_users_7d'] as num).toInt(),
      clubs: (json['clubs'] as num).toInt(),
      pendingClubs: (json['pending_clubs'] as num).toInt(),
      bookings7d: (json['bookings_7d'] as num).toInt(),
      bookingsBySport: bySport,
    );
  }
}
