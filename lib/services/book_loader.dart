import 'dart:convert';
import 'dart:io';

import '../models/book_content.dart';

/// 书籍加载与文本切分。
///
/// 一期只支持 txt；epub / mobbi 解析接口预留，二期接入。
class BookLoader {
  Future<BookContent> load(String path) async {
    final file = File(path);
    final bytes = await file.readAsBytes();
    final ext = path.split('.').last.toLowerCase();

    switch (ext) {
      case 'txt':
        final text = utf8.decode(bytes, allowMalformed: true);
        return BookContent(
          title: _titleFromPath(path),
          paragraphs: _splitParagraphs(text),
        );
      case 'epub':
      case 'mobi':
        throw UnsupportedError('$ext 格式二期支持，当前请先导入 txt 文件。');
      default:
        throw UnsupportedError('不支持的文件格式：.$ext');
    }
  }

  String _titleFromPath(String path) {
    final name = path.split(Platform.pathSeparator).last;
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  /// 按空行/换行切分段落，剔除首尾空白与纯空行。
  List<String> _splitParagraphs(String text) {
    final lines = const LineSplitter().convert(text);
    final paragraphs = <String>[];
    final buffer = StringBuffer();

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        if (buffer.isNotEmpty) {
          paragraphs.add(buffer.toString().trim());
          buffer.clear();
        }
      } else {
        if (buffer.isNotEmpty) buffer.write(' ');
        buffer.write(trimmed);
      }
    }
    if (buffer.isNotEmpty) paragraphs.add(buffer.toString().trim());

    return paragraphs;
  }
}
