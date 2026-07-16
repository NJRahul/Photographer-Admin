import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../theme/app_colors.dart';

class JobDetailScreen extends StatefulWidget {
  final BookingModel booking;
  const JobDetailScreen({super.key, required this.booking});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  late BookingModel _booking;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  Color get _statusColor {
    switch (_booking.status) {
      case BookingStatus.requested:  return const Color(0xFFFF8C00);
      case BookingStatus.accepted:   return AppColors.primary;
      case BookingStatus.confirmed:  return AppColors.acceptGreen;
      case BookingStatus.started:    return AppColors.primary;
      case BookingStatus.completed:  return const Color(0xFF22C55E);
      case BookingStatus.rejected:
      case BookingStatus.cancelled:  return AppColors.error;
    }
  }

  Future<void> _accept() async {
    setState(() => _loading = true);
    try {
      final updated = await ApiService.acceptBooking(
          _booking.id, Session.photographerId!, Session.photographerName!);
      if (mounted) {
        setState(() { _booking = updated; _loading = false; });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job accepted!')));
      }
    } catch (e) {
      if (mounted) { setState(() => _loading = false); _showSnack(e.toString()); }
    }
  }

  Future<void> _reject() async {
    setState(() => _loading = true);
    try {
      final updated = await ApiService.rejectBooking(_booking.id);
      if (mounted) {
        setState(() { _booking = updated; _loading = false; });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job rejected.')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) { setState(() => _loading = false); _showSnack(e.toString()); }
    }
  }

  Future<void> _cancelJob() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Cancel Job', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: const Text('Are you sure you want to cancel this job?', style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes, Cancel', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _loading = true);
    try {
      await ApiService.rejectBooking(_booking.id);
      if (mounted) { Navigator.pop(context, true); }
    } catch (e) {
      if (mounted) { setState(() => _loading = false); _showSnack(e.toString()); }
    }
  }

  Future<void> _startJob() async {
    setState(() => _loading = true);
    String otp;
    try {
      otp = await ApiService.sendStartOtp(_booking.id);
    } catch (e) {
      if (mounted) { setState(() => _loading = false); _showSnack(e.toString()); }
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Customer OTP: $otp (share with customer)'),
      duration: const Duration(seconds: 15),
      backgroundColor: AppColors.primary,
    ));
    _showOtpSheet('Start the Job', 'Enter Start OTP', (enteredOtp) async {
      final updated = await ApiService.verifyStartOtp(_booking.id, enteredOtp);
      if (mounted) {
        setState(() => _booking = updated);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job started!')));
      }
    });
  }

  Future<void> _endJob() async {
    setState(() => _loading = true);
    String otp;
    try {
      otp = await ApiService.sendEndOtp(_booking.id);
    } catch (e) {
      if (mounted) { setState(() => _loading = false); _showSnack(e.toString()); }
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Customer OTP: $otp (share with customer)'),
      duration: const Duration(seconds: 15),
      backgroundColor: AppColors.primary,
    ));
    _showOtpSheet('End the Job', 'Enter End OTP', (enteredOtp) async {
      final updated = await ApiService.verifyEndOtp(_booking.id, enteredOtp);
      if (mounted) {
        setState(() => _booking = updated);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job completed!')));
      }
    });
  }

  void _showOtpSheet(String title, String label, Future<void> Function(String) onVerify) {
    final ctrl = TextEditingController();
    bool sheetLoading = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 24, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 20),
              Text(title,
                  style: const TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                    fontSize: 18, color: AppColors.text151,
                  )),
              const SizedBox(height: 20),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 47,
                    margin: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.inputBorder),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: ctrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.text2c),
                      decoration: InputDecoration(
                        hintText: label,
                        hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.text84),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10, top: 2,
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(label,
                          style: const TextStyle(
                            fontFamily: 'Poppins', fontWeight: FontWeight.w500,
                            fontSize: 12, color: AppColors.text5a,
                          )),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: sheetLoading ? null : () async {
                    if (ctrl.text.trim().isEmpty) return;
                    setSt(() => sheetLoading = true);
                    try {
                      await onVerify(ctrl.text.trim());
                      if (ctx.mounted) Navigator.pop(ctx);
                    } catch (e) {
                      setSt(() => sheetLoading = false);
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text(e.toString()),
                                backgroundColor: AppColors.error));
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: sheetLoading
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(title,
                          style: const TextStyle(fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCostBreakup() {
    final b = _booking;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Cost Breakup',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                    fontSize: 16, color: AppColors.text151)),
            const SizedBox(height: 16),
            if (b.selectedServices.isNotEmpty)
              ...b.selectedServices.map((s) {
                final name = s['name'] ?? '';
                final hours = s['hours'] ?? 1;
                final num = s['numProviders'] ?? 1;
                final li = (b.lineItems.isNotEmpty)
                    ? b.lineItems.firstWhere((l) => (l['label'] as String).startsWith(name),
                        orElse: () => <String, dynamic>{})
                    : <String, dynamic>{};
                final amt = li['amount'] ?? 0;
                return _breakupRow('$name (${hours}h × $num)', '₹${amt.toStringAsFixed(0)}');
              })
            else
              _breakupRow('Requirements', '₹${b.requirementCost.toStringAsFixed(0)}'),
            if (b.selectedAddons.isNotEmpty)
              ...b.selectedAddons.map((a) {
                final name = a['name'] ?? '';
                final li = b.lineItems.firstWhere((l) => l['label'] == name,
                    orElse: () => <String, dynamic>{});
                final amt = li['amount'] ?? 0;
                return _breakupRow(name, '₹${amt.toStringAsFixed(0)}');
              }),
            _breakupRow('Convenience Fee', '₹${b.convenienceFee.toStringAsFixed(0)}'),
            _breakupRow('Platform Fee', '₹${b.platformFee.toStringAsFixed(0)}'),
            _breakupRow('GST (${b.gstPercent.toStringAsFixed(0)}%)',
                '₹${(b.gstAmount > 0 ? b.gstAmount : (b.requirementCost + b.convenienceFee) * b.gstPercent / 100).toStringAsFixed(0)}'),
            const Divider(),
            _breakupRow('Total', '₹${b.total.toStringAsFixed(0)}', bold: true),
          ],
        ),
      ),
    );
  }

  Widget _breakupRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontFamily: 'Poppins',
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      fontSize: 13,
      color: bold ? AppColors.text151 : AppColors.text2c,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [Text(label, style: style), const Spacer(), Text(value, style: style)]),
    );
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final b = _booking;
    final headerTitle = b.status == BookingStatus.requested ? 'Job Offer' : 'Jobs';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Header ─────────────────────────────────────────────────────
          Container(
            height: top + 97,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3E93E8), Color(0xFF1A65C0)],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(9, top + 43, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 8),
                  Text(headerTitle,
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontWeight: FontWeight.w500,
                        fontSize: 18, color: Colors.white,
                      )),
                  const Spacer(),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                      Positioned(
                        right: 0, top: 0,
                        child: Container(width: 8, height: 8,
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Content ─────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: _buildCard(b),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BookingModel b) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildClientHeader(b),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
          _buildShootDetails(b),
          const SizedBox(height: 8),
          _buildRequirements(b),
          _buildStatusAndCost(b),
          _buildButtons(b),
        ],
      ),
    );
  }

  Widget _buildClientHeader(BookingModel b) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.customerName,
                    style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 14, color: AppColors.text151)),
                const SizedBox(height: 2),
                Text('Booking ID: ${b.id.length > 8 ? b.id.substring(b.id.length - 8) : b.id}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Color(0xFF808080))),
                const SizedBox(height: 4),
                Text('Booked on: ${b.bookedOn ?? b.shootDate}',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text2c)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.badgeBg, borderRadius: BorderRadius.circular(10)),
            child: Text(b.category,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildShootDetails(BookingModel b) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Shoot Details',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                    fontSize: 12, color: AppColors.text2c)),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(b.shootDate, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text2c)),
                if (b.shootTime != null) ...[
                  const SizedBox(width: 24),
                  const Icon(Icons.access_time, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(b.shootTime!, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text2c)),
                ],
              ],
            ),
            if (b.shootAddress != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(padding: EdgeInsets.only(top: 1),
                      child: Icon(Icons.location_on, size: 16, color: AppColors.primary)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b.shootAddress!,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text2c))),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(b.customerPhone.isNotEmpty ? b.customerPhone : '+91 —',
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text2c)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequirements(BookingModel b) {
    if (b.requirements.isEmpty) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Requirements',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                    fontSize: 12, color: AppColors.text2c)),
            const SizedBox(height: 8),
            ...b.requirements.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(padding: EdgeInsets.only(top: 5),
                      child: CircleAvatar(radius: 3, backgroundColor: AppColors.text2c)),
                  const SizedBox(width: 9),
                  Expanded(child: Text(r,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text2c))),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusAndCost(BookingModel b) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              const Text('Job Status: ',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text151)),
              Text(b.statusLabel,
                  style: TextStyle(
                    fontFamily: 'Poppins', fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500, fontSize: 12, color: _statusColor,
                  )),
            ],
          ),
          if (b.total > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Total Job Cost:',
                    style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                        fontSize: 14, color: AppColors.text2c)),
                const Spacer(),
                Text('₹${b.total.toStringAsFixed(0)}',
                    style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700,
                        fontSize: 16, color: AppColors.text151)),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: _showCostBreakup,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('View Breakup',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.primary)),
                    Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildButtons(BookingModel b) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    switch (b.status) {
      case BookingStatus.requested:
        return _buildAcceptRejectButtons();
      case BookingStatus.accepted:
      case BookingStatus.confirmed:
        return _buildStartCancelButtons();
      case BookingStatus.started:
        return _buildEndCancelButtons();
      case BookingStatus.completed:
        return _buildCompletedSection();
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return _buildStatusBar(b.statusLabel);
    }
  }

  Widget _buildAcceptRejectButtons() {
    return Column(
      children: [
        _solidBtn('Accept', _accept),
        _outlineBtn('Reject', _reject),
      ],
    );
  }

  Widget _buildStartCancelButtons() {
    return Column(
      children: [
        _solidBtn('Start the Job', _startJob),
        _outlineBtn('Cancel the Job', _cancelJob),
      ],
    );
  }

  Widget _buildEndCancelButtons() {
    return Column(
      children: [
        _solidBtn('End the Job', _endJob),
        _outlineBtn('Cancel the Job', _cancelJob),
      ],
    );
  }

  Widget _buildCompletedSection() {
    return Column(
      children: [
        // Feedback row
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text('Feedback',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 14,
                        color: AppColors.primary, fontWeight: FontWeight.w500)),
                Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.primary),
              ],
            ),
          ),
        ),
        // Download Invoice button
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invoice download coming soon'))),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Download Invoice',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500,
                      fontSize: 14, color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBar(String label) {
    return Container(
      width: double.infinity,
      height: 45,
      decoration: const BoxDecoration(
        color: Color(0xFFF0F0F0),
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
      ),
      alignment: Alignment.center,
      child: Text(label,
          style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500,
              fontSize: 12, color: AppColors.text84)),
    );
  }

  Widget _solidBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 45,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        decoration: BoxDecoration(
            color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
        alignment: Alignment.center,
        child: Text(label,
            style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500,
                fontSize: 14, color: Colors.white)),
      ),
    );
  }

  Widget _outlineBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 45,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500,
                fontSize: 14, color: AppColors.primary)),
      ),
    );
  }
}
