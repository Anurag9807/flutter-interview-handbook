
// Tiny markdown parser used by the handbook. No Flutter imports needed.

sealed class Block {}

class ParaBlock extends Block {
  ParaBlock(this.text);
  final String text;
}

class BulletBlock extends Block {
  BulletBlock(this.items);
  final List<String> items;
}

class CodeBlock extends Block {
  CodeBlock(this.code, [this.lang = '']);
  final String code;
  final String lang;
}

class TableBlock extends Block {
  TableBlock(this.rows);
  final List<List<String>> rows;
}

class Unit {
  Unit(this.head);
  final String? head;
  final List<Block> blocks = [];

  late final String searchText = _buildSearchText();

  String _buildSearchText() {
    final b = StringBuffer(head ?? '');
    for (final bl in blocks) {
      switch (bl) {
        case ParaBlock(:final text):
          b.write(' $text');
        case BulletBlock(:final items):
          b.write(' ${items.join(' ')}');
        case CodeBlock(:final code):
          b.write(' $code');
        case TableBlock(:final rows):
          b.write(' ${rows.map((r) => r.join(' ')).join(' ')}');
      }
    }
    return b.toString().toLowerCase();
  }
}

class Section {
  Section(this.title);
  final String title;
  final List<Unit> units = [];
}

class Doc {
  Doc(this.subtitle, this.sections);
  final String subtitle;
  final List<Section> sections;

  int get questionCount => sections
      .expand((s) => s.units)
      .where((u) => u.head != null && RegExp(r'^Q\d+\.').hasMatch(u.head!))
      .length;
}

Doc parseDoc(String raw) {
  final lines = raw.replaceAll('\r\n', '\n').split('\n');
  var subtitle = '';
  final sections = <Section>[];
  late Section sec;
  late Unit unit;
  final para = <String>[];
  final bullets = <String>[];

  void flush() {
    if (para.isNotEmpty) {
      unit.blocks.add(ParaBlock(para.join(' ')));
      para.clear();
    }
    if (bullets.isNotEmpty) {
      unit.blocks.add(BulletBlock(List.of(bullets)));
      bullets.clear();
    }
  }

  void newUnit(String? head) {
    unit = Unit(head);
    sec.units.add(unit);
  }

  var i = 0;
  while (i < lines.length) {
    final ln = lines[i];
    if (ln.startsWith('# ')) {
      // The page title is set in the app itself.
    } else if (ln.startsWith('*') &&
        ln.endsWith('*') &&
        !ln.startsWith('**') &&
        sections.isEmpty &&
        subtitle.isEmpty) {
      subtitle = ln.replaceAll('*', '');
    } else if (ln.startsWith('## ')) {
      flush();
      sec = Section(ln.substring(3));
      sections.add(sec);
      newUnit(null);
    } else if (ln.startsWith('### ')) {
      flush();
      newUnit(ln.substring(4));
    } else if (ln.startsWith('```')) {
      flush();
      final lang = ln.substring(3).trim();
      i++;
      final buf = <String>[];
      while (i < lines.length && !lines[i].startsWith('```')) {
        buf.add(lines[i]);
        i++;
      }
      unit.blocks.add(CodeBlock(buf.join('\n'), lang));
    } else if (ln.startsWith('|')) {
      flush();
      final rows = <List<String>>[];
      while (i < lines.length && lines[i].startsWith('|')) {
        final cells = lines[i]
            .trim()
            .replaceAll(RegExp(r'^\||\|$'), '')
            .split('|')
            .map((c) => c.trim())
            .toList();
        final isSeparator = cells.every((c) => RegExp(r'^-{3,}$').hasMatch(c));
        if (!isSeparator) rows.add(cells);
        i++;
      }
      unit.blocks.add(TableBlock(rows));
      continue;
    } else if (ln.startsWith('- ')) {
      if (para.isNotEmpty) flush();
      bullets.add(ln.substring(2));
    } else if (ln.trim().isEmpty) {
      flush();
    } else {
      if (bullets.isNotEmpty) flush();
      para.add(ln.trim());
    }
    i++;
  }
  flush();
  return Doc(subtitle, sections);
}