import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/media_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  Map<String, dynamic>? _profile;
  bool _loading = true;
  String? _error;

  // ── Info edit ──
  bool _editingInfo = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _contactCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _bioCtrl;
  bool _savingInfo = false;

  // ── Services ──
  List<Map<String, dynamic>> _globalServices = [];
  List<Map<String, dynamic>> _myServices     = [];
  bool _editingServices = false;
  bool _savingServices  = false;

  // ── Addons ──
  List<Map<String, dynamic>> _globalAddons = [];
  List<Map<String, dynamic>> _myAddons     = [];
  bool _editingAddons = false;
  bool _savingAddons  = false;

  // ── Portfolio ──
  bool _uploadingMedia = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 5, vsync: this);
    _nameCtrl    = TextEditingController();
    _contactCtrl = TextEditingController();
    _phoneCtrl   = TextEditingController();
    _bioCtrl     = TextEditingController();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        ApiService.fetchPhotographerProfile(Session.photographerId!),
        ApiService.fetchGlobalServices(),
        ApiService.fetchGlobalAddons(),
      ]);
      final prof     = results[0] as Map<String, dynamic>;
      final gSvcs    = results[1] as List<Map<String, dynamic>>;
      final gAddons  = results[2] as List<Map<String, dynamic>>;

      Session.updateProfile(prof);
      _populateControllers(prof);

      setState(() {
        _profile        = prof;
        _globalServices = gSvcs;
        _globalAddons   = gAddons;
        _myServices     = List<Map<String, dynamic>>.from(prof['services'] ?? []);
        _myAddons       = List<Map<String, dynamic>>.from(prof['addons']   ?? []);
        _loading        = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _populateControllers(Map<String, dynamic> p) {
    _nameCtrl.text    = p['name']          ?? '';
    _contactCtrl.text = p['contactPerson'] ?? '';
    _phoneCtrl.text   = p['phone']         ?? '';
    _bioCtrl.text     = p['bio']           ?? p['about'] ?? '';
  }

  @override
  void dispose() {
    _tabs.dispose();
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────── Actions ────────────────────────────────────────

  Future<void> _saveInfo() async {
    setState(() => _savingInfo = true);
    try {
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {
          'name':          _nameCtrl.text.trim(),
          'contactPerson': _contactCtrl.text.trim(),
          'phone':         _phoneCtrl.text.trim(),
          'bio':           _bioCtrl.text.trim(),
          'about':         _bioCtrl.text.trim(),
        },
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() { _profile = updated; _editingInfo = false; });
      _showSnack('Profile updated');
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      setState(() => _savingInfo = false);
    }
  }

  Future<void> _saveServices() async {
    setState(() => _savingServices = true);
    try {
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {'services': _myServices},
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() { _profile = updated; _editingServices = false; });
      _showSnack('Services updated');
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      setState(() => _savingServices = false);
    }
  }

  Future<void> _saveAddons() async {
    setState(() => _savingAddons = true);
    try {
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {'addons': _myAddons},
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() { _profile = updated; _editingAddons = false; });
      _showSnack('Add-ons updated');
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      setState(() => _savingAddons = false);
    }
  }

  Future<void> _uploadPhoto() async {
    final b64 = await pickMediaAsBase64(isVideo: false);
    if (b64 == null) return;
    setState(() => _uploadingMedia = true);
    try {
      final url = await ApiService.uploadMedia(b64);
      final photos = List<String>.from(_profile!['portfolioPhotos'] ?? [])..add(url);
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {'portfolioPhotos': photos},
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() => _profile = updated);
      _showSnack('Photo uploaded');
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      setState(() => _uploadingMedia = false);
    }
  }

  Future<void> _uploadVideo() async {
    final b64 = await pickMediaAsBase64(isVideo: true);
    if (b64 == null) return;
    setState(() => _uploadingMedia = true);
    try {
      final url = await ApiService.uploadMedia(b64);
      final videos = List<String>.from(_profile!['portfolioVideos'] ?? [])..add(url);
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {'portfolioVideos': videos},
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() => _profile = updated);
      _showSnack('Video uploaded');
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      setState(() => _uploadingMedia = false);
    }
  }

  Future<void> _removePhoto(String url) async {
    final photos = List<String>.from(_profile!['portfolioPhotos'] ?? [])
      ..remove(url);
    try {
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {'portfolioPhotos': photos},
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() => _profile = updated);
    } catch (e) {
      _showSnack(e.toString(), error: true);
    }
  }

  Future<void> _removeVideo(String url) async {
    final videos = List<String>.from(_profile!['portfolioVideos'] ?? [])
      ..remove(url);
    try {
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {'portfolioVideos': videos},
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() => _profile = updated);
    } catch (e) {
      _showSnack(e.toString(), error: true);
    }
  }

  void _showSnack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppColors.rejectRed : AppColors.acceptGreen,
    ));
  }

  // ─────────────────────────── Build ──────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildGradientHeader(context),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.primary)))
          else if (_error != null)
            Expanded(child: Center(child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error!, style: const TextStyle(color: AppColors.rejectRed)),
                const SizedBox(height: 12),
                TextButton(onPressed: _loadAll, child: const Text('Retry')),
              ],
            )))
          else ...[
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _buildInfoTab(),
                  _buildServicesTab(),
                  _buildAddonsTab(),
                  _buildPortfolioTab(),
                  _buildTimelineTab(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Gradient header (matches home screen style) ──────────────────────────────
  Widget _buildGradientHeader(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final p = _profile;
    final name    = p?['name']          as String? ?? Session.photographerName ?? '';
    final contact = p?['contactPerson'] as String? ?? '';
    final email   = p?['email']         as String? ?? '';
    final rating  = (p?['rating'] as num?)?.toStringAsFixed(1) ?? '—';
    final imgUrl  = p?['imageUrl']      as String?;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final bookings = (p?['totalBookings'] as num?)?.toInt() ?? 0;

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
          // Decorative circles
          Positioned(right: -30, top: -20,
            child: Opacity(opacity: 0.10,
              child: Container(width: 180, height: 180,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)))),
          Positioned(right: 20, top: 10,
            child: Opacity(opacity: 0.08,
              child: Container(width: 120, height: 120,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)))),
          // Content
          Padding(
            padding: EdgeInsets.fromLTRB(16, top + 12, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar: back + sign out
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 16),
                      ),
                    ),
                    const Expanded(
                      child: Text('My Profile',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.white,
                          )),
                    ),
                    // Sign out
                    GestureDetector(
                      onTap: () => _confirmSignOut(context),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.logout,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Profile info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 38,
                          backgroundImage: (imgUrl != null && imgUrl.isNotEmpty)
                              ? NetworkImage(imgUrl) : null,
                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                          child: (imgUrl == null || imgUrl.isEmpty)
                              ? Text(initial,
                                  style: const TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      fontFamily: 'Poppins'))
                              : null,
                        ),
                        Positioned(
                          right: 0, bottom: 0,
                          child: GestureDetector(
                            onTap: _pickAndSaveProfileImage,
                            child: Container(
                              width: 26, height: 26,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.primary, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt,
                                  size: 13, color: AppColors.primary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: Colors.white,
                              )),
                          if (contact.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(contact,
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    color: Colors.white70)),
                          ],
                          if (email.isNotEmpty) ...[
                            const SizedBox(height: 1),
                            Text(email,
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    color: Colors.white60)),
                          ],
                          const SizedBox(height: 6),
                          Row(children: [
                            const Icon(Icons.star_rounded,
                                size: 14, color: Color(0xFFFFC107)),
                            const SizedBox(width: 4),
                            Text('$rating  ·  $bookings bookings',
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    color: Colors.white70)),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(fontFamily: 'Poppins')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Session.clear();
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
            },
            child: const Text('Sign Out',
                style: TextStyle(color: AppColors.logoutRed)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndSaveProfileImage() async {
    final b64 = await pickMediaAsBase64(isVideo: false);
    if (b64 == null) return;
    setState(() => _uploadingMedia = true);
    try {
      final url = await ApiService.uploadMedia(b64);
      final updated = await ApiService.updatePhotographerProfile(
        Session.photographerId!,
        {'imageUrl': url},
        changedBy: Session.photographerName ?? '',
      );
      Session.updateProfile(updated);
      setState(() => _profile = updated);
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      setState(() => _uploadingMedia = false);
    }
  }

  // ── TabBar ──────────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      color: AppColors.white,
      child: TabBar(
        controller: _tabs,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.text84,
        indicatorColor: AppColors.primary,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
        tabs: const [
          Tab(text: 'Info'),
          Tab(text: 'Services'),
          Tab(text: 'Add-ons'),
          Tab(text: 'Portfolio'),
          Tab(text: 'Timeline'),
        ],
      ),
    );
  }

  // ── Info Tab ────────────────────────────────────────────────────────────────
  Widget _buildInfoTab() {
    final p = _profile!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        _SectionCard(
          title: 'Basic Information',
          trailing: _editingInfo
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  TextButton(
                    onPressed: () {
                      _populateControllers(_profile!);
                      setState(() => _editingInfo = false);
                    },
                    child: const Text('Cancel', style: TextStyle(color: AppColors.text84)),
                  ),
                  const SizedBox(width: 4),
                  _savingInfo
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                      : TextButton(onPressed: _saveInfo, child: const Text('Save')),
                ])
              : IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                  onPressed: () => setState(() => _editingInfo = true),
                ),
          child: Column(children: [
            _editingInfo
                ? Column(children: [
                    _Field(label: 'Studio Name', ctrl: _nameCtrl),
                    const SizedBox(height: 12),
                    _Field(label: 'Contact Person', ctrl: _contactCtrl),
                    const SizedBox(height: 12),
                    _Field(label: 'Phone', ctrl: _phoneCtrl, keyboard: TextInputType.phone),
                    const SizedBox(height: 12),
                    _Field(label: 'About / Bio', ctrl: _bioCtrl, maxLines: 3),
                  ])
                : Column(children: [
                    _InfoRow('Studio Name', p['name'] as String? ?? '—'),
                    _InfoRow('Contact Person', p['contactPerson'] as String? ?? '—'),
                    _InfoRow('Email', p['email'] as String? ?? '—'),
                    _InfoRow('Phone', p['phone'] as String? ?? '—'),
                    _InfoRow('About', p['bio'] as String? ?? p['about'] as String? ?? '—'),
                  ]),
          ]),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Specializations',
          child: Wrap(
            spacing: 8, runSpacing: 8,
            children: (List<String>.from(p['specializations'] ?? p['categories'] ?? []))
                .map((s) => _Chip(s))
                .toList(),
          ),
        ),
      ]),
    );
  }

  // ── Services Tab ────────────────────────────────────────────────────────────
  Widget _buildServicesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _SectionCard(
        title: 'Services & Pricing',
        trailing: _editingServices
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _myServices  = List<Map<String, dynamic>>.from(_profile!['services'] ?? []);
                      _editingServices = false;
                    });
                  },
                  child: const Text('Cancel', style: TextStyle(color: AppColors.text84)),
                ),
                const SizedBox(width: 4),
                _savingServices
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                    : TextButton(onPressed: _saveServices, child: const Text('Save')),
              ])
            : IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                onPressed: () => setState(() => _editingServices = true),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row header
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: Text('Service', style: TextStyle(fontSize: 11, color: AppColors.text84, fontFamily: 'Poppins', fontWeight: FontWeight.w600))),
                SizedBox(width: 80, child: Text('₹ / hr', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.text84, fontFamily: 'Poppins', fontWeight: FontWeight.w600))),
                if (true) SizedBox(width: 32),
              ]),
            ),
            const Divider(height: 1, color: AppColors.cardBorder),
            const SizedBox(height: 8),
            ..._globalServices.where((g) => g['active'] != false).map((g) {
              final id   = g['id'] as String;
              final name = g['name'] as String;
              final idx  = _myServices.indexWhere((s) => s['id'] == id);
              final enabled = idx >= 0;
              final price = enabled ? (_myServices[idx]['pricePerHour'] ?? 0) : 0;
              final priceCtrl = TextEditingController(text: enabled ? '$price' : '');

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  if (_editingServices)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (enabled) {
                            _myServices.removeWhere((s) => s['id'] == id);
                          } else {
                            _myServices.add({'id': id, 'name': name, 'pricePerHour': 0});
                          }
                        });
                      },
                      child: Container(
                        width: 18, height: 18, margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: enabled ? AppColors.primary : Colors.white,
                          border: Border.all(color: AppColors.primary),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: enabled ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                      ),
                    ),
                  Expanded(
                    child: Text(name,
                        style: TextStyle(
                            fontSize: 13, fontFamily: 'Poppins',
                            color: enabled ? AppColors.text2c : AppColors.text84)),
                  ),
                  SizedBox(
                    width: 80,
                    child: _editingServices && enabled
                        ? TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, fontFamily: 'Poppins'),
                            onChanged: (v) {
                              final i = _myServices.indexWhere((s) => s['id'] == id);
                              if (i >= 0) _myServices[i]['pricePerHour'] = double.tryParse(v) ?? 0;
                            },
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.cardBorder)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.cardBorder)),
                            ),
                          )
                        : Text(
                            enabled ? '₹$price' : '—',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13, fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                                color: enabled ? AppColors.text2c : AppColors.text84),
                          ),
                  ),
                  const SizedBox(width: 32),
                ]),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── Addons Tab ──────────────────────────────────────────────────────────────
  Widget _buildAddonsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _SectionCard(
        title: 'Add-ons & Pricing',
        trailing: _editingAddons
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _myAddons  = List<Map<String, dynamic>>.from(_profile!['addons'] ?? []);
                      _editingAddons = false;
                    });
                  },
                  child: const Text('Cancel', style: TextStyle(color: AppColors.text84)),
                ),
                const SizedBox(width: 4),
                _savingAddons
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                    : TextButton(onPressed: _saveAddons, child: const Text('Save')),
              ])
            : IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                onPressed: () => setState(() => _editingAddons = true),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: Text('Add-on', style: TextStyle(fontSize: 11, color: AppColors.text84, fontFamily: 'Poppins', fontWeight: FontWeight.w600))),
                SizedBox(width: 80, child: Text('Price (₹)', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.text84, fontFamily: 'Poppins', fontWeight: FontWeight.w600))),
                SizedBox(width: 32),
              ]),
            ),
            const Divider(height: 1, color: AppColors.cardBorder),
            const SizedBox(height: 8),
            ..._globalAddons.where((g) => g['active'] != false).map((g) {
              final id   = g['id'] as String;
              final name = g['name'] as String;
              final idx  = _myAddons.indexWhere((a) => a['id'] == id);
              final enabled = idx >= 0;
              final price = enabled ? (_myAddons[idx]['price'] ?? 0) : 0;
              final priceCtrl = TextEditingController(text: enabled ? '$price' : '');

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  if (_editingAddons)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (enabled) {
                            _myAddons.removeWhere((a) => a['id'] == id);
                          } else {
                            _myAddons.add({'id': id, 'name': name, 'price': 0});
                          }
                        });
                      },
                      child: Container(
                        width: 18, height: 18, margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: enabled ? AppColors.primary : Colors.white,
                          border: Border.all(color: AppColors.primary),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: enabled ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                      ),
                    ),
                  Expanded(
                    child: Text(name,
                        style: TextStyle(
                            fontSize: 13, fontFamily: 'Poppins',
                            color: enabled ? AppColors.text2c : AppColors.text84)),
                  ),
                  SizedBox(
                    width: 80,
                    child: _editingAddons && enabled
                        ? TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, fontFamily: 'Poppins'),
                            onChanged: (v) {
                              final i = _myAddons.indexWhere((a) => a['id'] == id);
                              if (i >= 0) _myAddons[i]['price'] = double.tryParse(v) ?? 0;
                            },
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.cardBorder)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.cardBorder)),
                            ),
                          )
                        : Text(
                            enabled ? '₹$price' : '—',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13, fontFamily: 'Poppins', fontWeight: FontWeight.w600,
                                color: enabled ? AppColors.text2c : AppColors.text84),
                          ),
                  ),
                  const SizedBox(width: 32),
                ]),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── Portfolio Tab ────────────────────────────────────────────────────────────
  Widget _buildPortfolioTab() {
    final photos = List<String>.from(_profile!['portfolioPhotos'] ?? []);
    final videos = List<String>.from(_profile!['portfolioVideos'] ?? []);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        // Photos section
        _SectionCard(
          title: 'Photos (${photos.length})',
          trailing: _uploadingMedia
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
              : IconButton(
                  icon: const Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 22),
                  onPressed: _uploadPhoto,
                ),
          child: photos.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text('No photos yet. Tap + to upload.',
                      style: TextStyle(fontSize: 12, color: AppColors.text84, fontFamily: 'Poppins'))),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, mainAxisSpacing: 6, crossAxisSpacing: 6, childAspectRatio: 1,
                  ),
                  itemCount: photos.length,
                  itemBuilder: (_, i) => Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(photos[i], fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: AppColors.background,
                                child: const Icon(Icons.broken_image_outlined, color: AppColors.text84))),
                      ),
                      Positioned(
                        top: 4, right: 4,
                        child: GestureDetector(
                          onTap: () => _confirmRemove('photo', () => _removePhoto(photos[i])),
                          child: Container(
                            width: 20, height: 20,
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.close, size: 12, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 12),
        // Videos section
        _SectionCard(
          title: 'Videos (${videos.length})',
          trailing: _uploadingMedia
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
              : IconButton(
                  icon: const Icon(Icons.video_library_outlined, color: AppColors.primary, size: 22),
                  onPressed: _uploadVideo,
                ),
          child: videos.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text('No videos yet. Tap + to upload.',
                      style: TextStyle(fontSize: 12, color: AppColors.text84, fontFamily: 'Poppins'))),
                )
              : Column(
                  children: videos.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      const Icon(Icons.play_circle_outline, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Video ${e.key + 1}',
                          style: const TextStyle(fontSize: 12, fontFamily: 'Poppins'))),
                      GestureDetector(
                        onTap: () => _confirmRemove('video', () => _removeVideo(e.value)),
                        child: const Icon(Icons.delete_outline, size: 18, color: AppColors.rejectRed),
                      ),
                    ]),
                  )).toList(),
                ),
        ),
      ]),
    );
  }

  void _confirmRemove(String type, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Remove $type'),
        content: Text('Are you sure you want to remove this $type?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () { Navigator.pop(context); onConfirm(); },
            child: const Text('Remove', style: TextStyle(color: AppColors.rejectRed)),
          ),
        ],
      ),
    );
  }

  // ── Timeline Tab ────────────────────────────────────────────────────────────
  Widget _buildTimelineTab() {
    final log = List<Map<String, dynamic>>.from(_profile!['changeLog'] ?? []);

    if (log.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No changes logged yet.\nEdits from the studio app or admin will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.text84, fontFamily: 'Poppins', height: 1.6)),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: log.length,
      separatorBuilder: (_, __) => const SizedBox(height: 0),
      itemBuilder: (_, i) {
        final entry     = log[i];
        final ts        = entry['timestamp'] as int? ?? 0;
        final source    = entry['source'] as String? ?? 'unknown';
        final changedBy = entry['changedBy'] as String? ?? '—';
        final fields    = List<String>.from(entry['fields'] ?? []);
        final dt        = DateTime.fromMillisecondsSinceEpoch(ts);
        final dateStr   = '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
        final isStudio  = source == 'studio';

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline line + dot
            Column(children: [
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(
                  color: isStudio ? AppColors.primary : AppColors.acceptGreen,
                  shape: BoxShape.circle,
                ),
              ),
              if (i < log.length - 1)
                Container(width: 2, height: 60, color: AppColors.cardBorder),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: (isStudio ? AppColors.primary : AppColors.acceptGreen).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(isStudio ? 'Studio App' : 'Admin',
                            style: TextStyle(
                                fontSize: 10, fontWeight: FontWeight.w600, fontFamily: 'Poppins',
                                color: isStudio ? AppColors.primary : AppColors.acceptGreen)),
                      ),
                      const Spacer(),
                      Text(dateStr,
                          style: const TextStyle(fontSize: 10, color: AppColors.text84, fontFamily: 'Poppins')),
                    ]),
                    const SizedBox(height: 6),
                    Text('By: $changedBy',
                        style: const TextStyle(fontSize: 11, color: AppColors.text84, fontFamily: 'Poppins')),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6, runSpacing: 4,
                      children: fields.map((f) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(_fieldLabel(f),
                            style: const TextStyle(fontSize: 11, color: AppColors.text5a, fontFamily: 'Poppins')),
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _fieldLabel(String f) {
    const map = {
      'name': 'Studio Name', 'contactPerson': 'Contact', 'phone': 'Phone',
      'bio': 'Bio', 'about': 'About', 'services': 'Services', 'addons': 'Add-ons',
      'portfolioPhotos': 'Photos', 'portfolioVideos': 'Videos', 'imageUrl': 'Profile Photo',
      'specializations': 'Specializations', 'categories': 'Categories', 'active': 'Status',
    };
    return map[f] ?? f;
  }
}

// ─── Shared inner widgets ──────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget child;
  const _SectionCard({required this.title, this.trailing, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(title, style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Poppins', color: AppColors.text2c)),
            const Spacer(),
            if (trailing != null) trailing!,
          ]),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 110,
          child: Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.text84, fontFamily: 'Poppins')),
        ),
        Expanded(
          child: Text(value,
              style: const TextStyle(fontSize: 13, color: AppColors.text2c, fontFamily: 'Poppins')),
        ),
      ]),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final TextInputType? keyboard;
  final int maxLines;
  const _Field({required this.label, required this.ctrl, this.keyboard, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 13, fontFamily: 'Poppins'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, color: AppColors.text84),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.badgeBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 11, color: AppColors.primary, fontFamily: 'Poppins')),
    );
  }
}
