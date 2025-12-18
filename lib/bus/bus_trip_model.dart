// Trip Model
class BusTrip {
  final String id;
  final String fromCity;
  final String toCity;
  final DateTime departure;
  final DateTime arrival;
  final double price;
  final String company;
  final String busType;
  final int totalSeats;
  int availableSeats;

  BusTrip({
    required this.id,
    required this.fromCity,
    required this.toCity,
    required this.departure,
    required this.arrival,
    required this.price,
    required this.company,
    required this.busType,
    required this.totalSeats,
    required this.availableSeats,
  });

  String get duration {
    final diff = arrival.difference(departure);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return '${hours}س ${minutes}د';
  }

  String get time {
    return '${departure.hour.toString().padLeft(2, '0')}:${departure.minute.toString().padLeft(2, '0')}';
  }

  String get date {
    return '${departure.day}/${departure.month}/${departure.year}';
  }
}