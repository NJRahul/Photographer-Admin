import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../theme/app_colors.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_badge.dart';

class RequestDetailScreen extends StatefulWidget {
  final BookingModel booking;
  const RequestDetailScreen({super.key, required this.booking});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  bool _accepting = false;
  bool _rejecting = false;

  Map<String, dynamic>? _photographerProfile;
  List<Map<String, dynamic>> _lineItems = [];
  double _computedTotal = 0;

  bool get _isPending => widget.booking.status == BookingStatus.requested;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (Session.photographerId == null) return;
    try {
      final profile = await ApiService.fetchPhotographerProfile(Session.photographerId!);
      if (mounted) {
        setState(() {
          _photographerProfile = profile;
          _computePricing();
        });
      }
    } catch (_) {}
  }

  void _computePricing() {
    if (_photographerProfile == null) return;
    final provSvcs   = List<Map<String, dynamic>>.from(_photographerProfile!['services']  ?? []);
    final provAddons = List<Map<String, dynamic>>.from(_photographerProfile!['addons']    ?? []);
    final selSvcs    = widget.booking.selectedServices;
    final selAddons  = widget.booking.selectedAddons;

    final items = <Map<String, dynamic>>[];
    double requirementCost = 0;

    for (final ss in selSvcs) {
      final ps = provSvcs.firstWhere(
        (s) => s['id'] == ss['id'],
        orElse: () => <String, dynamic>{},
      );
      final pricePerHour = (ps['pricePerHour'] ?? 0).toDouble();
      if (pricePerHour <= 0) continue;
      final hours        = (ss['hours']        ?? 1).toDouble();
      final numProviders = (ss['numProviders'] ?? 1).toDouble();
      final cost         = pricePerHour * hours * numProviders;
      requirementCost   += cost;
      items.add({
        'label': '${ss['name']} (${hours.toInt()}h × ${numProviders.toInt()})',
        'amount': cost,
      });
    }

    for (final sa in selAddons) {
      final pa = provAddons.firstWhere(
        (a) => a['id'] == sa['id'],
        orElse: () => <String, dynamic>{},
      );
      final price = (pa['price'] ?? 0).toDouble();
      if (price <= 0) continue;
      requirementCost += price;
      items.add({'label': sa['name'], 'amount': price});
    }

    if (items.isEmpty) return;

    const convenienceFee = 450.0;
    const platformFee    = 10.0;
    final subtotal       = requirementCost + convenienceFee + platformFee;
    final gstAmount      = subtotal * 0.18;
    final total          = subtotal + gstAmount;

    items.addAll([
      {'label': 'Convenience Fee', 'amount': convenienceFee},
      {'label': 'Platform Fee',    'amount': platformFee},
      {'label': 'GST (18%)',       'amount': gstAmount},
    ]);

    setState(() {
      _lineItems      = items;
      _computedTotal  = total;
    });
  }

  Future<void> _accept() async {
    setState(() => _accepting = true);
    try {
      await ApiService.acceptBooking(
          widget.booking.id, Session.photographerId!, Session.photographerName!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking accepted! Customer has been notified.'),
            backgroundColor: AppColors.acceptGreen,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  Future<void> _reject() async {
    setState(() => _rejecting = true);
    try {
      await ApiService.rejectBooking(widget.booking.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _rejecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Booking Details', showBack: true),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCustomerCard(b),
                  const SizedBox(height: 14),
                  _buildSection('Shoot Details', [
                    _detail(Icons.calendar_today_outlined, 'Date', b.shootDate),
                    _detail(Icons.access_time_outlined, 'Time', b.shootTime ?? '—'),
                    _detail(Icons.location_on_outlined, 'Location', b.shootAddress ?? '—'),
                  ]),
                  const SizedBox(height: 14),
                  _buildRequirements(b.requirements),
                  const SizedBox(height: 14),
                  _buildBill(b),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          if (_isPending) _buildCta(),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(BookingModel b) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.buttonGreen.withValues(alpha: 0.15),
            child: Text(
              b.customerName.isNotEmpty ? b.customerName[0].toUpperCase() : '?',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: AppColors.buttonGreen),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.customerName,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                Text(b.customerPhone,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                Text(b.category,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          StatusBadge(status: b.status),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textHint),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textHint)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequirements(List<String> reqs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Requirements',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          ...reqs.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 15, color: AppColors.buttonGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(r,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildBill(BookingModel b) {
    final storedItems = b.lineItems;
    final displayItems = storedItems.isNotEmpty
        ? storedItems
        : _lineItems.isNotEmpty
            ? _lineItems
            : <Map<String, dynamic>>[];
    final displayTotal = storedItems.isNotEmpty
        ? b.total
        : _lineItems.isNotEmpty
            ? _computedTotal
            : b.total;

    final noPricing = displayItems.isEmpty && b.total <= 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Amount',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Text(
                noPricing
                    ? 'Pricing not configured'
                    : '₹${displayTotal.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: noPricing ? AppColors.textSecondary : AppColors.text151,
                ),
              ),
            ],
          ),
          if (!noPricing)
            GestureDetector(
              onTap: () => _showBillBreakdown(displayItems, displayTotal, b),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'View Breakdown',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showBillBreakdown(
      List<Map<String, dynamic>> items, double total, BookingModel b) {
    final feeLabels = {'Convenience Fee', 'Platform Fee', 'GST (18%)'};
    final serviceItems =
        items.where((i) => !feeLabels.contains(i['label'])).toList();
    final feeItems =
        items.where((i) => feeLabels.contains(i['label'])).toList();

    // Fallback to booking-stored values when no computed items
    final List<Map<String, dynamic>> fallbackServices = items.isEmpty
        ? [
            {'label': 'Service Cost', 'amount': b.requirementCost},
          ]
        : serviceItems;
    final List<Map<String, dynamic>> fallbackFees = items.isEmpty
        ? [
            {'label': 'Convenience Fee', 'amount': b.convenienceFee},
            {'label': 'Platform Fee', 'amount': b.platformFee},
            {'label': 'GST (${b.gstPercent.toInt()}%)', 'amount': b.gstAmount},
          ]
        : feeItems;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 16, 24, MediaQuery.of(ctx).padding.bottom + 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Bill Breakdown',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            for (final item in fallbackServices)
              _billRow(
                item['label'] as String,
                '₹${((item['amount'] as num).toDouble()).toStringAsFixed(0)}',
              ),
            const Divider(color: AppColors.divider, height: 24),
            for (final item in fallbackFees)
              _billRow(
                item['label'] as String,
                '₹${((item['amount'] as num).toDouble()).toStringAsFixed(0)}',
              ),
            const Divider(color: AppColors.divider, height: 24),
            _billRow('Total', '₹${total.toStringAsFixed(0)}', bold: true),
          ],
        ),
      ),
    );
  }

  Widget _billRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 14 : 13,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: bold ? AppColors.text151 : AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }

  Widget _buildCta() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, -4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: PrimaryButton(
              label: 'Reject',
              color: AppColors.rejectRed,
              loading: _rejecting,
              onPressed: _reject,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: 'Accept',
              loading: _accepting,
              onPressed: _accept,
            ),
          ),
        ],
      ),
    );
  }
}
