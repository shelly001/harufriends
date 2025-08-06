import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static final Telephony _telephony = Telephony.instance;
  
  static bool _isInitialized = false;
  
  // 초기화
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Android 설정
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS 설정
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      // 초기화 설정
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      // 알림 플러그인 초기화
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      // 권한 요청
      await _requestPermissions();
      
      _isInitialized = true;
    } catch (e) {
      print('알림 서비스 초기화 오류: $e');
    }
  }
  
  // 권한 요청
  static Future<void> _requestPermissions() async {
    // 알림 권한
    await Permission.notification.request();
    
    // SMS 권한
    await Permission.sms.request();
    
    // 전화 권한
    await Permission.phone.request();
  }
  
  // 알림 탭 처리
  static void _onNotificationTapped(NotificationResponse response) {
    print('알림 탭됨: ${response.payload}');
    // 여기서 알림 탭 시 처리할 로직을 추가할 수 있습니다.
  }
  
  // 기본 알림 표시
  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      const androidDetails = AndroidNotificationDetails(
        'haru_friend_channel',
        '하루친구 알림',
        channelDescription: '하루친구 앱의 알림입니다.',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
      );
      
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      await _notifications.show(id, title, body, details, payload: payload);
    } catch (e) {
      print('알림 표시 오류: $e');
    }
  }
  
  // 약 복용 알림
  static Future<void> scheduleMedicationReminder({
    required String medicationName,
    required Time time,
    required List<int> days, // 1=월요일, 7=일요일
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      const androidDetails = AndroidNotificationDetails(
        'medication_channel',
        '약 복용 알림',
        channelDescription: '약 복용 시간 알림입니다.',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        color: 0xFF4CAF50, // 초록색
      );
      
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      // 반복 알림 스케줄링
      for (final day in days) {
        await _notifications.zonedSchedule(
          day, // 각 요일마다 다른 ID 사용
          '약 복용 시간',
          '$medicationName 복용 시간이에요!',
          _nextInstanceOfTime(time, day),
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: 'medication_$medicationName',
        );
      }
    } catch (e) {
      print('약 복용 알림 스케줄링 오류: $e');
    }
  }
  
  // 생일 알림
  static Future<void> scheduleBirthdayReminder({
    required String name,
    required DateTime birthday,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      const androidDetails = AndroidNotificationDetails(
        'birthday_channel',
        '생일 알림',
        channelDescription: '생일 축하 알림입니다.',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        color: 0xFFFF9800, // 주황색
      );
      
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      // 매년 생일 알림
      final nextBirthday = _nextBirthday(birthday);
      
      await _notifications.zonedSchedule(
        100, // 생일 알림 ID
        '생일 축하드려요!',
        '$name님, 생일 축하드려요! 🎉',
        nextBirthday,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.monthAndDay,
        payload: 'birthday_$name',
      );
    } catch (e) {
      print('생일 알림 스케줄링 오류: $e');
    }
  }
  
  // 일정 알림
  static Future<void> scheduleEventReminder({
    required String eventTitle,
    required DateTime eventTime,
    String? description,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      const androidDetails = AndroidNotificationDetails(
        'event_channel',
        '일정 알림',
        channelDescription: '일정 알림입니다.',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        color: 0xFF2196F3, // 파란색
      );
      
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      // 일정 30분 전 알림
      final reminderTime = eventTime.subtract(const Duration(minutes: 30));
      
      await _notifications.zonedSchedule(
        eventTime.millisecondsSinceEpoch ~/ 1000, // 고유 ID
        '일정 알림',
        description != null ? '$eventTitle: $description' : eventTitle,
        reminderTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'event_$eventTitle',
      );
    } catch (e) {
      print('일정 알림 스케줄링 오류: $e');
    }
  }
  
  // 보호자에게 SMS 전송
  static Future<bool> sendEmergencySMS({
    required String message,
    required List<String> phoneNumbers,
  }) async {
    try {
      // SMS 권한 확인
      final status = await Permission.sms.request();
      if (status != PermissionStatus.granted) {
        print('SMS 권한이 필요해요.');
        return false;
      }
      
      bool allSent = true;
      
      for (final phoneNumber in phoneNumbers) {
        try {
          await _telephony.sendSms(
            to: phoneNumber,
            message: message,
          );
          print('SMS 전송 완료: $phoneNumber');
        } catch (e) {
          print('SMS 전송 실패: $phoneNumber - $e');
          allSent = false;
        }
      }
      
      return allSent;
    } catch (e) {
      print('SMS 전송 오류: $e');
      return false;
    }
  }
  
  // 보호자 연락 알림
  static Future<void> sendEmergencyNotification({
    required String message,
    required List<String> phoneNumbers,
  }) async {
    // SMS 전송
    await sendEmergencySMS(message: message, phoneNumbers: phoneNumbers);
    
    // 앱 내 알림도 표시
    await showNotification(
      title: '보호자 연락',
      body: '보호자에게 연락을 시도했어요.',
      payload: 'emergency_contact',
    );
  }
  
  // 알림 취소
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
  
  // 모든 알림 취소
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
  
  // 예정된 알림 목록 가져오기
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
  
  // 헬퍼 메서드: 다음 시간 인스턴스 계산
  static TZDateTime _nextInstanceOfTime(Time time, int dayOfWeek) {
    final now = TZDateTime.now(local);
    TZDateTime scheduledDate = TZDateTime(local, now.year, now.month, now.day, time.hour, time.minute);
    
    // 오늘 해당 요일이 아니면 다음 해당 요일로 설정
    while (scheduledDate.weekday != dayOfWeek) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    // 이미 지난 시간이면 다음 주로 설정
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 7));
    }
    
    return scheduledDate;
  }
  
  // 헬퍼 메서드: 다음 생일 계산
  static TZDateTime _nextBirthday(DateTime birthday) {
    final now = TZDateTime.now(local);
    TZDateTime nextBirthday = TZDateTime(local, now.year, birthday.month, birthday.day, 9, 0); // 오전 9시
    
    // 이미 지난 생일이면 다음 해로 설정
    if (nextBirthday.isBefore(now)) {
      nextBirthday = TZDateTime(local, now.year + 1, birthday.month, birthday.day, 9, 0);
    }
    
    return nextBirthday;
  }
} 