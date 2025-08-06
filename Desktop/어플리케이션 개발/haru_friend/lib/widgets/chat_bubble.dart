import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/constants.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isAI;
  final DateTime timestamp;
  final String? emotion;
  
  const ChatBubble({
    super.key,
    required this.message,
    required this.isAI,
    required this.timestamp,
    this.emotion,
  });

  @override
  Widget build(BuildContext context) {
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
                color: const Color(AppConstants.primaryColor),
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
                  : const Color(AppConstants.primaryColor),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 메시지 내용
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 16,
                      color: isAI 
                        ? const Color(AppConstants.textColor)
                        : Colors.white,
                      height: 1.4,
                    ),
                  ),
                  
                  // 감정 표시 (AI 메시지에만)
                  if (isAI && emotion != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _getEmotionIcon(emotion!),
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getEmotionText(emotion!),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  // 시간 표시
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(timestamp),
                    style: TextStyle(
                      fontSize: 12,
                      color: isAI 
                        ? Colors.grey[500]
                        : Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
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
  
  // 감정에 따른 아이콘 반환
  IconData _getEmotionIcon(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':
        return Icons.sentiment_satisfied;
      case 'sad':
        return Icons.sentiment_dissatisfied;
      case 'angry':
        return Icons.sentiment_very_dissatisfied;
      case 'anxious':
        return Icons.sentiment_neutral;
      case 'calm':
        return Icons.sentiment_satisfied_alt;
      case 'excited':
        return Icons.sentiment_very_satisfied;
      case 'lonely':
        return Icons.sentiment_dissatisfied_alt;
      case 'grateful':
        return Icons.favorite;
      default:
        return Icons.sentiment_neutral;
    }
  }
  
  // 감정에 따른 텍스트 반환
  String _getEmotionText(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':
        return '기쁨';
      case 'sad':
        return '슬픔';
      case 'angry':
        return '화남';
      case 'anxious':
        return '불안';
      case 'calm':
        return '차분함';
      case 'excited':
        return '흥분';
      case 'lonely':
        return '외로움';
      case 'grateful':
        return '감사';
      default:
        return '중립';
    }
  }
} 