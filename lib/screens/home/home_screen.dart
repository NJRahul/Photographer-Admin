import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<BookingModel> _bookings = [];
  bool _loading = true;
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDay  = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.fetchBookings(Session.photographerId ?? '');
      if (mounted) setState(() { _bookings = list; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // All pending requests, newest first
  List<BookingModel> get _pendingOffers =>
      _bookings.where((b) => b.status == BookingStatus.requested).toList();

  // Accepted/started bookings for today
  List<BookingModel> get _todayJobs {
    final today = DateTime.now();
    return _bookings.where((b) {
      if (b.status != BookingStatus.accepted && b.status != BookingStatus.started) return false;
      try {
        final d = DateTime.parse(b.shootDate);
        return d.year == today.year && d.month == today.month && d.day == today.day;
      } catch (_) { return false; }
    }).toList();
  }

  // Dates that have bookings (for calendar highlights)
  Set<String> get _bookedDates {
    return _bookings
        .where((b) => b.status == BookingStatus.accepted || b.status == BookingStatus.started)
        .map((b) => b.shootDate)
        .toSet();
  }

  Future<void> _accept(BookingModel b) async {
    try {
      await ApiService.acceptBooking(b.id, Session.photographerId!, Session.photographerName!);
      _load();
    } catch (e) {
      if (mounted) _showSnack(e.toString());
    }
  }

  Future<void> _reject(BookingModel b) async {
    try {
      await ApiService.rejectBooking(b.id);
      _load();
    } catch (e) {
      if (mounted) _showSnack(e.toString());
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final name = Session.photographerName ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'R';
    final imgUrl = Session.profile?['imageUrl'] as String?;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // ── Blue header ──────────────────────────────────────────────
            SliverToBoxAdapter(child: _buildHeader(top, name, initial, imgUrl)),

            if (_loading)
              const SliverToBoxAdapter(
                  child: Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CircularProgressIndicator(color: AppColors.primary))))
            else ...[
              // ── Recent booking requests ──────────────────────────────────
              if (_pendingOffers.isNotEmpty)
                SliverToBoxAdapter(child: _buildRecentRequests()),

              // ── Calendar section ─────────────────────────────────────────
              SliverToBoxAdapter(child: _buildCalendarSection()),

              // ── Accepted jobs today ──────────────────────────────────────
              SliverToBoxAdapter(child: _buildTodayJobsSection()),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(double top, String name, String initial, String? imgUrl) {
    final pendingCount = _bookings.where((b) => b.status == BookingStatus.requested).length;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3E93E8), Color(0xFF1A65C0)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(right: -30, top: -20,
            child: Opacity(opacity: 0.10,
              child: Container(width: 180, height: 180,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)))),
          Positioned(right: 20, top: 10,
            child: Opacity(opacity: 0.08,
              child: Container(width: 120, height: 120,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)))),
          Padding(
            padding: EdgeInsets.fromLTRB(16, top + 20, 16, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Brand image avatar — taps to profile
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.profile).then((_) => _load()),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundImage: (imgUrl != null && imgUrl.isNotEmpty)
                        ? NetworkImage(imgUrl) : null,
                    backgroundColor: Colors.white,
                    child: (imgUrl == null || imgUrl.isEmpty)
                        ? Text(initial,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ))
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name.isEmpty ? 'Welcome' : name,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: Colors.white,
                          )),
                      Text(Session.profile?['contactPerson'] as String? ?? 'Photographer Studio',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: Colors.white70,
                          )),
                    ],
                  ),
                ),
                // Notification bell — taps to show all pending requests
                GestureDetector(
                  onTap: () => _showNotifications(),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_outlined, color: Colors.white, size: 26),
                      if (pendingCount > 0)
                        Positioned(
                          right: -2, top: -2,
                          child: Container(
                            width: 16, height: 16,
                            decoration: const BoxDecoration(
                                color: Colors.red, shape: BoxShape.circle),
                            child: Center(
                              child: Text('$pendingCount',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Recent booking requests section (up to 2 shown, rest via notification bell)
  Widget _buildRecentRequests() {
    final recent = _pendingOffers.take(2).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('New Requests',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: AppColors.text151)),
            const Spacer(),
            if (_pendingOffers.length > 2)
              GestureDetector(
                onTap: _showNotifications,
                child: Text('View all (${_pendingOffers.length})',
                    style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 12, color: AppColors.primary)),
              ),
          ]),
          const SizedBox(height: 10),
          ...recent.map((b) => _buildJobOfferCard(b)),
        ],
      ),
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, scroll) => Column(
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                const Text('Pending Requests',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10)),
                  child: Text('${_pendingOffers.length}',
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _pendingOffers.isEmpty
                  ? const Center(
                      child: Text('No pending requests',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.text84)))
                  : ListView.builder(
                      controller: scroll,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: _pendingOffers.length,
                      itemBuilder: (_, i) =>
                          _NotificationCard(
                            booking: _pendingOffers[i],
                            onAccept: () {
                              Navigator.pop(ctx);
                              _accept(_pendingOffers[i]);
                            },
                            onReject: () {
                              Navigator.pop(ctx);
                              _reject(_pendingOffers[i]);
                            },
                            onView: () {
                              Navigator.pop(ctx);
                              Navigator.pushNamed(context, AppRoutes.requestDetail,
                                  arguments: _pendingOffers[i]).then((_) => _load());
                            },
                          ),
                    ),
            ),
          ],
        ),
      ),
    ).then((_) => _load());
  }

  Widget _buildJobOfferCard(BookingModel b) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Text(
                        b.selectedServices.isNotEmpty
                            ? b.selectedServices
                                .map((s) => s['name'] as String? ?? '')
                                .where((n) => n.isNotEmpty)
                                .join(', ')
                            : b.customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: AppColors.text151)),
                  ),
                  const SizedBox(width: 8),
                  _CategoryBadge(b.category),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.person_outline, size: 12, color: AppColors.text84),
                  const SizedBox(width: 4),
                  Text(b.customerName,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.text84)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.text84),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('${b.shootDate}${b.shootTime != null ? '  •  ${b.shootTime}' : ''}',
                        style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 11, color: AppColors.text5a)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.requestDetail, arguments: b)
                        .then((_) => _load()),
                    child: const Text('View Details',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.primary)),
                  ),
                  const Icon(Icons.chevron_right, size: 13, color: AppColors.primary),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _reject(b),
                  child: Container(
                    height: 38,
                    decoration: BoxDecoration(
                        color: const Color(0xFFF6F6F6),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Center(
                        child: Text('Reject',
                            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 12, color: AppColors.rejectRed))),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => _accept(b),
                  child: Container(
                    height: 38,
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8)),
                    child: const Center(
                        child: Text('Accept',
                            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white))),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // Calendar section
  Widget _buildCalendarSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Job Calendar',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: AppColors.text151,
                  )),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.jobs)
                    .then((_) => _load()),
                child: const Text('View All Jobs',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.primary,
                    )),
              ),
              const Icon(Icons.chevron_right, size: 16, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: _MonthCalendar(
              focusedMonth: _focusedMonth,
              selectedDay: _selectedDay,
              bookedDates: _bookedDates,
              onDaySelected: (d) => setState(() => _selectedDay = d),
              onMonthChanged: (m) => setState(() => _focusedMonth = m),
            ),
          ),
        ],
      ),
    );
  }

  // Today's accepted jobs list
  Widget _buildTodayJobsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: const TextSpan(
              style: TextStyle(fontFamily: 'Poppins', fontSize: 14),
              children: [
                TextSpan(
                    text: 'Accepted Jobs ',
                    style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.text2c)),
                TextSpan(
                    text: '(Today)',
                    style: TextStyle(color: AppColors.text84)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (_todayJobs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No accepted jobs for today.',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.text84)),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                children: List.generate(_todayJobs.length, (i) {
                  final b = _todayJobs[i];
                  return Column(
                    children: [
                      _JobRow(
                        booking: b,
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.jobDetail, arguments: b),
                      ),
                      if (i < _todayJobs.length - 1)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                    ],
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

}

// ─── Month Calendar Widget ─────────────────────────────────────────────────────

class _MonthCalendar extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDay;
  final Set<String> bookedDates;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onMonthChanged;

  const _MonthCalendar({
    required this.focusedMonth,
    required this.selectedDay,
    required this.bookedDates,
    required this.onDaySelected,
    required this.onMonthChanged,
  });

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _monthNames = [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    // First day of month
    final first = DateTime(focusedMonth.year, focusedMonth.month, 1);
    // Monday=0 offset
    final startOffset = (first.weekday - 1) % 7;
    final daysInMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final daysInPrev  = DateTime(focusedMonth.year, focusedMonth.month, 0).day;

    // Build full 6×7 grid
    final cells = <_CalCell>[];
    for (int i = 0; i < startOffset; i++) {
      cells.add(_CalCell(
          date: DateTime(focusedMonth.year, focusedMonth.month - 1, daysInPrev - startOffset + 1 + i),
          isOtherMonth: true));
    }
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(_CalCell(date: DateTime(focusedMonth.year, focusedMonth.month, d)));
    }
    while (cells.length < 35) {
      final extra = cells.length - startOffset - daysInMonth + 1;
      cells.add(_CalCell(
          date: DateTime(focusedMonth.year, focusedMonth.month + 1, extra),
          isOtherMonth: true));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month header
          Row(
            children: [
              Text('${_monthNames[focusedMonth.month]} ${focusedMonth.year}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 18,
                    color: AppColors.primary,
                  )),
              const Spacer(),
              _NavBtn(
                  icon: Icons.chevron_left,
                  onTap: () => onMonthChanged(DateTime(focusedMonth.year, focusedMonth.month - 1))),
              const SizedBox(width: 4),
              _NavBtn(
                  icon: Icons.chevron_right,
                  onTap: () => onMonthChanged(DateTime(focusedMonth.year, focusedMonth.month + 1))),
            ],
          ),
          const SizedBox(height: 12),
          // Day labels
          Row(
            children: _dayLabels.map((d) => Expanded(
              child: Center(
                child: Text(d,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.text2c,
                    )),
              ),
            )).toList(),
          ),
          const SizedBox(height: 4),
          // Date grid
          ...List.generate((cells.length / 7).ceil(), (row) {
            return Row(
              children: List.generate(7, (col) {
                final idx = row * 7 + col;
                if (idx >= cells.length) return const Expanded(child: SizedBox(height: 40));
                final cell = cells[idx];
                final d = cell.date;
                final isToday = d.year == today.year && d.month == today.month && d.day == today.day;
                final isSelected = d.year == selectedDay.year && d.month == selectedDay.month && d.day == selectedDay.day;
                final hasBooking = bookedDates.contains(
                    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');

                Color? bgColor;
                Color textColor = cell.isOtherMonth ? const Color(0xFFAAAAAA) : AppColors.text2c;
                FontWeight fw = FontWeight.w400;

                if (isSelected && !cell.isOtherMonth) {
                  bgColor = AppColors.primary;
                  textColor = Colors.white;
                  fw = FontWeight.w700;
                } else if (isToday && !cell.isOtherMonth) {
                  bgColor = AppColors.badgeBg;
                  textColor = AppColors.primary;
                  fw = FontWeight.w600;
                } else if (hasBooking && !cell.isOtherMonth) {
                  bgColor = AppColors.badgeBg;
                }

                return Expanded(
                  child: GestureDetector(
                    onTap: cell.isOtherMonth ? null : () => onDaySelected(d),
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.all(1),
                      decoration: bgColor != null
                          ? BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(10))
                          : null,
                      child: Center(
                        child: Text('${d.day}',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: fw,
                              color: textColor,
                            )),
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}

class _CalCell {
  final DateTime date;
  final bool isOtherMonth;
  const _CalCell({required this.date, this.isOtherMonth = false});
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.badgeBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: AppColors.primary),
      ),
    );
  }
}

// ─── Shared job row card ───────────────────────────────────────────────────────

class _JobRow extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;
  const _JobRow({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Camera icon avatar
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
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.text84,
                    )),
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

// ─── Notification card (used in the pending requests bottom sheet) ─────────────

class _NotificationCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onView;

  const _NotificationCard({
    required this.booking,
    required this.onAccept,
    required this.onReject,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(
                b.selectedServices.isNotEmpty
                    ? b.selectedServices.map((s) => s['name'] as String? ?? '').where((n) => n.isNotEmpty).join(', ')
                    : b.customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.text151)),
          ),
          const SizedBox(width: 8),
          _CategoryBadge(b.category),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.person_outline, size: 12, color: AppColors.text84),
          const SizedBox(width: 4),
          Text(b.customerName, style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.text84)),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.calendar_today_outlined, size: 11, color: AppColors.text84),
          const SizedBox(width: 4),
          Expanded(
            child: Text('${b.shootDate}${b.shootTime != null ? '  •  ${b.shootTime}' : ''}',
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.text5a)),
          ),
          GestureDetector(
            onTap: onView,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Details', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.primary)),
                Icon(Icons.chevron_right, size: 13, color: AppColors.primary),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: onReject,
              child: Container(
                height: 34,
                decoration: BoxDecoration(color: const Color(0xFFF6F6F6), borderRadius: BorderRadius.circular(8)),
                child: const Center(child: Text('Reject', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 12, color: AppColors.rejectRed))),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: onAccept,
              child: Container(
                height: 34,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                child: const Center(child: Text('Accept', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white))),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}

// ─── Category badge pill ──────────────────────────────────────────────────────

class _CategoryBadge extends StatelessWidget {
  final String label;
  const _CategoryBadge(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.badgeBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            color: AppColors.primary,
          )),
    );
  }
}
