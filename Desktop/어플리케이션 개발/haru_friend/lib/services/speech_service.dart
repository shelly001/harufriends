import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  static final SpeechToText _speechToText = SpeechToText();
  static final FlutterTts _flutterTts = FlutterTts();
  
  static bool _speechEnabled = false;
  static bool _isListening = false;
  static bool _isSpeaking = false;
  
  // Getters
  static bool get speechEnabled => _speechEnabled;
  static bool get isListening => _isListening;
  static bool get isSpeaking => _isSpeaking;
  
  // 초기화
  static Future<bool> initialize() async {
    try {
      // 마이크 권한 확인
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        print('마이크 권한이 필요해요.');
        return false;
      }
      
      // 음성 인식 초기화
      _speechEnabled = await _speechToText.initialize(
        onError: (error) {
          print('음성 인식 오류: ${error.errorMsg}');
        },
        onStatus: (status) {
          print('음성 인식 상태: $status');
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
          }
        },
      );
      
      // TTS 초기화
      await _flutterTts.setLanguage('ko-KR');
      await _flutterTts.setSpeechRate(0.8); // 천천히 말하기
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setVolume(1.0);
      
      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
      });
      
      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
      });
      
      _flutterTts.setErrorHandler((msg) {
        print('TTS 오류: $msg');
        _isSpeaking = false;
      });
      
      return _speechEnabled;
    } catch (e) {
      print('음성 서비스 초기화 오류: $e');
      return false;
    }
  }
  
  // 음성 인식 시작
  static Future<void> startListening({
    required Function(String text) onResult,
    required Function() onError,
  }) async {
    if (!_speechEnabled) {
      onError();
      return;
    }
    
    if (_isListening) {
      await stopListening();
    }
    
    try {
      _isListening = true;
      
      await _speechToText.listen(
        onResult: (result) {
          if (result.finalResult) {
            final recognizedWords = result.recognizedWords;
            if (recognizedWords.isNotEmpty) {
              onResult(recognizedWords);
            }
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'ko_KR',
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      );
    } catch (e) {
      print('음성 인식 시작 오류: $e');
      _isListening = false;
      onError();
    }
  }
  
  // 음성 인식 중지
  static Future<void> stopListening() async {
    try {
      await _speechToText.stop();
      _isListening = false;
    } catch (e) {
      print('음성 인식 중지 오류: $e');
    }
  }
  
  // 음성 인식 취소
  static Future<void> cancelListening() async {
    try {
      await _speechToText.cancel();
      _isListening = false;
    } catch (e) {
      print('음성 인식 취소 오류: $e');
    }
  }
  
  // TTS로 말하기
  static Future<void> speak(String text) async {
    if (_isSpeaking) {
      await stopSpeaking();
    }
    
    try {
      await _flutterTts.speak(text);
    } catch (e) {
      print('TTS 오류: $e');
    }
  }
  
  // TTS 중지
  static Future<void> stopSpeaking() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
    } catch (e) {
      print('TTS 중지 오류: $e');
    }
  }
  
  // 음성 설정 변경
  static Future<void> setVoiceSettings({
    String? language,
    double? speechRate,
    double? pitch,
    double? volume,
  }) async {
    try {
      if (language != null) {
        await _flutterTts.setLanguage(language);
      }
      if (speechRate != null) {
        await _flutterTts.setSpeechRate(speechRate);
      }
      if (pitch != null) {
        await _flutterTts.setPitch(pitch);
      }
      if (volume != null) {
        await _flutterTts.setVolume(volume);
      }
    } catch (e) {
      print('음성 설정 변경 오류: $e');
    }
  }
  
  // 사용 가능한 언어 목록 가져오기
  static Future<List<Map<String, String>>> getAvailableLanguages() async {
    try {
      final languages = await _flutterTts.getLanguages;
      return languages.cast<Map<String, String>>();
    } catch (e) {
      print('언어 목록 가져오기 오류: $e');
      return [];
    }
  }
  
  // 사용 가능한 음성 목록 가져오기
  static Future<List<Map<String, String>>> getAvailableVoices() async {
    try {
      final voices = await _flutterTts.getVoices;
      return voices.cast<Map<String, String>>();
    } catch (e) {
      print('음성 목록 가져오기 오류: $e');
      return [];
    }
  }
  
  // 음성 인식 가능 여부 확인
  static bool isSpeechAvailable() {
    return _speechEnabled && _speechToText.isAvailable;
  }
  
  // TTS 가능 여부 확인
  static Future<bool> isTtsAvailable() async {
    try {
      final languages = await _flutterTts.getLanguages;
      return languages.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
  
  // 리소스 정리
  static void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
  }
} 