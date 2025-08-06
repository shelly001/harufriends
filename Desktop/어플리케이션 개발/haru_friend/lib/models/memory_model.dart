import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Memory {
  final String id;
  final String content;
  final String category;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;
  
  Memory({
    required this.id,
    required this.content,
    required this.category,
    required this.createdAt,
    this.metadata,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'metadata': metadata,
    };
  }
  
  factory Memory.fromJson(Map<String, dynamic> json) {
    return Memory(
      id: json['id'],
      content: json['content'],
      category: json['category'],
      createdAt: DateTime.parse(json['createdAt']),
      metadata: json['metadata'],
    );
  }
}

class Conversation {
  final String id;
  final String userMessage;
  final String aiResponse;
  final DateTime timestamp;
  final String? emotion;
  final double? confidence;
  
  Conversation({
    required this.id,
    required this.userMessage,
    required this.aiResponse,
    required this.timestamp,
    this.emotion,
    this.confidence,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userMessage': userMessage,
      'aiResponse': aiResponse,
      'timestamp': timestamp.toIso8601String(),
      'emotion': emotion,
      'confidence': confidence,
    };
  }
  
  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      userMessage: json['userMessage'],
      aiResponse: json['aiResponse'],
      timestamp: DateTime.parse(json['timestamp']),
      emotion: json['emotion'],
      confidence: json['confidence'],
    );
  }
}

class MemoryModel extends ChangeNotifier {
  List<Memory> _memories = [];
  List<Conversation> _conversations = [];
  bool _isLoading = false;
  
  // Getters
  List<Memory> get memories => _memories;
  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  
  // 메모리 추가
  Future<void> addMemory({
    required String content,
    required String category,
    Map<String, dynamic>? metadata,
  }) async {
    final memory = Memory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      category: category,
      createdAt: DateTime.now(),
      metadata: metadata,
    );
    
    _memories.add(memory);
    await _saveMemories();
    notifyListeners();
  }
  
  // 메모리 삭제
  Future<void> removeMemory(String id) async {
    _memories.removeWhere((memory) => memory.id == id);
    await _saveMemories();
    notifyListeners();
  }
  
  // 카테고리별 메모리 조회
  List<Memory> getMemoriesByCategory(String category) {
    return _memories.where((memory) => memory.category == category).toList();
  }
  
  // 최근 메모리 조회
  List<Memory> getRecentMemories(int count) {
    final sortedMemories = List<Memory>.from(_memories);
    sortedMemories.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedMemories.take(count).toList();
  }
  
  // 대화 기록 추가
  Future<void> addConversation({
    required String userMessage,
    required String aiResponse,
    String? emotion,
    double? confidence,
  }) async {
    final conversation = Conversation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userMessage: userMessage,
      aiResponse: aiResponse,
      timestamp: DateTime.now(),
      emotion: emotion,
      confidence: confidence,
    );
    
    _conversations.add(conversation);
    await _saveConversations();
    notifyListeners();
  }
  
  // 최근 대화 조회
  List<Conversation> getRecentConversations(int count) {
    final sortedConversations = List<Conversation>.from(_conversations);
    sortedConversations.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sortedConversations.take(count).toList();
  }
  
  // 감정별 대화 조회
  List<Conversation> getConversationsByEmotion(String emotion) {
    return _conversations.where((conv) => conv.emotion == emotion).toList();
  }
  
  // 메모리 검색
  List<Memory> searchMemories(String query) {
    return _memories.where((memory) => 
      memory.content.toLowerCase().contains(query.toLowerCase()) ||
      memory.category.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
  
  // 대화 기록 검색
  List<Conversation> searchConversations(String query) {
    return _conversations.where((conv) => 
      conv.userMessage.toLowerCase().contains(query.toLowerCase()) ||
      conv.aiResponse.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
  
  // 메모리 저장
  Future<void> _saveMemories() async {
    final prefs = await SharedPreferences.getInstance();
    final memoriesJson = _memories.map((m) => m.toJson()).toList();
    await prefs.setString('memories', jsonEncode(memoriesJson));
  }
  
  // 대화 기록 저장
  Future<void> _saveConversations() async {
    final prefs = await SharedPreferences.getInstance();
    final conversationsJson = _conversations.map((c) => c.toJson()).toList();
    await prefs.setString('conversations', jsonEncode(conversationsJson));
  }
  
  // 데이터 로드
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 메모리 로드
      final memoriesString = prefs.getString('memories');
      if (memoriesString != null) {
        final memoriesJson = jsonDecode(memoriesString) as List;
        _memories = memoriesJson.map((json) => Memory.fromJson(json)).toList();
      }
      
      // 대화 기록 로드
      final conversationsString = prefs.getString('conversations');
      if (conversationsString != null) {
        final conversationsJson = jsonDecode(conversationsString) as List;
        _conversations = conversationsJson.map((json) => Conversation.fromJson(json)).toList();
      }
    } catch (e) {
      print('데이터 로드 중 오류: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // 데이터 초기화
  Future<void> clearData() async {
    _memories.clear();
    _conversations.clear();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('memories');
    await prefs.remove('conversations');
    
    notifyListeners();
  }
  
  // 오래된 데이터 정리 (30일 이상)
  Future<void> cleanupOldData() async {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    
    _memories.removeWhere((memory) => memory.createdAt.isBefore(thirtyDaysAgo));
    _conversations.removeWhere((conv) => conv.timestamp.isBefore(thirtyDaysAgo));
    
    await _saveMemories();
    await _saveConversations();
    notifyListeners();
  }
} 