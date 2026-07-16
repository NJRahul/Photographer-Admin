import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';

class EnterOtpScreen extends StatefulWidget {
  const EnterOtpScreen({super.key});
  @override
  State<EnterOtpScreen> createState() => _EnterOtpScreenState();
}

class _EnterOtpScreenState extends State<EnterOtpScreen> {
  final _otpCtrl = TextEditingController();
  bool _loading = false;
  bool _canResend = false;
  int _secondsLeft = 30;
  Timer? _timer;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() { _secondsLeft = 30; _canResend = false; });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft == 0) {
        t.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _resend() async {
    if (!_canResend) return;
    final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
    _otpCtrl.clear();
    try {
      final data = await ApiService.sendOtp(email);
      if (!mounted) return;
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Your OTP is: ${data['otp']}'),
        duration: const Duration(seconds: 15),
        backgroundColor: AppColors.primary,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    }
  }

  Future<void> _confirm() async {
    final otp = _otpCtrl.text.trim();
    if (otp.isEmpty) {
      setState(() => _error = 'Please enter the OTP');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
    try {
      await ApiService.verifyOtp(email, otp);
      if (!mounted) return;
      Navigator.pushNamed(context, AppRoutes.createNewPassword, arguments: email);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: top + 131,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3E93E8), Color(0xFF1A65C0)],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, top + 52, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Enter OTP',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: Colors.white,
                          height: 1.5,
                        )),
                    SizedBox(height: 2),
                    Text('OTP has been sent to your registered email ID',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: Colors.white,
                        )),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  _OtpField(controller: _otpCtrl),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Resend OTP in  ',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.text5a,
                              fontSize: 12)),
                      if (!_canResend)
                        Text(
                          '0:${_secondsLeft.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.text2c,
                              fontSize: 12,
                              fontWeight: FontWeight.w500),
                        ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _canResend ? _resend : null,
                        child: Text('Resend',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: _canResend ? AppColors.primary : AppColors.text84,
                            )),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                          fontFamily: 'Poppins',
                        )),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _confirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Confirm',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                color: Colors.white,
                              )),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text('Go Back',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AppColors.primary,
                          )),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpField extends StatelessWidget {
  final TextEditingController controller;
  const _OtpField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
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
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 14, color: AppColors.text2c),
            decoration: const InputDecoration(
              hintText: 'Enter OTP',
              hintStyle: TextStyle(
                  fontFamily: 'Poppins', fontSize: 14, color: AppColors.textHint),
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
        Positioned(
          left: 10,
          top: 2,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: const Text('Enter OTP',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  color: AppColors.text5a,
                )),
          ),
        ),
      ],
    );
  }
}
