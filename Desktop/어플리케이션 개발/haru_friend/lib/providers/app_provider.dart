import 'package:flutter/foundation.dart';
import '../services/speech_service.dart';
import '../services/ai_service.dart';
import '../services/memory_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';

class AppProvider extends ChangeNotifier {
  bool _isInitialized = false;
  bool _isLoading = false;
  String _currentMessage = '';
  String _aiResponse = '';
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isProcessing = false;
  String _errorMessage = '';
  
  // Getters
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String get currentMessage => _currentMessage;
  String get aiResponse => _aiResponse;
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isProcessing => _isProcessing;
  String get errorMessage => _errorMessage;
  
  // 초기화
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    _isLoading = true;
    notifyListeners();
    
    try {
      // 음성 서비스 초기화
      await SpeechService.initialize();
      
      // 알림 서비스 초기화
      await NotificationService.initialize();
      
      // AI 서비스 초기화
      await AIService.loadApiKey();
      
      _isInitialized = true;
      _errorMessage = '';
    } catch (e) {
      _errorMessage = '앱 초기화 중 오류가 발생했어요: $e';
      print('앱 초기화 오류: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // 음성 인식 시작
  Future<void> startListening() async {
    if (_isListening || _isProcessing) return;
    
    try {
      _isListening = true;
      _errorMessage = '';
      notifyListeners();
      
      await SpeechService.startListening(
        onResult: (text) {
          _currentMessage = text;
          _isListening = false;
          notifyListeners();
          
          // 자동으로 AI 응답 생성
          generateAIResponse();
        },
        onError: () {
          _isListening = false;
          _errorMessage = '음성 인식에 실패했어요. 다시 시도해 주세요.';
          notifyListeners();
        },
      );
    } catch (e) {
      _isListening = false;
      _errorMessage = '음성 인식 시작 중 오류가 발생했어요: $e';
      notifyListeners();
    }
  }
  
  // 음성 인식 중지
  Future<void> stopListening() async {
    if (!_isListening) return;
    
    try {
      await SpeechService.stopListening();
      _isListening = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = '음성 인식 중지 중 오류가 발생했어요: $e';
      notifyListeners();
    }
  }
  
  // AI 응답 생성
  Future<void> generateAIResponse() async {
    if (_currentMessage.isEmpty || _isProcessing) return;
    
    try {
      _isProcessing = true;
      _errorMessage = '';
      notifyListeners();
      
      // 사용자 정보 가져오기 (실제로는 UserModel에서 가져와야 함)
      final userName = '사용자';
      final userAge = 70;
      final userGender = 'female';
      final isPremium = false;
      
      // AI 응답 생성
      final response = await AIService.generateResponse(
        userMessage: _currentMessage,
        userName: userName,
        userAge: userAge,
        userGender: userGender,
        isPremium: isPremium,
      );
      
      _aiResponse = response;
      
      // 대화 기록 저장
      await MemoryService.saveConversation(
        userMessage: _currentMessage,
        aiResponse: response,
      );
      
      // 추억 추출 시도
      final memory = await AIService.extractMemory('$_currentMessage\n$response');
      if (memory != null) {
        await MemoryService.saveMemory(
          content: memory,
          category: '일상',
        );
      }
      
      // TTS로 응답 읽기
      await speakResponse(response);
      
    } catch (e) {
      _errorMessage = 'AI 응답 생성 중 오류가 발생했어요: $e';
      print('AI 응답 생성 오류: $e');
    }
    
    _isProcessing = false;
    notifyListeners();
  }
  
  // TTS로 응답 읽기
  Future<void> speakResponse(String text) async {
    if (_isSpeaking) return;
    
    try {
      _isSpeaking = true;
      notifyListeners();
      
      await SpeechService.speak(text);
      
      _isSpeaking = false;
      notifyListeners();
    } catch (e) {
      _isSpeaking = false;
      _errorMessage = '음성 출력 중 오류가 발생했어요: $e';
      notifyListeners();
    }
  }
  
  // 텍스트 메시지 설정
  void setMessage(String message) {
    _currentMessage = message;
    notifyListeners();
  }
  
  // 메시지 전송
  Future<void> sendMessage() async {
    if (_currentMessage.isEmpty) return;
    
    await generateAIResponse();
  }
  
  // 대화 초기화
  void clearConversation() {
    _currentMessage = '';
    _aiResponse = '';
    _errorMessage = '';
    notifyListeners();
  }
  
  // 오류 메시지 초기화
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
  
  // 음성 설정 변경
  Future<void> updateVoiceSettings({
    String? language,
    double? speechRate,
    double? pitch,
    double? volume,
  }) async {
    try {
      await SpeechService.setVoiceSettings(
        language: language,
        speechRate: speechRate,
        pitch: pitch,
        volume: volume,
      );
    } catch (e) {
      _errorMessage = '음성 설정 변경 중 오류가 발생했어요: $e';
      notifyListeners();
    }
  }
  
  // 알림 테스트
  Future<void> testNotification() async {
    try {
      await NotificationService.showNotification(
        title: '하루친구',
        body: '알림이 정상적으로 작동해요!',
      );
    } catch (e) {
      _errorMessage = '알림 테스트 중 오류가 발생했어요: $e';
      notifyListeners();
    }
  }
  
  // 보호자 연락 테스트
  Future<void> testEmergencyContact(List<String> phoneNumbers) async {
    try {
      await NotificationService.sendEmergencyNotification(
        message: '테스트 메시지입니다. 하루친구 앱이 정상 작동하고 있어요.',
        phoneNumbers: phoneNumbers,
      );
    } catch (e) {
      _errorMessage = '보호자 연락 테스트 중 오류가 발생했어요: $e';
      notifyListeners();
    }
  }
  
  // 앱 상태 확인
  Map<String, bool> getAppStatus() {
    return {
      'speechEnabled': SpeechService.speechEnabled,
      'isListening': SpeechService.isListening,
      'isSpeaking': SpeechService.isSpeaking,
      'isInitialized': _isInitialized,
    };
  }
  
  // 리소스 정리
  void dispose() {
    SpeechService.dispose();
    super.dispose();
  }
} 