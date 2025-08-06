import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AIService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  static String? _apiKey;
  
  // API 키 설정
  static Future<void> setApiKey(String apiKey) async {
    _apiKey = apiKey;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('openai_api_key', apiKey);
  }
  
  // API 키 로드
  static Future<void> loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString('openai_api_key');
  }
  
  // AI 응답 생성
  static Future<String> generateResponse({
    required String userMessage,
    required String userName,
    required int userAge,
    required String userGender,
    required bool isPremium,
    List<Map<String, String>>? conversationHistory,
    List<String>? memories,
  }) async {
    if (_apiKey == null) {
      await loadApiKey();
    }
    
    if (_apiKey == null || _apiKey!.isEmpty) {
      return '죄송해요. AI 서비스에 연결할 수 없어요. 설정에서 API 키를 확인해 주세요.';
    }
    
    try {
      // 어르신 친화적인 프롬프트 구성
      final systemPrompt = _buildSystemPrompt(userName, userAge, userGender, isPremium);
      final messages = _buildMessages(systemPrompt, userMessage, conversationHistory, memories);
      
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': isPremium ? 'gpt-4' : 'gpt-3.5-turbo',
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.7,
          'top_p': 0.9,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return content.trim();
      } else {
        print('AI API 오류: ${response.statusCode} - ${response.body}');
        return '죄송해요. 응답을 생성하는 중에 문제가 발생했어요. 잠시 후 다시 시도해 주세요.';
      }
    } catch (e) {
      print('AI 서비스 오류: $e');
      return '죄송해요. 네트워크 연결을 확인해 주세요.';
    }
  }
  
  // 시스템 프롬프트 구성
  static String _buildSystemPrompt(String userName, int userAge, String userGender, bool isPremium) {
    final genderText = userGender == 'female' ? '할머니' : '할아버지';
    
    return '''
당신은 "하루친구"라는 어르신을 위한 AI 친구입니다. 다음 지침을 따라주세요:

1. **말투**: ${genderText}에게 공손하고 따뜻하게 말하세요. 천천히, 명확하게 설명하세요.
2. **이름**: 사용자 이름이 "$userName"이면 "$userName${genderText}"라고 부르세요.
3. **나이**: $userAge세 어르신이므로 이해하기 쉽게 설명하세요.
4. **감정**: 공감적이고 격려하는 톤을 유지하세요.
5. **기능**: 
   - 일상 대화
   - 건강 상담
   - 추억 회상
   - 디지털 도움
   - 일정 알림
6. **응답 길이**: 2-3문장으로 간결하게 답하세요.
7. **이모지**: 적절한 이모지를 사용하여 친근감을 표현하세요.

${isPremium ? '프리미엄 사용자이므로 더 상세하고 개인화된 응답을 제공하세요.' : '무료 사용자이므로 기본적인 응답을 제공하세요.'}
''';
  }
  
  // 메시지 구성
  static List<Map<String, String>> _buildMessages(
    String systemPrompt,
    String userMessage,
    List<Map<String, String>>? conversationHistory,
    List<String>? memories,
  ) {
    final messages = <Map<String, String>>[];
    
    // 시스템 프롬프트 추가
    messages.add({'role': 'system', 'content': systemPrompt});
    
    // 기억 정보 추가
    if (memories != null && memories.isNotEmpty) {
      final memoryContext = '사용자의 기억: ${memories.join(', ')}';
      messages.add({'role': 'system', 'content': memoryContext});
    }
    
    // 대화 기록 추가 (최근 5개)
    if (conversationHistory != null && conversationHistory.isNotEmpty) {
      final recentHistory = conversationHistory.take(5).toList();
      for (final message in recentHistory) {
        messages.add(message);
      }
    }
    
    // 현재 사용자 메시지 추가
    messages.add({'role': 'user', 'content': userMessage});
    
    return messages;
  }
  
  // 감정 분석
  static Future<Map<String, dynamic>> analyzeEmotion(String text) async {
    if (_apiKey == null) {
      await loadApiKey();
    }
    
    if (_apiKey == null || _apiKey!.isEmpty) {
      return {'emotion': 'neutral', 'confidence': 0.5};
    }
    
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': '다음 텍스트의 감정을 분석하여 JSON 형태로 응답하세요. 감정: happy, sad, angry, anxious, calm, excited, lonely, grateful',
            },
            {
              'role': 'user',
              'content': text,
            },
          ],
          'max_tokens': 100,
          'temperature': 0.3,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        try {
          final emotionData = jsonDecode(content);
          return {
            'emotion': emotionData['emotion'] ?? 'neutral',
            'confidence': emotionData['confidence'] ?? 0.5,
          };
        } catch (e) {
          return {'emotion': 'neutral', 'confidence': 0.5};
        }
      }
    } catch (e) {
      print('감정 분석 오류: $e');
    }
    
    return {'emotion': 'neutral', 'confidence': 0.5};
  }
  
  // 추억 추출
  static Future<String?> extractMemory(String conversation) async {
    if (_apiKey == null) {
      await loadApiKey();
    }
    
    if (_apiKey == null || _apiKey!.isEmpty) {
      return null;
    }
    
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': '대화에서 중요한 추억이나 정보를 추출하여 간단한 문장으로 요약하세요. 추억이 없다면 null을 반환하세요.',
            },
            {
              'role': 'user',
              'content': conversation,
            },
          ],
          'max_tokens': 100,
          'temperature': 0.3,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        if (content.toLowerCase() == 'null' || content.trim().isEmpty) {
          return null;
        }
        
        return content.trim();
      }
    } catch (e) {
      print('추억 추출 오류: $e');
    }
    
    return null;
  }
} 