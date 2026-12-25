import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pinput/pinput.dart';

import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Utils/device_id.dart';
import '../../core/Utils/pretty.dio.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../../ui/shell.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';

/// Holds the device approval code when Send OTP reports the device is not approved yet.
/// Null means the card stays hidden.
final deviceApprovalCodeProvider = StateProvider.autoDispose<String?>((ref) => null);

String? _extractDeviceApprovalCode({
  String? message,
  dynamic data,
  required String fallbackDeviceId,
}) {
  final msg = (message ?? '').toLowerCase();
  final isUnapproved =
      msg.contains('not approved') || msg.contains('approve') && msg.contains('device') || msg.contains('unapproved') || msg.contains('device approval');

  String? code;
  if (data is Map) {
    final raw = data['approval_code'] ?? data['approvalCode'] ?? data['device_approval_code'] ?? data['device_code'] ?? data['deviceCode'];
    if (raw != null && raw.toString().trim().isNotEmpty) {
      code = raw.toString().trim();
    }
  }

  if (code != null) return code;
  if (!isUnapproved) return null;

  final match = RegExp(r'\b([A-Z0-9]{3,4}-[A-Z0-9]{3,4})\b').firstMatch(message ?? '');
  if (match != null) return match.group(1);

  return fallbackDeviceId;
}

ScreenView loginScreen(BuildContext context, AppState s) => ScreenView([
      // const Hd('',),
      Align(
        alignment: Alignment.centerLeft,
        child: Transform.translate(offset: const Offset(-4, 0), child: Icon(Icons.arrow_back_ios)),
      ),
      Display('Welcome back', margin: const EdgeInsets.only(top: 20, bottom: 8)),
      const Muted(
        'Sign in with the mobile number registered with Vishal Optical.',
        small: false,
        margin: EdgeInsets.only(bottom: 22),
      ),
      LoginForm(s: s),
    ], foot: LoginFooterButton(s: s));

Future<void> _handleVerifyOtp(
  BuildContext context,
  WidgetRef ref,
  AppState s,
) async {
  final mobile = s.loginMobile.trim().replaceAll(RegExp(r'\s+'), '');
  final otp = s.loginCode.trim();

  if (otp.isEmpty) {
    s.toast('Please enter the OTP');
    return;
  }
  if (otp.length < 6) {
    s.toast('Please enter the complete 6-digit OTP');
    return;
  }

  s.showLoader('Verifying code...', null);
  try {
    final deviceId = await DeviceHelper.getDeviceId();
    final deviceName = await DeviceHelper.getDeviceName();
    final platform = DeviceHelper.getPlatform();

    final service = ref.read(authServiceProvider);
    final res = await service.verifyOtpData(
      phone: mobile,
      otp: otp,
      deviceId: deviceId,
      deviceName: deviceName,
      platform: platform,
    );

    s.hideLoader();

    if (res.code == 0 || res.error == false) {
      final token = res.data?.token;
      if (token != null && token.toString().trim().isNotEmpty) {
        if (Hive.isBoxOpen('userdata')) {
          await Hive.box('userdata').put('token', token);
          await Hive.box('userdata').flush();
        } else {
          final box = await Hive.openBox('userdata');
          await box.put('token', token);
          await box.flush();
        }
        s.store.setString('asl.token', token.toString());
        log('Token saved successfully in Hive: $token');
      }
      s.toast(res.message ?? 'Logged in successfully');
      s.hist = [];
      s.go('home', push: false);
    } else {
      _LoginFormState.activeState?.clearOtp();
      s.toast(res.message ?? 'Invalid or expired OTP.');
    }
  } catch (e) {
    s.hideLoader();
    _LoginFormState.activeState?.clearOtp();
    if (e is DioException) {
      s.toast(getDioErrorMessage(e));
    } else {
      s.toast(e.toString());
    }
  }
}

class LoginFooterButton extends ConsumerWidget {
  final AppState s;
  const LoginFooterButton({super.key, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!s.loginOtpSent) {
      return Btn('Send OTP', onTap: () => _handleSendOtp(context, ref));
    }
    return Btn('Continue', onTap: () => _handleVerifyOtp(context, ref, s));
  }

  Future<void> _handleSendOtp(BuildContext context, WidgetRef ref) async {
    final mobile = s.loginMobile.trim().replaceAll(RegExp(r'\s+'), '');
    if (mobile.isEmpty) {
      s.toast('Please enter your mobile number');
      return;
    }
    if (mobile.length < 10) {
      s.toast('Please enter a valid 10-digit mobile number');
      return;
    }

    s.showLoader('Sending OTP...', null);
    ref.read(deviceApprovalCodeProvider.notifier).state = null;
    String deviceId = '';
    try {
      deviceId = await DeviceHelper.getDeviceId();
      final service = ref.read(authServiceProvider);
      final res = await service.sendOTP(phone: mobile, deviceId: deviceId);
      s.hideLoader();
      if (res.code == 0 || res.error == false) {
        ref.read(deviceApprovalCodeProvider.notifier).state = null;
        s.loginCode = '';
        s.setLoginOtpSent(true);
        s.toast(res.message ?? 'OTP sent successfully');
      } else {
        final approvalCode = _extractDeviceApprovalCode(
          message: res.message,
          data: res.data,
          fallbackDeviceId: deviceId,
        );
        if (approvalCode != null) {
          ref.read(deviceApprovalCodeProvider.notifier).state = approvalCode;
        }
        s.toast(res.message ?? 'Failed to send OTP');
      }
    } catch (e) {
      s.hideLoader();
      if (e is DioException) {
        final msg = getDioErrorMessage(e);
        final resData = e.response?.data;
        final approvalCode = _extractDeviceApprovalCode(
          message: msg,
          data: resData is Map ? (resData['data'] ?? resData) : null,
          fallbackDeviceId: deviceId,
        );
        if (approvalCode != null) {
          ref.read(deviceApprovalCodeProvider.notifier).state = approvalCode;
        }
        s.toast(msg);
      } else {
        s.toast(e.toString());
      }
    }
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  final AppState? s;
  const LoginScreen({super.key, this.s});

  static ScreenView view(BuildContext context, AppState s) => loginScreen(context, s);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    final state = widget.s ?? AppScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Hd(''),
        Display(
          'Welcome back',
          margin: const EdgeInsets.only(top: 20, bottom: 8),
        ),
        const Muted(
          'Sign in with the mobile number registered with Vishal Optical.',
          small: false,
          margin: EdgeInsets.only(bottom: 22),
        ),
        LoginForm(s: state),
      ],
    );
  }
}

