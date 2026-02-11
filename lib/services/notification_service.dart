import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  String? _currentOtp;

  Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings);

    // Create notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'otp_channel',
      'OTP Notifications',
      description: 'Notifications for OTP verification',
      importance: Importance.high,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<bool> requestPermission() async {
    if (await Permission.notification.isGranted) {
      return true;
    }

    final status = await Permission.notification.request();
    return status.isGranted;
  }

  String generateOtp() {
    final random = Random();
    _currentOtp = (100000 + random.nextInt(900000)).toString();
    return _currentOtp!;
  }

  Future<bool> sendOtpNotification(String phoneNumber) async {
    // Request permission first
    final hasPermission = await requestPermission();
    if (!hasPermission) {
      return false;
    }

    final otp = generateOtp();

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'otp_channel',
          'OTP Notifications',
          channelDescription: 'Notifications for OTP verification',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
          enableVibration: true,
          playSound: true,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      0,
      'Numannn OTP',
      'Your OTP is: $otp for mobile number +91 $phoneNumber',
      notificationDetails,
    );

    return true;
  }

  bool verifyOtp(String enteredOtp) {
    if (_currentOtp == null) return false;
    return _currentOtp == enteredOtp;
  }

  String? getCurrentOtp() {
    return _currentOtp;
  }

  void clearOtp() {
    _currentOtp = null;
  }
}
