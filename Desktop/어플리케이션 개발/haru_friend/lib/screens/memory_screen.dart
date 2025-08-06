import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/memory_model.dart';
import '../utils/constants.dart';

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  String _selectedCategory = '전체';
  final List<String> _categories = ['전체', '일상', '가족', '건강', '취미', '여행'];
  
  @override
  void initState() {
    super.initState();
    // 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemoryModel>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text(
          '나의 추억',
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
            icon: const Icon(Icons.add, color: Colors.white, size: 28),
            onPressed: () => _showAddMemoryDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 카테고리 필터
          _buildCategoryFilter(),
          
          // 추억 목록
          Expanded(
            child: Consumer<MemoryModel>(
              builder: (context, memoryModel, child) {
                if (memoryModel.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                
                final memories = _selectedCategory == '전체'
                    ? memoryModel.memories
                    : memoryModel.getMemoriesByCategory(_selectedCategory);
                
                if (memories.isEmpty) {
                  return _buildEmptyState();
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: memories.length,
                  itemBuilder: (context, index) {
                    final memory = memories[index];
                    return _buildMemoryCard(memory);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  // 카테고리 필터
  Widget _buildCategoryFilter() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = category;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected 
                    ? const Color(AppConstants.primaryColor)
                    : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected 
                      ? const Color(AppConstants.primaryColor)
                      : Colors.grey[300]!,
                  ),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  // 빈 상태 표시
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.psychology_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '아직 저장된 추억이 없어요',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '대화를 나누면서 소중한 추억이\n자동으로 저장될 거예요',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddMemoryDialog(),
            icon: const Icon(Icons.add),
            label: const Text('추억 추가하기'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppConstants.primaryColor),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // 추억 카드
  Widget _buildMemoryCard(Memory memory) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getCategoryColor(memory.category).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getCategoryIcon(memory.category),
                  color: _getCategoryColor(memory.category),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  memory.category,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _getCategoryColor(memory.category),
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('yyyy.MM.dd').format(memory.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // 내용
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  memory.content,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Color(AppConstants.textColor),
                  ),
                ),
                
                // 메타데이터가 있으면 표시
                if (memory.metadata != null && memory.metadata!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: memory.metadata!.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${entry.key}: ${entry.value}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // 액션 버튼
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showMemoryDetail(memory),
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('자세히 보기'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(AppConstants.primaryColor),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteMemory(memory),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('삭제'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // 카테고리별 색상
  Color _getCategoryColor(String category) {
    switch (category) {
      case '일상':
        return Colors.blue;
      case '가족':
        return Colors.green;
      case '건강':
        return Colors.red;
      case '취미':
        return Colors.orange;
      case '여행':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
  
  // 카테고리별 아이콘
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case '일상':
        return Icons.home;
      case '가족':
        return Icons.family_restroom;
      case '건강':
        return Icons.favorite;
      case '취미':
        return Icons.sports_esports;
      case '여행':
        return Icons.flight;
      default:
        return Icons.psychology;
    }
  }
  
  // 추억 추가 다이얼로그
  void _showAddMemoryDialog() {
    final contentController = TextEditingController();
    String selectedCategory = '일상';
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('추억 추가하기'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 카테고리 선택
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: '카테고리',
                  border: OutlineInputBorder(),
                ),
                items: _categories.where((c) => c != '전체').map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),
              
              const SizedBox(height: 16),
              
              // 내용 입력
              TextField(
                controller: contentController,
                decoration: const InputDecoration(
                  labelText: '추억 내용',
                  border: OutlineInputBorder(),
                  hintText: '소중한 추억을 적어주세요...',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                if (contentController.text.isNotEmpty) {
                  context.read<MemoryModel>().addMemory(
                    content: contentController.text,
                    category: selectedCategory,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
  
  // 추억 상세 보기
  void _showMemoryDetail(Memory memory) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getCategoryIcon(memory.category),
              color: _getCategoryColor(memory.category),
            ),
            const SizedBox(width: 8),
            Text(memory.category),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              memory.content,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 16),
            Text(
              '저장된 날짜: ${DateFormat('yyyy년 MM월 dd일 HH:mm').format(memory.createdAt)}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }
  
  // 추억 삭제
  void _deleteMemory(Memory memory) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('추억 삭제'),
        content: const Text('이 추억을 삭제하시겠어요?\n삭제하면 복구할 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<MemoryModel>().removeMemory(memory.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }
} 