class LoginForm extends ConsumerStatefulWidget {
  final AppState s;
  const LoginForm({super.key, required this.s});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  static _LoginFormState? activeState;
  late final TextEditingController mobile;
  late final TextEditingController otpController;
  final FocusNode otpFocusNode = FocusNode();

  void clearOtp() {
    otpController.clear();
    widget.s.loginCode = '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        otpFocusNode.requestFocus();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    activeState = this;
    mobile = TextEditingController(text: widget.s.loginMobile);
    otpController = TextEditingController(text: widget.s.loginCode);
    mobile.addListener(_sync);
    otpController.addListener(_sync);
  }

  void _sync() {
    widget.s.loginMobile = mobile.text;
    widget.s.loginCode = otpController.text;
  }

  @override
  void didUpdateWidget(LoginForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (mobile.text != widget.s.loginMobile) {
      mobile.text = widget.s.loginMobile;
    }
    if (otpController.text != widget.s.loginCode) {
      otpController.text = widget.s.loginCode;
    }
    if (!oldWidget.s.loginOtpSent && widget.s.loginOtpSent) {
      otpController.clear();
      widget.s.loginCode = '';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        otpFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    if (activeState == this) {
      activeState = null;
    }
    mobile.removeListener(_sync);
    otpController.removeListener(_sync);
    mobile.dispose();
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final isOtpSent = widget.s.loginOtpSent;
    final approvalCode = ref.watch(deviceApprovalCodeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            eyebrow(context, 'Mobile number'),
            if (isOtpSent)
              GestureDetector(
                onTap: () {
                  otpController.clear();
                  widget.s.loginCode = '';
                  widget.s.setLoginOtpSent(false);
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.navy,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        FieldBox(
          hint: 'Enter Your Mobile Number',
          controller: mobile,
          keyboard: TextInputType.phone,
          label: 'Mobile number',
          enabled: !isOtpSent,
          readOnly: isOtpSent,
          onChanged: (_) => _sync(),
          style: TextStyle(fontSize: 14, color: c.ink, fontFeatures: kTabular),
        ),
        if (!isOtpSent && approvalCode != null && approvalCode.isNotEmpty) ...[
          const SizedBox(height: 18),
          _DeviceApprovalCard(code: approvalCode, s: widget.s),
        ],
        if (isOtpSent) ...[
          const SizedBox(height: 18),
          eyebrow(context, 'One-time code'),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final boxWidth = ((constraints.maxWidth - 40) / 6).floorToDouble();
              final defaultPinTheme = PinTheme(
                width: boxWidth,
                height: 52,
                textStyle: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                  fontFeatures: kTabular,
                ),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.line),
                ),
              );

              final focusedPinTheme = defaultPinTheme.copyWith(
                decoration: defaultPinTheme.decoration!.copyWith(
                  border: Border.all(color: c.ink, width: 1.5),
                ),
              );

              return Pinput(
                length: 6,
                controller: otpController,
                focusNode: otpFocusNode,
                keyboardType: TextInputType.number,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                submittedPinTheme: defaultPinTheme,
                separatorBuilder: (index) => const SizedBox(width: 8),
                onChanged: (_) => _sync(),
                onCompleted: (_) {
                  _sync();
                  _handleVerifyOtp(context, ref, widget.s);
                },
              );
            },
          ),
          const SizedBox(height: 10),
          const Muted(
            'Code sent by SMS. Accounts and staff logins are created by Vishal Optical; there is no sign-up.',
          ),
        ],
      ],
    );
  }
}

class _DeviceApprovalCard extends StatelessWidget {
  final String code;
  final AppState s;
  const _DeviceApprovalCard({required this.code, required this.s});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final isDark = c.dark;
    final bgColor = isDark ? const Color(0xFF332919) : const Color(0xFFFFF8E8);
    final borderColor = isDark ? const Color(0xFF5A4520) : const Color(0xFFEBD39D);
    final accentColor = isDark ? const Color(0xFFE5A93C) : const Color(0xFFB45309);
    final innerBg = isDark ? const Color(0xFF1E222B) : Colors.white;
    final innerBorder = isDark ? const Color(0xFF343A46) : const Color(0xFFE5DFD5);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(Icons.error_outline_rounded, size: 18, color: accentColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Call Vishal to approve this device',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This device is not approved yet. Call Vishal to approve this device and tell them the code $code.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: isDark ? const Color(0xFFE8DCC8) : c.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: innerBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: innerBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DEVICE APPROVAL CODE',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: c.ink2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        code,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: c.ink,
                          fontFeatures: kTabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    s.toast('Code copied');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: isDark ? const Color(0xFF4B5563) : c.line),
                    ),
                    child: Text(
                      'Copy',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
