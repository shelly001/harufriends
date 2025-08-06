import 'package:flutter/material.dart';

void main() {
  runApp(const HaruFriendApp());
}

class HaruFriendApp extends StatelessWidget {
  const HaruFriendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '하루친구',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // 어르신을 위한 큰 글씨와 높은 대비
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontSize: 20),
          bodyMedium: TextStyle(fontSize: 18),
          bodySmall: TextStyle(fontSize: 16),
        ),
        // 큰 터치 영역을 위한 설정
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(120, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();
  String _userMessage = '';
  String _aiResponse = '';
  bool _isProcessing = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          '하루친구',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white, size: 28),
            onPressed: () => _showHelpDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 상태 표시 바
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '안녕하세요! 👋',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF212121),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '오늘도 함께 이야기해요',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '무료',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // 대화 영역
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // 대화 헤더
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2196F3),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          child: Text(
                            '🤖',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          '하루친구',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // 대화 내용
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // 환영 메시지
                        if (_aiResponse.isEmpty)
                          _buildMessageBubble(
                            '안녕하세요! 저는 하루친구예요. 오늘도 함께 이야기해요!',
                            true,
                          ),
                        
                        // 사용자 메시지
                        if (_userMessage.isNotEmpty)
                          _buildMessageBubble(_userMessage, false),
                        
                        // AI 응답
                        if (_aiResponse.isNotEmpty)
                          _buildMessageBubble(_aiResponse, true),
                        
                        // 처리 중 표시
                        if (_isProcessing)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  '생각하고 있어요...',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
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
            ),
          ),
          
          // 입력 영역
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                // 입력 필드와 버튼
                Row(
                  children: [
                    // 텍스트 입력 필드
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: TextField(
                          controller: _textController,
                          decoration: const InputDecoration(
                            hintText: '메시지를 입력하세요...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                          onChanged: (value) {
                            setState(() {
                              _userMessage = value;
                            });
                          },
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // 음성 버튼
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF2196F3),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2196F3).withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.mic,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () => _showVoiceDialog(),
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // 전송 버튼
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.send,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: _userMessage.isNotEmpty ? _sendMessage : null,
                      ),
                    ),
                  ],
                ),
                
                // 도움말 버튼
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildHelpButton(
                        icon: Icons.medication,
                        label: '약 알림',
                        onPressed: () => _showMedicationDialog(),
                      ),
                      _buildHelpButton(
                        icon: Icons.calendar_today,
                        label: '일정',
                        onPressed: () => _showScheduleDialog(),
                      ),
                      _buildHelpButton(
                        icon: Icons.psychology,
                        label: '기억',
                        onPressed: () => _showMemoryDialog(),
                      ),
                      _buildHelpButton(
                        icon: Icons.settings,
                        label: '설정',
                        onPressed: () => _showSettingsDialog(),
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
  
  // 메시지 버블
  Widget _buildMessageBubble(String message, bool isAI) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isAI ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isAI) ...[
            // AI 아바타
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Text(
                  '🤖',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          
          // 메시지 버블
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isAI 
                  ? Colors.grey[100]
                  : const Color(0xFF2196F3),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isAI ? 4 : 20),
                  bottomRight: Radius.circular(isAI ? 20 : 4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 16,
                  color: isAI 
                    ? const Color(0xFF212121)
                    : Colors.white,
                  height: 1.4,
                ),
              ),
            ),
          ),
          
          if (!isAI) ...[
            const SizedBox(width: 8),
            // 사용자 아바타
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  // 도움말 버튼
  Widget _buildHelpButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Icon(
              icon,
              color: const Color(0xFF2196F3),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF2196F3),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // 메시지 전송
  void _sendMessage() {
    if (_userMessage.isEmpty) return;
    
    setState(() {
      _isProcessing = true;
    });
    
    // 시뮬레이션된 AI 응답
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _aiResponse = '안녕하세요! $_userMessage에 대해 이야기해주셔서 감사해요. 더 자세히 들려주세요! 😊';
        _isProcessing = false;
      });
    });
    
    _textController.clear();
    setState(() {
      _userMessage = '';
    });
  }
  
  // 음성 다이얼로그
  void _showVoiceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('음성 인식'),
        content: const Text('음성 인식 기능은 현재 개발 중입니다.\n텍스트로 메시지를 입력해주세요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('알겠어요'),
          ),
        ],
      ),
    );
  }
  
  // 도움말 다이얼로그
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('하루친구 사용법'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🎤 마이크 버튼을 눌러 음성으로 대화하세요'),
            SizedBox(height: 8),
            Text('📝 텍스트로도 메시지를 보낼 수 있어요'),
            SizedBox(height: 8),
            Text('💊 약 복용 시간을 알려주세요'),
            SizedBox(height: 8),
            Text('📅 중요한 일정을 등록하세요'),
            SizedBox(height: 8),
            Text('🧠 소중한 추억을 함께 나누세요'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('알겠어요'),
          ),
        ],
      ),
    );
  }
  
  // 약 알림 다이얼로그
  void _showMedicationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('약 복용 알림'),
        content: const Text('약 복용 시간을 설정하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('나중에'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // 약 알림 설정 화면으로 이동
            },
            child: const Text('설정하기'),
          ),
        ],
      ),
    );
  }
  
  // 일정 다이얼로그
  void _showScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('일정 관리'),
        content: const Text('중요한 일정을 등록하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('나중에'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // 일정 관리 화면으로 이동
            },
            child: const Text('등록하기'),
          ),
        ],
      ),
    );
  }
  
  // 기억 다이얼로그
  void _showMemoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('추억 보기'),
        content: const Text('저장된 추억을 확인하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('나중에'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // 기억 화면으로 이동
            },
            child: const Text('보기'),
          ),
        ],
      ),
    );
  }
  
  // 설정 다이얼로그
  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('설정'),
        content: const Text('앱 설정을 변경하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('나중에'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // 설정 화면으로 이동
            },
            child: const Text('설정'),
          ),
        ],
      ),
    );
  }
}
