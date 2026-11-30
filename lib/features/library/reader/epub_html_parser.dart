import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

class EpubHtmlParser {
  static Document parse(String content) {
    final normalizedContent = content.replaceAll(
      RegExp(r'<title\s*/\s*>', caseSensitive: false),
      '<title></title>',
    );

    return html.parse(normalizedContent);
  }
}
