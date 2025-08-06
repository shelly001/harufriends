import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserModel extends ChangeNotifier {
  String _name = '';
  int _age = 0;
  String _gender = '';
  bool _isPremium = false;
  String _preferredVoice = 'ko-KR';
  double _speechRate = 0.8;
  double _fontSize = 1.0;
  bool _notificationsEnabled = true;
  List<String> _emergencyContacts = [];
  int _dailyConversationCount = 0;
  DateTime? _lastConversationDate;
  
  // Getters
  String get name => _name;
  int get age => _age;
  String get gender => _gender;
  bool get isPremium => _isPremium;
  String get preferredVoice => _preferredVoice;
  double get speechRate => _speechRate;
  double get fontSize => _fontSize;
  bool get notificationsEnabled => _notificationsEnabled;
  List<String> get emergencyContacts => _emergencyContacts;
  int get dailyConversationCount => _dailyConversationCount;
  DateTime? get lastConversationDate => _lastConversationDate;
  
  // 사용자 정보 설정
  Future<void> setUserInfo({
    required String name,
    required int age,
    required String gender,
  }) async {
    _name = name;
    _age = age;
    _gender = gender;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setInt('user_age', age);
    await prefs.setString('user_gender', gender);
    
    notifyListeners();
  }
  
  // 프리미엄 상태 설정
  Future<void> setPremiumStatus(bool isPremium) async {
    _isPremium = isPremium;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium', isPremium);
    
    notifyListeners();
  }
  
  // 음성 설정 변경
  Future<void> setVoiceSettings({
    String? voice,
    double? speechRate,
  }) async {
    if (voice != null) _preferredVoice = voice;
    if (speechRate != null) _speechRate = speechRate;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('preferred_voice', _preferredVoice);
    await prefs.setDouble('speech_rate', _speechRate);
    
    notifyListeners();
  }
  
  // 글자 크기 설정
  Future<void> setFontSize(double fontSize) async {
    _fontSize = fontSize;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', fontSize);
    
    notifyListeners();
  }
  
  // 알림 설정
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    
    notifyListeners();
  }
  
  // 비상 연락처 추가
  Future<void> addEmergencyContact(String phoneNumber) async {
    if (!_emergencyContacts.contains(phoneNumber)) {
      _emergencyContacts.add(phoneNumber);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('emergency_contacts', _emergencyContacts);
      
      notifyListeners();
    }
  }
  
  // 비상 연락처 제거
  Future<void> removeEmergencyContact(String phoneNumber) async {
    _emergencyContacts.remove(phoneNumber);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('emergency_contacts', _emergencyContacts);
    
    notifyListeners();
  }
  
  // 대화 횟수 증가
  Future<void> incrementConversationCount() async {
    final today = DateTime.now();
    
    // 날짜가 바뀌었으면 카운트 리셋
    if (_lastConversationDate == null || 
        _lastConversationDate!.day != today.day ||
        _lastConversationDate!.month != today.month ||
        _lastConversationDate!.year != today.year) {
      _dailyConversationCount = 0;
    }
    
    _dailyConversationCount++;
    _lastConversationDate = today;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_conversation_count', _dailyConversationCount);
    await prefs.setString('last_conversation_date', today.toIso8601String());
    
    notifyListeners();
  }
  
  // 대화 가능 여부 확인 (무료 버전 제한)
  bool canHaveConversation() {
    if (_isPremium) return true;
    return _dailyConversationCount < 5; // 하루 5회 제한
  }
  
  // 사용자 정보 로드
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    
    _name = prefs.getString('user_name') ?? '';
    _age = prefs.getInt('user_age') ?? 0;
    _gender = prefs.getString('user_gender') ?? '';
    _isPremium = prefs.getBool('is_premium') ?? false;
    _preferredVoice = prefs.getString('preferred_voice') ?? 'ko-KR';
    _speechRate = prefs.getDouble('speech_rate') ?? 0.8;
    _fontSize = prefs.getDouble('font_size') ?? 1.0;
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    _emergencyContacts = prefs.getStringList('emergency_contacts') ?? [];
    _dailyConversationCount = prefs.getInt('daily_conversation_count') ?? 0;
    
    final lastDateString = prefs.getString('last_conversation_date');
    if (lastDateString != null) {
      _lastConversationDate = DateTime.parse(lastDateString);
    }
    
    notifyListeners();
  }
  
  // 사용자 정보 초기화
  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    _name = '';
    _age = 0;
    _gender = '';
    _isPremium = false;
    _preferredVoice = 'ko-KR';
    _speechRate = 0.8;
    _fontSize = 1.0;
    _notificationsEnabled = true;
    _emergencyContacts = [];
    _dailyConversationCount = 0;
    _lastConversationDate = null;
    
    notifyListeners();
  }
} 