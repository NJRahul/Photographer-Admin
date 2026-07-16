import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});
  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 3, vsync: this);
  List<BookingModel> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.fetchBookings(Session.photographerId ?? '');
      if (mounted) setState(() { _bookings = list; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<BookingModel> _filter(BookingStatus s) =>
      _bookings.where((b) => b.status == s).toList();

  List<BookingModel> get _openJobs => _bookings
      .where((b) =>
          b.status == BookingStatus.accepted ||
          b.status == BookingStatus.confirmed ||
          b.status == BookingStatus.started)
      .toList();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Blue header ─────────────────────────────────────────────────
          _buildHeader(top),
          // ── Tabs bar ────────────────────────────────────────────────────
          _buildTabBar(),
          // ── Tab content ─────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : TabBarView(
                    controller: _tab,
                    children: [
                      _JobList(jobs: _openJobs),
                      _JobList(jobs: _filter(BookingStatus.completed)),
                      _JobList(jobs: _filter(BookingStatus.rejected)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double top) {
    return Container(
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
            const Text('Jobs',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  color: Colors.white,
                )),
            const Spacer(),
            Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                Positioned(
                  right: 0, top: 0,
                  child: Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      height: 52,
      color: Colors.white,
      child: Row(
        children: [
          _TabItem(label: 'Open',     index: 0, controller: _tab),
          Container(width: 1, height: 14, color: AppColors.inputBorder),
          _TabItem(label: 'Closed',   index: 1, controller: _tab),
          Container(width: 1, height: 14, color: AppColors.inputBorder),
          _TabItem(label: 'Rejected', index: 2, controller: _tab),
        ],
      ),
    );
  }
}

// ─── Tab label with active underline pill ─────────────────────────────────────

class _TabItem extends StatefulWidget {
  final String label;
  final int index;
  final TabController controller;
  const _TabItem({required this.label, required this.index, required this.controller});

  @override
  State<_TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<_TabItem> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() { if (mounted) setState(() {}); });
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.controller.index == widget.index;
    return Expanded(
      child: GestureDetector(
        onTap: () => widget.controller.animateTo(widget.index),
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: active ? AppColors.primary : AppColors.text84,
                  )),
              if (active)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 60,
                      height: 3,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(23),
                          topRight: Radius.circular(23),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Scrollable job list for each tab ─────────────────────────────────────────

class _JobList extends StatelessWidget {
  final List<BookingModel> jobs;
  const _JobList({required this.jobs});

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return const Center(
        child: Text('No jobs here.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: AppColors.text84,
            )),
      );
    }

    // Group by date label
    final groups = <String, List<BookingModel>>{};
    final today    = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));

    for (final b in jobs) {
      String label;
      try {
        final d = DateTime.parse(b.shootDate);
        if (d.year == today.year && d.month == today.month && d.day == today.day) {
          label = 'Today';
        } else if (d.year == tomorrow.year && d.month == tomorrow.month && d.day == tomorrow.day) {
          label = 'Tomorrow';
        } else {
          label = b.shootDate;
        }
      } catch (_) {
        label = b.shootDate;
      }
      (groups[label] ??= []).add(b);
    }

    return RefreshIndicator(
      onRefresh: () async {},
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: groups.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(entry.key,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: AppColors.text151,
                    )),
              ),
              ...entry.value.map((b) => _JobCard(
                    booking: b,
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.jobDetail, arguments: b),
                  )),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─── Individual job card ──────────────────────────────────────────────────────

class _JobCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;
  const _JobCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(booking.customerName,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.text151,
                          )),
                    ),
                    const SizedBox(width: 8),
                    _CategoryBadge(booking.category),
                  ],
                ),
                const SizedBox(height: 2),
                const Text('Shoot on:',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.text84)),
                const SizedBox(height: 2),
                Row(children: [
                  Expanded(
                    child: Text('${booking.shootDate}${booking.shootTime != null ? ' • ${booking.shootTime}' : ''}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: AppColors.text5a,
                        )),
                  ),
                  GestureDetector(
                    onTap: onTap,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('View Details',
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.primary)),
                        Icon(Icons.chevron_right, size: 14, color: AppColors.primary),
                      ],
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String label;
  const _CategoryBadge(this.label);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: AppColors.badgeBg, borderRadius: BorderRadius.circular(10)),
      child: Text(label,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.primary)),
    );
  }
}
