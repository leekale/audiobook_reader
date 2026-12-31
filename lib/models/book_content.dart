/// 书籍内容模型：标题 + 段落列表。
class BookContent {
  final String title;
  final List<String> paragraphs;

  const BookContent({
    required this.title,
    required this.paragraphs,
  });

  /// 去掉空段落与首尾空白后的有效段落数。
  int get paragraphCount => paragraphs
      .where((p) => p.trim().isNotEmpty)
      .length;
}
