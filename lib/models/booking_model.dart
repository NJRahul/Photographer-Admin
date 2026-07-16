enum BookingStatus { requested, accepted, confirmed, started, completed, cancelled, rejected }

class BookingModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String? photographerId;
  final String? photographerName;
  final BookingStatus status;
  final String category;
  final String shootDate;
  final String? shootTime;
  final String? shootAddress;
  final String? bookedOn;
  final List<String> requirements;
  final double total;
  final double requirementCost;
  final double convenienceFee;
  final double platformFee;
  final double gstPercent;
  final List<Map<String, dynamic>> selectedServices;
  final List<Map<String, dynamic>> selectedAddons;
  final List<Map<String, dynamic>> lineItems;
  final double gstAmount;

  const BookingModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    this.customerPhone = '',
    this.photographerId,
    this.photographerName,
    required this.status,
    required this.category,
    required this.shootDate,
    this.shootTime,
    this.shootAddress,
    this.bookedOn,
    this.requirements = const [],
    this.total = 0,
    this.requirementCost = 0,
    this.convenienceFee = 450,
    this.platformFee = 10,
    this.gstPercent = 18,
    this.gstAmount = 0,
    this.selectedServices = const [],
    this.selectedAddons = const [],
    this.lineItems = const [],
  });

  factory BookingModel.fromJson(Map<String, dynamic> j) => BookingModel(
        id: j['id'] ?? '',
        customerId: j['customerId'] ?? '',
        customerName: j['customerName'] ?? 'Customer',
        customerPhone: j['customerPhone'] ?? '',
        photographerId: j['photographerId'],
        photographerName: j['photographerName'],
        status: _statusFrom(j['status'] ?? 'requested'),
        category: j['category'] ?? '',
        shootDate: j['shootDate'] ?? '',
        shootTime: j['shootTime'],
        shootAddress: j['shootAddress'],
        bookedOn: j['bookedOn'],
        requirements: List<String>.from(j['requirements'] ?? []),
        total: (j['total'] ?? 0).toDouble(),
        requirementCost: (j['requirementCost'] ?? 0).toDouble(),
        convenienceFee: (j['convenienceFee'] ?? 450).toDouble(),
        platformFee: (j['platformFee'] ?? 10).toDouble(),
        gstPercent: (j['gstPercent'] ?? 18).toDouble(),
        gstAmount: (j['gstAmount'] ?? 0).toDouble(),
        selectedServices: List<Map<String, dynamic>>.from(j['selectedServices'] ?? []),
        selectedAddons: List<Map<String, dynamic>>.from(j['selectedAddons'] ?? []),
        lineItems: List<Map<String, dynamic>>.from(j['lineItems'] ?? []),
      );

  static BookingStatus _statusFrom(String s) {
    switch (s) {
      case 'accepted':   return BookingStatus.accepted;
      case 'confirmed':
      case 'open':       return BookingStatus.confirmed;
      case 'started':    return BookingStatus.started;
      case 'completed':  return BookingStatus.completed;
      case 'cancelled':  return BookingStatus.cancelled;
      case 'rejected':   return BookingStatus.rejected;
      default:           return BookingStatus.requested;
    }
  }

  String get statusLabel {
    switch (status) {
      case BookingStatus.requested:  return 'Pending';
      case BookingStatus.accepted:   return 'Accepted';
      case BookingStatus.confirmed:  return 'Open';
      case BookingStatus.started:    return 'In Progress';
      case BookingStatus.completed:  return 'Completed';
      case BookingStatus.cancelled:  return 'Cancelled';
      case BookingStatus.rejected:   return 'Rejected';
    }
  }
}
