import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/book_content.dart';
import '../services/book_loader.dart';
import '../services/tts_service.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final BookLoader _loader = BookLoader();
  late final TtsService _tts;
  BookContent? _book;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tts = TtsService();
  }

  Future<void> _pickBook() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['txt', 'epub', 'mobi'],
      );
      final path = files.singleOrNull?.path;
      if (path == null) return;

      final content = await _loader.load(path);
      setState(() => _book = content);
      if (content.paragraphs.isNotEmpty) {
        await _tts.readParagraphs(content.paragraphs);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_book?.title ?? '听书'),
        actions: [
          IconButton(
            tooltip: '导入书籍',
            onPressed: _loading ? null : _pickBook,
            icon: const Icon(Icons.folder_open),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _tts,
        builder: (context, _) {
          return Column(
            children: [
              Expanded(child: _buildBody()),
              if (_book != null) _buildControls(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    final book = _book;
    if (book == null) {
      return const Center(
        child: Text('点击右上角导入 txt 书籍开始听书'),
      );
    }
    return Scrollbar(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: book.paragraphs.length,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            book.paragraphs[i],
            style: const TextStyle(fontSize: 17, height: 1.7),
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _tts.previous,
                icon: const Icon(Icons.skip_previous),
                iconSize: 32,
              ),
              IconButton(
                onPressed: _tts.isPlaying ? _tts.pause : _tts.resume,
                icon: Icon(_tts.isPlaying ? Icons.pause : Icons.play_arrow),
                iconSize: 40,
              ),
              IconButton(
                onPressed: _tts.next,
                icon: const Icon(Icons.skip_next),
                iconSize: 32,
              ),
              IconButton(
                onPressed: _tts.stop,
                icon: const Icon(Icons.stop),
                iconSize: 28,
              ),
            ],
          ),
          Row(
            children: [
              const Text('语速'),
              Expanded(
                child: Slider(
                  value: _tts.speechRate,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  label: _tts.speechRate.toStringAsFixed(1),
                  onChanged: _tts.setSpeechRate,
                ),
              ),
              Text('${_tts.speechRate.toStringAsFixed(1)}x'),
            ],
          ),
        ],
      ),
    );
  }
}
