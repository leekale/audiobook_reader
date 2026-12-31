import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// 朗读状态机：空闲 / 朗读中 / 已暂停 / 已读完。
enum TtsState { idle, playing, paused, finished }

/// 分段朗读服务。
///
/// 稳定性设计：
/// - 文本先逐句切分，单句播完收到完成回调后再播下一句，不一次性入队整章；
/// - 单一状态机管理播放/暂停/停止，避免重复调用 speak 互相抢占；
/// - 切换书籍时先清空旧队列再播新内容。
class TtsService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  TtsState _state = TtsState.idle;
  List<String> _sentences = const [];
  int _index = 0;
  double _speechRate = 1.0;

  TtsState get state => _state;
  int get currentIndex => _index;
  int get sentenceCount => _sentences.length;
  double get speechRate => _speechRate;
  bool get isPlaying => _state == TtsState.playing;

  TtsService() {
    _tts.setLanguage('zh-CN');
    _tts.setSpeechRate(_speechRate);
    _tts.setCompletionHandler(_onSentenceComplete);
    _tts.setErrorHandler(_onError);
  }

  /// 朗读给定段落列表；内部自动再切成句子。
  Future<void> readParagraphs(List<String> paragraphs) async {
    await stop();
    _sentences = _splitSentences(paragraphs);
    _index = 0;
    if (_sentences.isEmpty) {
      _setState(TtsState.idle);
      return;
    }
    await _speakCurrent();
  }

  Future<void> pause() async {
    if (_state != TtsState.playing) return;
    await _tts.pause();
    _setState(TtsState.paused);
  }

  Future<void> resume() async {
    if (_state != TtsState.paused) return;
    await _speakCurrent();
  }

  Future<void> stop() async {
    await _tts.stop();
    _sentences = const [];
    _index = 0;
    _setState(TtsState.idle);
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.5, 2.0);
    await _tts.setSpeechRate(_speechRate);
    notifyListeners();
  }

  Future<void> previous() async {
    if (_index > 0) {
      _index--;
      await _speakCurrent();
    }
  }

  Future<void> next() async {
    if (_index < _sentences.length - 1) {
      _index++;
      await _speakCurrent();
    }
  }

  Future<void> _speakCurrent() async {
    if (_index >= _sentences.length) return;
    await _tts.stop();
    await _tts.speak(_sentences[_index]);
    _setState(TtsState.playing);
  }

  void _onSentenceComplete() {
    if (_state != TtsState.playing) return;
    if (_index < _sentences.length - 1) {
      _index++;
      _speakCurrent();
    } else {
      _setState(TtsState.finished);
    }
  }

  void _onError(dynamic msg) {
    debugPrint('TTS error: $msg');
    _setState(TtsState.idle);
  }

  void _setState(TtsState next) {
    _state = next;
    notifyListeners();
  }

  /// 段落 → 句子；按句末标点与换行切分，保留标点符号。
  List<String> _splitSentences(List<String> paragraphs) {
    final result = <String>[];
    final regex = RegExp(r'[^。！？!?；;\n]+[。！？!?；;]?');
    for (final p in paragraphs) {
      final matches = regex.allMatches(p);
      for (final m in matches) {
        final s = m.group(0)!.trim();
        if (s.isNotEmpty) result.add(s);
      }
    }
    return result;
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
