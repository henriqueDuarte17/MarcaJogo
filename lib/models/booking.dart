class Booking {
  final String id;
  final String courtId;
  final String playerId;
  final DateTime startTime;
  final DateTime endTime;
  final double price;
  final String status;
  final DateTime createdAt;
  
  // Dados extraídos através de um JOIN no Supabase
  final String? courtName;
  final String? clubName;

  const Booking({
    required this.id,
    required this.courtId,
    required this.playerId,
    required this.startTime,
    required this.endTime,
    required this.price,
    required this.status,
    required this.createdAt,
    this.courtName,
    this.clubName,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final court = json['courts'] as Map<String, dynamic>?;
    final club = court?['clubs'] as Map<String, dynamic>?;

    return Booking(
      id: json['id'] as String,
      courtId: json['court_id'] as String,
      playerId: json['player_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String).toLocal(),
      endTime: DateTime.parse(json['end_time'] as String).toLocal(),
      price: (json['price'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      courtName: court?['name'] as String?,
      clubName: club?['name'] as String?,
    );
  }
}

class BookedSlot {
  final String courtId;
  final DateTime startTime;
  final DateTime endTime;

  const BookedSlot({
    required this.courtId,
    required this.startTime,
    required this.endTime,
  });

  factory BookedSlot.fromJson(Map<String, dynamic> json) {
    return BookedSlot(
      courtId: json['court_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String).toLocal(),
      endTime: DateTime.parse(json['end_time'] as String).toLocal(),
    );
  }
}
