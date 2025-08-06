import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import '../widgets/voice_button.dart';
import '../widgets/chat_bubble.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    // 앱 초기화
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().initialize();
    });
  }
  
  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text(
          '하루친구',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(AppConstants.primaryColor),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white, size: 28),
            onPressed: () {
              _showHelpDialog();
            },
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          return Column(
            children: [
              // 상태 표시 바
              _buildStatusBar(appProvider),
              
              // 대화 영역
              Expanded(
                child: _buildChatArea(appProvider),
              ),
              
              // 입력 영역
              _buildInputArea(appProvider),
            ],
          );
        },
      ),
    );
  }
  
  // 상태 표시 바
  Widget _buildStatusBar(AppProvider appProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          // 사용자 정보
          Consumer<UserModel>(
            builder: (context, userModel, child) {
              return Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userModel.name.isNotEmpty 
                        ? '${userModel.name}님, 안녕하세요! 👋'
                        : '안녕하세요! 👋',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(AppConstants.textColor),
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
              );
            },
          ),
          
          // 대화 횟수 표시
          Consumer<UserModel>(
            builder: (context, userModel, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: userModel.isPremium ? Colors.orange : Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  userModel.isPremium 
                    ? '프리미엄'
                    : '${userModel.dailyConversationCount}/5',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
  
  // 대화 영역
  Widget _buildChatArea(AppProvider appProvider) {
    return Container(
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
              color: Color(AppConstants.primaryColor),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  child: Text(
                    '🤖',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  '하루친구',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (appProvider.isListening)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
              ],
            ),
          ),
          
          // 대화 내용
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              children: [
                // 환영 메시지
                if (appProvider.aiResponse.isEmpty)
                  ChatBubble(
                    message: AppConstants.welcomeMessage,
                    isAI: true,
                    timestamp: DateTime.now(),
                  ),
                
                // 사용자 메시지
                if (appProvider.currentMessage.isNotEmpty)
                  ChatBubble(
                    message: appProvider.currentMessage,
                    isAI: false,
                    timestamp: DateTime.now(),
                  ),
                
                // AI 응답
                if (appProvider.aiResponse.isNotEmpty)
                  ChatBubble(
                    message: appProvider.aiResponse,
                    isAI: true,
                    timestamp: DateTime.now(),
                  ),
                
                // 처리 중 표시
                if (appProvider.isProcessing)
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
    );
  }
  
  // 입력 영역
  Widget _buildInputArea(AppProvider appProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          // 오류 메시지
          if (appProvider.errorMessage.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[600], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      appProvider.errorMessage,
                      style: TextStyle(
                        color: Colors.red[700],
                        fontSize: 14,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.red[600], size: 20),
                    onPressed: appProvider.clearError,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          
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
                    onChanged: appProvider.setMessage,
                    onSubmitted: (_) => appProvider.sendMessage(),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // 음성 버튼
              VoiceButton(
                isListening: appProvider.isListening,
                onPressed: appProvider.isListening 
                  ? appProvider.stopListening 
                  : appProvider.startListening,
              ),
              
              const SizedBox(width: 12),
              
              // 전송 버튼
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(AppConstants.primaryColor),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.send,
                    color: Colors.white,
                    size: 24,
                  ),
                  onPressed: appProvider.currentMessage.isNotEmpty 
                    ? () {
                        appProvider.sendMessage();
                        _textController.clear();
                        _scrollToBottom();
                      }
                    : null,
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
              color: const Color(AppConstants.primaryColor),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(AppConstants.primaryColor),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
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