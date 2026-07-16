import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../widgets/request_card.dart';
import '../../widgets/inner_page_header.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  List<BookingModel> _bookings = [];
  bool _loading = true;
  String? _error;

  List<BookingModel> get _pending =>
      _bookings.where((b) => b.status == BookingStatus.requested).toList();
  List<BookingModel> get _handled =>
      _bookings.where((b) => b.status == BookingStatus.rejected).toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final list = await ApiService.fetchBookings(Session.photographerId!);
      if (mounted) setState(() { _bookings = list; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _accept(BookingModel b) async {
    try {
      await ApiService.acceptBooking(
          b.id, Session.photographerId!, Session.photographerName!);
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking accepted! Customer has been notified.'),
            backgroundColor: AppColors.acceptGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _reject(BookingModel b) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Booking?'),
        content: Text(
            'Are you sure you want to reject the request from ${b.customerName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.rejectRed),
              child: const Text('Reject')),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ApiService.rejectBooking(b.id);
        _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Booking Requests'),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.buttonGreen));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48, color: AppColors.textHint),
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            labelColor: AppColors.buttonGreen,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.buttonGreen,
            tabs: [
              Tab(text: 'Pending (${_pending.length})'),
              Tab(text: 'Rejected (${_handled.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _BookingList(
                  bookings: _pending,
                  emptyMessage: 'No pending requests',
                  onTap: (b) => Navigator.pushNamed(context, AppRoutes.requestDetail,
                      arguments: b).then((_) => _load()),
                  onAccept: _accept,
                  onReject: _reject,
                  showActions: true,
                ),
                _BookingList(
                  bookings: _handled,
                  emptyMessage: 'No rejected requests',
                  onTap: (b) => Navigator.pushNamed(context, AppRoutes.requestDetail,
                      arguments: b),
                  showActions: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<BookingModel> bookings;
  final String emptyMessage;
  final ValueChanged<BookingModel> onTap;
  final ValueChanged<BookingModel>? onAccept;
  final ValueChanged<BookingModel>? onReject;
  final bool showActions;

  const _BookingList({
    required this.bookings,
    required this.emptyMessage,
    required this.onTap,
    this.onAccept,
    this.onReject,
    required this.showActions,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 52, color: AppColors.textHint.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Text(emptyMessage,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {},
      color: AppColors.buttonGreen,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (_, i) => RequestCard(
          booking: bookings[i],
          onTap: () => onTap(bookings[i]),
          onAccept: showActions ? () => onAccept?.call(bookings[i]) : null,
          onReject: showActions ? () => onReject?.call(bookings[i]) : null,
        ),
      ),
    );
  }
}
