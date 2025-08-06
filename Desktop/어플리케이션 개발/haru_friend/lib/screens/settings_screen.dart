import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // 사용자 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserModel>().loadUserData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text(
          '설정',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(AppConstants.primaryColor),
        elevation: 0,
      ),
      body: Consumer<UserModel>(
        builder: (context, userModel, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 사용자 정보 섹션
              _buildSection(
                title: '사용자 정보',
                icon: Icons.person,
                children: [
                  _buildUserInfoCard(userModel),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 앱 설정 섹션
              _buildSection(
                title: '앱 설정',
                icon: Icons.settings,
                children: [
                  _buildSettingTile(
                    icon: Icons.text_fields,
                    title: '글자 크기',
                    subtitle: AppConstants.fontSizeOptions[
                      (userModel.fontSize * 2 - 1).clamp(0, 3)
                    ],
                    onTap: () => _showFontSizeDialog(userModel),
                  ),
                  _buildSettingTile(
                    icon: Icons.volume_up,
                    title: '음성 속도',
                    subtitle: AppConstants.voiceSpeedOptions[
                      (userModel.speechRate * 2 - 1).clamp(0, 3)
                    ],
                    onTap: () => _showVoiceSpeedDialog(userModel),
                  ),
                  _buildSwitchTile(
                    icon: Icons.notifications,
                    title: '알림',
                    subtitle: '중요한 일정과 약 복용 알림',
                    value: userModel.notificationsEnabled,
                    onChanged: (value) => userModel.setNotificationsEnabled(value),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 보호자 연락처 섹션
              _buildSection(
                title: '보호자 연락처',
                icon: Icons.emergency,
                children: [
                  _buildEmergencyContactsCard(userModel),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 프리미엄 섹션
              _buildSection(
                title: '프리미엄',
                icon: Icons.star,
                children: [
                  _buildPremiumCard(userModel),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // 기타 섹션
              _buildSection(
                title: '기타',
                icon: Icons.more_horiz,
                children: [
                  _buildSettingTile(
                    icon: Icons.help_outline,
                    title: '도움말',
                    subtitle: '앱 사용법 안내',
                    onTap: () => _showHelpDialog(),
                  ),
                  _buildSettingTile(
                    icon: Icons.info_outline,
                    title: '앱 정보',
                    subtitle: '버전 ${AppConstants.appVersion}',
                    onTap: () => _showAppInfoDialog(),
                  ),
                  _buildSettingTile(
                    icon: Icons.delete_outline,
                    title: '데이터 초기화',
                    subtitle: '모든 데이터 삭제',
                    onTap: () => _showResetDialog(),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
  
  // 섹션 위젯
  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: const Color(AppConstants.primaryColor),
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(AppConstants.textColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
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
            children: children,
          ),
        ),
      ],
    );
  }
  
  // 사용자 정보 카드
  Widget _buildUserInfoCard(UserModel userModel) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(AppConstants.primaryColor),
                child: Text(
                  userModel.name.isNotEmpty ? userModel.name[0] : '?',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userModel.name.isNotEmpty ? userModel.name : '이름을 설정해주세요',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userModel.age > 0 
                        ? '${userModel.age}세 ${userModel.gender == 'female' ? '여성' : '남성'}'
                        : '나이와 성별을 설정해주세요',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showUserInfoDialog(userModel),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  // 설정 타일
  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: const Color(AppConstants.primaryColor),
        size: 24,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
  
  // 스위치 타일
  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: const Color(AppConstants.primaryColor),
        size: 24,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(AppConstants.primaryColor),
      ),
    );
  }
  
  // 비상 연락처 카드
  Widget _buildEmergencyContactsCard(UserModel userModel) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '비상 연락처',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showAddContactDialog(userModel),
              ),
            ],
          ),
          if (userModel.emergencyContacts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                '비상 연락처가 없어요.\n추가해주세요.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            )
          else
            ...userModel.emergencyContacts.map((contact) => ListTile(
              leading: const Icon(Icons.phone),
              title: Text(contact),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _removeContact(userModel, contact),
              ),
            )),
        ],
      ),
    );
  }
  
  // 프리미엄 카드
  Widget _buildPremiumCard(UserModel userModel) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                userModel.isPremium ? Icons.star : Icons.star_border,
                color: userModel.isPremium ? Colors.orange : Colors.grey,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                userModel.isPremium ? '프리미엄 사용자' : '무료 사용자',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: userModel.isPremium ? Colors.orange : Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            userModel.isPremium 
              ? '모든 기능을 자유롭게 사용하세요!'
              : '프리미엄으로 업그레이드하여 더 많은 기능을 사용하세요.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          if (!userModel.isPremium)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showPremiumDialog(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('프리미엄으로 업그레이드'),
              ),
            ),
        ],
      ),
    );
  }
  
  // 사용자 정보 다이얼로그
  void _showUserInfoDialog(UserModel userModel) {
    final nameController = TextEditingController(text: userModel.name);
    final ageController = TextEditingController(
      text: userModel.age > 0 ? userModel.age.toString() : '',
    );
    String selectedGender = userModel.gender;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('사용자 정보'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '이름',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ageController,
                decoration: const InputDecoration(
                  labelText: '나이',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(
                  labelText: '성별',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'female', child: Text('여성')),
                  DropdownMenuItem(value: 'male', child: Text('남성')),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedGender = value!;
                  });
                },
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
                final age = int.tryParse(ageController.text) ?? 0;
                userModel.setUserInfo(
                  name: nameController.text,
                  age: age,
                  gender: selectedGender,
                );
                Navigator.pop(context);
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
  
  // 글자 크기 다이얼로그
  void _showFontSizeDialog(UserModel userModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('글자 크기'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.fontSizeOptions.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final fontSize = (index + 1) * 0.5;
            
            return RadioListTile<double>(
              title: Text(
                option,
                style: TextStyle(fontSize: 16 * fontSize),
              ),
              value: fontSize,
              groupValue: userModel.fontSize,
              onChanged: (value) {
                userModel.setFontSize(value!);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
  
  // 음성 속도 다이얼로그
  void _showVoiceSpeedDialog(UserModel userModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('음성 속도'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.voiceSpeedOptions.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final speed = 0.5 + (index * 0.3);
            
            return RadioListTile<double>(
              title: Text(option),
              value: speed,
              groupValue: userModel.speechRate,
              onChanged: (value) {
                userModel.setVoiceSettings(speechRate: value);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
  
  // 비상 연락처 추가 다이얼로그
  void _showAddContactDialog(UserModel userModel) {
    final phoneController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('비상 연락처 추가'),
        content: TextField(
          controller: phoneController,
          decoration: const InputDecoration(
            labelText: '전화번호',
            border: OutlineInputBorder(),
            hintText: '010-1234-5678',
          ),
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              if (phoneController.text.isNotEmpty) {
                userModel.addEmergencyContact(phoneController.text);
                Navigator.pop(context);
              }
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }
  
  // 연락처 제거
  void _removeContact(UserModel userModel, String contact) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('연락처 삭제'),
        content: Text('$contact를 삭제하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              userModel.removeEmergencyContact(contact);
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
  
  // 프리미엄 다이얼로그
  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('프리미엄 업그레이드'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('프리미엄 기능:'),
            const SizedBox(height: 8),
            ...AppConstants.premiumFeatures.map((feature) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.check, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Text(feature),
                ],
              ),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('나중에'),
          ),
          ElevatedButton(
            onPressed: () {
              // 여기에 결제 로직 추가
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('업그레이드'),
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
        title: const Text('도움말'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('하루친구 사용법:'),
            SizedBox(height: 8),
            Text('• 마이크 버튼을 눌러 음성으로 대화하세요'),
            Text('• 텍스트로도 메시지를 보낼 수 있어요'),
            Text('• 약 복용 시간을 알려주세요'),
            Text('• 중요한 일정을 등록하세요'),
            Text('• 소중한 추억을 함께 나누세요'),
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
  
  // 앱 정보 다이얼로그
  void _showAppInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('앱 정보'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('앱 이름: ${AppConstants.appName}'),
            Text('버전: ${AppConstants.appVersion}'),
            const SizedBox(height: 8),
            const Text('하루하루를 함께하는 AI 친구'),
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
  
  // 데이터 초기화 다이얼로그
  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('데이터 초기화'),
        content: const Text('모든 데이터를 삭제하시겠어요?\n이 작업은 되돌릴 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<UserModel>().clearUserData();
              context.read<MemoryModel>().clearData();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('초기화'),
          ),
        ],
      ),
    );
  }
} 