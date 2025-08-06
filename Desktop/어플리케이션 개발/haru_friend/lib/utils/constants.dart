class AppConstants {
  // 앱 정보
  static const String appName = '하루친구';
  static const String appVersion = '1.0.0';
  
  // AI 설정
  static const String defaultAIModel = 'gpt-3.5-turbo';
  static const String premiumAIModel = 'gpt-4';
  static const int maxFreeConversations = 5; // 하루 무료 대화 제한
  static const int maxMemories = 5; // 무료 버전 기억 저장 제한
  
  // 음성 설정
  static const String defaultVoice = 'ko-KR';
  static const double defaultSpeechRate = 0.8; // 천천히 말하기
  static const double defaultPitch = 1.0;
  
  // UI 설정
  static const double minTouchTarget = 48.0; // 최소 터치 영역
  static const double buttonSpacing = 12.0; // 버튼 간격
  static const double borderRadius = 15.0; // 둥근 모서리
  
  // 색상
  static const int primaryColor = 0xFF2196F3; // 파란색
  static const int secondaryColor = 0xFF4CAF50; // 초록색
  static const int accentColor = 0xFFFF9800; // 주황색
  static const int backgroundColor = 0xFFF5F5F5; // 연한 회색
  static const int textColor = 0xFF212121; // 진한 회색
  
  // 메시지
  static const String welcomeMessage = '안녕하세요! 저는 하루친구예요. 오늘도 함께 이야기해요!';
  static const String listeningMessage = '듣고 있어요...';
  static const String thinkingMessage = '생각하고 있어요...';
  static const String errorMessage = '죄송해요. 다시 한 번 말씀해 주세요.';
  
  // 알림 설정
  static const String defaultNotificationTitle = '하루친구';
  static const String medicationReminder = '약 복용 시간이에요!';
  static const String birthdayReminder = '생일 축하드려요!';
  static const String eventReminder = '오늘 일정이 있어요!';
  
  // 보호자 연락
  static const String emergencyMessage = '할머니(할아버지)가 응답이 없습니다. 확인 부탁드려요.';
  static const String checkInMessage = '오늘 하루도 건강하세요!';
  
  // 설정 옵션
  static const List<String> fontSizeOptions = ['작게', '보통', '크게', '매우 크게'];
  static const List<String> voiceSpeedOptions = ['매우 천천히', '천천히', '보통', '빠르게'];
  static const List<String> notificationOptions = ['켜기', '끄기', '중요한 것만'];
  
  // 프리미엄 기능
  static const List<String> premiumFeatures = [
    '무제한 대화',
    '고급 AI 모델 사용',
    '무제한 기억 저장',
    '감정 분석',
    '맞춤형 추천',
    '음성 인식 개선',
  ];
} 