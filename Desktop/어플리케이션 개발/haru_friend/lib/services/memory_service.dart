import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/memory_model.dart';
import '../utils/constants.dart';

class MemoryService {
  static const String _memoriesKey = 'user_memories';
  static const String _conversationsKey = 'user_conversations';
  
  // 메모리 저장
  static Future<void> saveMemory({
    required String content,
    required String category,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memoriesJson = prefs.getString(_memoriesKey);
      List<Map<String, dynamic>> memories = [];
      
      if (memoriesJson != null) {
        memories = List<Map<String, dynamic>>.from(jsonDecode(memoriesJson));
      }
      
      final memory = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'content': content,
        'category': category,
        'createdAt': DateTime.now().toIso8601String(),
        'metadata': metadata,
      };
      
      memories.add(memory);
      
      // 무료 버전 제한 확인
      if (memories.length > AppConstants.maxMemories) {
        memories.removeAt(0); // 가장 오래된 메모리 제거
      }
      
      await prefs.setString(_memoriesKey, jsonEncode(memories));
    } catch (e) {
      print('메모리 저장 오류: $e');
    }
  }
  
  // 메모리 로드
  static Future<List<Memory>> loadMemories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memoriesJson = prefs.getString(_memoriesKey);
      
      if (memoriesJson != null) {
        final memoriesList = jsonDecode(memoriesJson) as List;
        return memoriesList.map((json) => Memory.fromJson(json)).toList();
      }
    } catch (e) {
      print('메모리 로드 오류: $e');
    }
    
    return [];
  }
  
  // 메모리 삭제
  static Future<void> deleteMemory(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memoriesJson = prefs.getString(_memoriesKey);
      
      if (memoriesJson != null) {
        final memoriesList = jsonDecode(memoriesJson) as List;
        final memories = memoriesList.map((json) => Memory.fromJson(json)).toList();
        
        memories.removeWhere((memory) => memory.id == id);
        
        final updatedMemories = memories.map((memory) => memory.toJson()).toList();
        await prefs.setString(_memoriesKey, jsonEncode(updatedMemories));
      }
    } catch (e) {
      print('메모리 삭제 오류: $e');
    }
  }
  
  // 카테고리별 메모리 검색
  static Future<List<Memory>> searchMemoriesByCategory(String category) async {
    final memories = await loadMemories();
    return memories.where((memory) => memory.category == category).toList();
  }
  
  // 키워드로 메모리 검색
  static Future<List<Memory>> searchMemoriesByKeyword(String keyword) async {
    final memories = await loadMemories();
    return memories.where((memory) => 
      memory.content.toLowerCase().contains(keyword.toLowerCase()) ||
      memory.category.toLowerCase().contains(keyword.toLowerCase())
    ).toList();
  }
  
  // 대화 기록 저장
  static Future<void> saveConversation({
    required String userMessage,
    required String aiResponse,
    String? emotion,
    double? confidence,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationsJson = prefs.getString(_conversationsKey);
      List<Map<String, dynamic>> conversations = [];
      
      if (conversationsJson != null) {
        conversations = List<Map<String, dynamic>>.from(jsonDecode(conversationsJson));
      }
      
      final conversation = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'userMessage': userMessage,
        'aiResponse': aiResponse,
        'timestamp': DateTime.now().toIso8601String(),
        'emotion': emotion,
        'confidence': confidence,
      };
      
      conversations.add(conversation);
      
      // 최근 100개 대화만 유지
      if (conversations.length > 100) {
        conversations = conversations.sublist(conversations.length - 100);
      }
      
      await prefs.setString(_conversationsKey, jsonEncode(conversations));
    } catch (e) {
      print('대화 기록 저장 오류: $e');
    }
  }
  
  // 대화 기록 로드
  static Future<List<Conversation>> loadConversations({int limit = 50}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationsJson = prefs.getString(_conversationsKey);
      
      if (conversationsJson != null) {
        final conversationsList = jsonDecode(conversationsJson) as List;
        final conversations = conversationsList.map((json) => Conversation.fromJson(json)).toList();
        
        // 최신 순으로 정렬하고 제한
        conversations.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return conversations.take(limit).toList();
      }
    } catch (e) {
      print('대화 기록 로드 오류: $e');
    }
    
    return [];
  }
  
  // 감정별 대화 기록 검색
  static Future<List<Conversation>> searchConversationsByEmotion(String emotion) async {
    final conversations = await loadConversations(limit: 1000);
    return conversations.where((conv) => conv.emotion == emotion).toList();
  }
  
  // 키워드로 대화 기록 검색
  static Future<List<Conversation>> searchConversationsByKeyword(String keyword) async {
    final conversations = await loadConversations(limit: 1000);
    return conversations.where((conv) => 
      conv.userMessage.toLowerCase().contains(keyword.toLowerCase()) ||
      conv.aiResponse.toLowerCase().contains(keyword.toLowerCase())
    ).toList();
  }
  
  // 오늘의 대화 통계
  static Future<Map<String, dynamic>> getTodayStats() async {
    try {
      final conversations = await loadConversations(limit: 1000);
      final today = DateTime.now();
      
      final todayConversations = conversations.where((conv) {
        final convDate = conv.timestamp;
        return convDate.year == today.year &&
               convDate.month == today.month &&
               convDate.day == today.day;
      }).toList();
      
      // 감정별 통계
      final emotionStats = <String, int>{};
      for (final conv in todayConversations) {
        if (conv.emotion != null) {
          emotionStats[conv.emotion!] = (emotionStats[conv.emotion!] ?? 0) + 1;
        }
      }
      
      return {
        'totalConversations': todayConversations.length,
        'emotionStats': emotionStats,
        'averageConfidence': todayConversations.isNotEmpty 
          ? todayConversations.map((c) => c.confidence ?? 0).reduce((a, b) => a + b) / todayConversations.length
          : 0.0,
      };
    } catch (e) {
      print('통계 계산 오류: $e');
      return {
        'totalConversations': 0,
        'emotionStats': {},
        'averageConfidence': 0.0,
      };
    }
  }
  
  // 주간 대화 통계
  static Future<Map<String, dynamic>> getWeeklyStats() async {
    try {
      final conversations = await loadConversations(limit: 1000);
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      
      final weeklyConversations = conversations.where((conv) => 
        conv.timestamp.isAfter(weekAgo)
      ).toList();
      
      // 요일별 통계
      final dailyStats = <int, int>{};
      for (final conv in weeklyConversations) {
        final weekday = conv.timestamp.weekday;
        dailyStats[weekday] = (dailyStats[weekday] ?? 0) + 1;
      }
      
      return {
        'totalConversations': weeklyConversations.length,
        'dailyStats': dailyStats,
        'averageDaily': weeklyConversations.length / 7,
      };
    } catch (e) {
      print('주간 통계 계산 오류: $e');
      return {
        'totalConversations': 0,
        'dailyStats': {},
        'averageDaily': 0.0,
      };
    }
  }
  
  // 데이터 백업
  static Future<Map<String, dynamic>> backupData() async {
    try {
      final memories = await loadMemories();
      final conversations = await loadConversations(limit: 1000);
      
      return {
        'memories': memories.map((m) => m.toJson()).toList(),
        'conversations': conversations.map((c) => c.toJson()).toList(),
        'backupDate': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('데이터 백업 오류: $e');
      return {};
    }
  }
  
  // 데이터 복원
  static Future<void> restoreData(Map<String, dynamic> backupData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (backupData.containsKey('memories')) {
        await prefs.setString(_memoriesKey, jsonEncode(backupData['memories']));
      }
      
      if (backupData.containsKey('conversations')) {
        await prefs.setString(_conversationsKey, jsonEncode(backupData['conversations']));
      }
    } catch (e) {
      print('데이터 복원 오류: $e');
    }
  }
  
  // 데이터 초기화
  static Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_memoriesKey);
      await prefs.remove(_conversationsKey);
    } catch (e) {
      print('데이터 초기화 오류: $e');
    }
  }
  
  // 오래된 데이터 정리 (30일 이상)
  static Future<void> cleanupOldData() async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      
      // 메모리 정리
      final memories = await loadMemories();
      final recentMemories = memories.where((m) => m.createdAt.isAfter(thirtyDaysAgo)).toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_memoriesKey, jsonEncode(recentMemories.map((m) => m.toJson()).toList()));
      
      // 대화 기록 정리
      final conversations = await loadConversations(limit: 1000);
      final recentConversations = conversations.where((c) => c.timestamp.isAfter(thirtyDaysAgo)).toList();
      await prefs.setString(_conversationsKey, jsonEncode(recentConversations.map((c) => c.toJson()).toList()));
    } catch (e) {
      print('데이터 정리 오류: $e');
    }
  }
} 