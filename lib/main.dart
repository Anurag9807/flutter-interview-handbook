import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter, PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'contect.dart';
import 'parser.dart';

void main() => runApp(const HandbookApp());

// =============================================================================
// Design tokens: a Flutter-blue "midnight" palette with a warm amber accent
// =============================================================================

Color _a(Color c, double o) => c.withValues(alpha: o);

class Pal {
  const Pal(this.dark);
  final bool dark;
  static Pal of(BuildContext c) => Pal(Theme.of(c).brightness == Brightness.dark);

  Color get bg0 => dark ? const Color(0xFF060E1A) : const Color(0xFFF2F8FF);
  Color get bg1 => dark ? const Color(0xFF0A1B33) : const Color(0xFFE1EFFF);
  Color get surface => dark ? const Color(0xFF0F2038) : Colors.white;
  Color get glass => dark ? _a(Colors.white, .055) : _a(Colors.white, .78);
  Color get glassHi => dark ? _a(Colors.white, .095) : Colors.white;
  Color get line => dark ? _a(Colors.white, .09) : _a(const Color(0xFF0F5BD0), .13);
  Color get text => dark ? const Color(0xFFEAF3FF) : const Color(0xFF0B1B30);
  Color get muted => dark ? const Color(0xFF8CA3C2) : const Color(0xFF52698A);
  Color get sky => dark ? const Color(0xFF22BFFF) : const Color(0xFF0B8CD6);
  Color get deep => dark ? const Color(0xFF1F6FEB) : const Color(0xFF0F5BD0);
  Color get mint => dark ? const Color(0xFF34E0B0) : const Color(0xFF0A9F77);
  Color get amber => dark ? const Color(0xFFFFB84D) : const Color(0xFFC77700);
  Color get coral => dark ? const Color(0xFFFF7A7A) : const Color(0xFFD64545);
  Color get codeBg => const Color(0xFF081426);

  List<Color> get accents => [
    sky,
    mint,
    amber,
    coral,
    const Color(0xFF8AA4FF),
    const Color(0xFF5EEAD4),
  ];

  LinearGradient get brand => LinearGradient(colors: [deep, sky]);
  LinearGradient get good => LinearGradient(colors: [mint, const Color(0xFF14B8A6)]);
}

BoxDecoration glassBox(Pal p,
    {double r = 22,
      Color? border,
      Color? fill,
      List<BoxShadow>? shadow}) =>
    BoxDecoration(
      color: fill ?? p.glass,
      borderRadius: BorderRadius.circular(r),
      border: Border.all(color: border ?? p.line),
      boxShadow: shadow ??
          (p.dark
              ? null
              : [
            BoxShadow(
              color: _a(p.deep, .08),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ]),
    );

// =============================================================================
// Rich text helpers: `code` and **bold**
// =============================================================================

String typo(String s) {
  s = s.replaceAllMapped(RegExp(r'"([^"]*)"'), (m) => '\u201c${m[1]}\u201d');
  return s.replaceAll("'", '\u2019');
}

const _mono = ['Consolas', 'Menlo', 'Courier New'];

List<InlineSpan> richSpans(Pal p, String text, TextStyle base) {
  final out = <InlineSpan>[];
  final parts = text.split('`');
  for (var i = 0; i < parts.length; i++) {
    final part = parts[i];
    if (part.isEmpty) continue;
    if (i.isOdd) {
      out.add(TextSpan(
        text: part,
        style: base.copyWith(
          fontFamily: 'monospace',
          fontFamilyFallback: _mono,
          fontWeight: FontWeight.w600,
          color: p.coral,
          backgroundColor: _a(p.sky, .12),
          fontSize: (base.fontSize ?? 16) * 0.9,
        ),
      ));
    } else {
      final bolds = typo(part).split('**');
      for (var j = 0; j < bolds.length; j++) {
        if (bolds[j].isEmpty) continue;
        out.add(TextSpan(
          text: bolds[j],
          style: j.isOdd
              ? base.copyWith(fontWeight: FontWeight.w800, color: p.sky)
              : base,
        ));
      }
    }
  }
  return out;
}

// A tiny syntax highlighter (comments, strings, keywords, numbers, types).
final _tok = RegExp(
  r'''(//[^\n]*)|('(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*")|(\b(?:class|final|const|var|void|async|await|return|if|else|for|while|switch|case|extends|with|implements|mixin|sealed|abstract|static|late|yield|in|is|as|import|factory|extension|on|true|false|null|required|new|this|super|String|int|double|bool|dynamic|List|Map)\b)|(\b\d+(?:\.\d+)?\b)|(\b[A-Z][A-Za-z0-9_]*\b)|(@[A-Za-z_.]+)|(--?[a-z][a-z-]*)''',
);

List<TextSpan> highlight(String code) {
  final out = <TextSpan>[];
  var last = 0;
  for (final m in _tok.allMatches(code)) {
    if (m.start > last) out.add(TextSpan(text: code.substring(last, m.start)));
    Color c;
    var italic = false;
    if (m.group(1) != null) {
      c = const Color(0xFF5F7A9C);
      italic = true;
    } else if (m.group(2) != null) {
      c = const Color(0xFF7EE7C2);
    } else if (m.group(3) != null) {
      c = const Color(0xFF8AB4FF);
    } else if (m.group(4) != null) {
      c = const Color(0xFFFFB84D);
    } else if (m.group(5) != null) {
      c = const Color(0xFF5CD6FF);
    } else if (m.group(6) != null) {
      c = const Color(0xFFFF9D9D);
    } else {
      c = const Color(0xFFFFB84D);
    }
    out.add(TextSpan(
      text: m[0],
      style: TextStyle(
        color: c,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      ),
    ));
    last = m.end;
  }
  if (last < code.length) out.add(TextSpan(text: code.substring(last)));
  return out;
}

// =============================================================================
// Library (flattened entries) + app state
// =============================================================================

class Entry {
  Entry(this.id, this.sectionIndex, this.section, this.unit) {
    final h = unit.head ?? 'Overview';
    final m = RegExp(r'^Q(\d+)\.\s*').firstMatch(h);
    qNum = m?.group(1);
    title = m == null ? h : h.substring(m.end);
    hay = '${section.title} $h ${unit.searchText}'.toLowerCase();
  }

  final int id;
  final int sectionIndex;
  final Section section;
  final Unit unit;
  late final String? qNum;
  late final String title;
  late final String hay;

  String get plain {
    final b = StringBuffer('$title\n\n');
    for (final bl in unit.blocks) {
      switch (bl) {
        case ParaBlock(:final text):
          b.writeln(text);
        case BulletBlock(:final items):
          for (final it in items) {
            b.writeln('- $it');
          }
        case CodeBlock(:final code):
          b.writeln(code);
        case TableBlock(:final rows):
          for (final r in rows) {
            b.writeln(r.join(' | '));
          }
      }
      b.writeln();
    }
    return b.toString().replaceAll('`', '').replaceAll('**', '').trim();
  }
}

class Library {
  Library(this.doc) {
    var id = 0;
    for (var si = 0; si < doc.sections.length; si++) {
      final s = doc.sections[si];
      for (final u in s.units) {
        if (u.head == null && u.blocks.isEmpty) continue;
        entries.add(Entry(id++, si, s, u));
      }
    }
    questions = entries.where((e) => e.qNum != null).toList();
  }

  final Doc doc;
  final List<Entry> entries = [];
  late final List<Entry> questions;
}

enum Status { all, review, done }

class AppState extends ChangeNotifier {
  final Set<int> mastered = {};
  final Set<int> saved = {};
  final Set<int> open = {};
  String query = '';
  int? section;
  Status status = Status.all;

  void toggle(Set<int> s, int id) {
    s.contains(id) ? s.remove(id) : s.add(id);
    notifyListeners();
  }

  void setMastered(int id, bool v) {
    v ? mastered.add(id) : mastered.remove(id);
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void setSection(int? s) {
    section = s;
    notifyListeners();
  }

  void setStatus(Status s) {
    status = s;
    notifyListeners();
  }

  void resetFilters() {
    query = '';
    section = null;
    status = Status.all;
    notifyListeners();
  }
}

// =============================================================================
// Small reusable pieces
// =============================================================================

class _DragScroll extends MaterialScrollBehavior {
  const _DragScroll();
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) =>
      child;
}

/// Press feedback: shrinks slightly while pressed.
class _Tap extends StatefulWidget {
  const _Tap({super.key, required this.child, required this.onTap, this.scale = .95});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<_Tap> createState() => _TapState();
}

class _TapState extends State<_Tap> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Gentle floating motion for empty states and hints.
class _Float extends StatefulWidget {
  const _Float({required this.child, this.dy = 8});
  final Widget child;
  final double dy;
  @override
  State<_Float> createState() => _FloatState();
}

class _FloatState extends State<_Float> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, -widget.dy * a.value), child: child),
      child: widget.child,
    );
  }
}

class _CountUp extends StatelessWidget {
  const _CountUp(this.value, this.style);
  final int value;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text('${v.round()}', style: style),
    );
  }
}

class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.text, this.label, this.dark = false});
  final String text;
  final String? label;
  final bool dark; // true when placed on the always-dark code panel
  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _done = false;
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.text));
    setState(() => _done = true);
    _t?.cancel();
    _t = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _done = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final idle = widget.dark ? Colors.white70 : p.muted;
    final fg = _done ? p.mint : idle;
    return _Tap(
      onTap: _copy,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
            horizontal: widget.label == null ? 8 : 14, vertical: 8),
        decoration: BoxDecoration(
          color: _done
              ? _a(p.mint, .16)
              : (widget.dark ? _a(Colors.white, .08) : _a(p.sky, .10)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                _done ? Icons.check_rounded : Icons.copy_rounded,
                key: ValueKey(_done),
                size: 16,
                color: fg,
              ),
            ),
            if (widget.label != null) ...[
              const SizedBox(width: 6),
              Text(
                _done ? 'Copied' : widget.label!,
                style: TextStyle(
                    color: fg, fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return _Tap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? p.brand : null,
          color: selected ? null : p.glass,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? Colors.transparent : p.line),
          boxShadow: selected
              ? [BoxShadow(color: _a(p.sky, .35), blurRadius: 16, offset: const Offset(0, 6))]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: selected ? Colors.white : p.muted),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: selected ? Colors.white : p.text,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return _Tap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          gradient: p.brand,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: _a(p.sky, .4), blurRadius: 22, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Content blocks: paragraphs, bullets, code, tables
// =============================================================================

class _Blocks extends StatelessWidget {
  const _Blocks(this.blocks);
  final List<Block> blocks;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final base = TextStyle(fontSize: 15.5, height: 1.62, color: p.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final b in blocks) _one(p, b, base)],
    );
  }

  Widget _one(Pal p, Block b, TextStyle base) {
    return switch (b) {
      ParaBlock(:final text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text.rich(TextSpan(children: richSpans(p, text, base))),
      ),
      BulletBlock(:final items) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final it in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 10, right: 12, left: 2),
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(gradient: p.brand, shape: BoxShape.circle),
                      ),
                    ),
                    Expanded(
                      child: Text.rich(TextSpan(children: richSpans(p, it, base))),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      CodeBlock(:final code, :final lang) => _CodeBox(code: code, lang: lang),
      TableBlock(:final rows) => _TableView(rows: rows),
    };
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({required this.code, required this.lang});
  final String code;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.codeBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _a(Colors.white, .08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            child: Row(
              children: [
                for (final c in const [0xFFFF5F57, 0xFFFEBC2E, 0xFF28C840])
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle),
                  ),
                const SizedBox(width: 6),
                Text(lang.isEmpty ? 'code' : lang,
                    style: const TextStyle(color: Colors.white54, fontSize: 12)),
                const Spacer(),
                _CopyButton(text: code, dark: true),
              ],
            ),
          ),
          Container(height: 1, color: _a(Colors.white, .07)),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontFamilyFallback: _mono,
                  fontSize: 13,
                  height: 1.55,
                  color: Color(0xFFE2ECFA),
                ),
                children: highlight(code),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableView extends StatelessWidget {
  const _TableView({required this.rows});
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final cols = rows.first.length;
    String cell(List<String> r, int i) => i < r.length ? r[i] : '';
    final widths = <int, TableColumnWidth>{};
    for (var i = 0; i < cols; i++) {
      final total = rows
          .map((r) => cell(r, i).replaceAll('`', '').length)
          .fold<int>(0, (a, b) => a + b);
      final avg = (total / rows.length).clamp(4, 70).toDouble();
      widths[i] = FlexColumnWidth(math.pow(avg, 0.85).toDouble());
    }
    final small = TextStyle(fontSize: 13.5, height: 1.45, color: p.text);
    final trs = <TableRow>[];
    for (var r = 0; r < rows.length; r++) {
      final head = r == 0;
      trs.add(TableRow(
        decoration: BoxDecoration(
          gradient: head ? p.brand : null,
          color: head ? null : (r.isEven ? _a(p.sky, .07) : null),
        ),
        children: [
          for (var c = 0; c < cols; c++)
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                  children: richSpans(
                    p,
                    cell(rows[r], c),
                    head
                        ? small.copyWith(color: Colors.white, fontWeight: FontWeight.w800)
                        : small,
                  ),
                ),
              ),
            ),
        ],
      ));
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LayoutBuilder(
        builder: (context, cons) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: p.line),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: math.max(cons.maxWidth, 720),
                  child: Table(
                    columnWidths: widths,
                    defaultVerticalAlignment: TableCellVerticalAlignment.top,
                    border: TableBorder(
                      horizontalInside: BorderSide(color: p.line),
                      verticalInside: BorderSide(color: p.line),
                    ),
                    children: trs,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// =============================================================================
// Background: slow-drifting light, painted (no images, no packages)
// =============================================================================

class _Aurora extends StatefulWidget {
  const _Aurora();
  @override
  State<_Aurora> createState() => _AuroraState();
}

class _AuroraState extends State<_Aurora> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) =>
            CustomPaint(painter: _AuroraPainter(_c.value, p), size: Size.infinite),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t, this.p);
  final double t;
  final Pal p;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.bg0, p.bg1],
        ).createShader(rect),
    );
    final k = p.dark ? 1.0 : .55;
    void blob(Color c, double fx, double fy, double ph, double r, double a) {
      final ang = t * 2 * math.pi + ph;
      final center = Offset(
        s.width * (fx + .10 * math.sin(ang)),
        s.height * (fy + .07 * math.cos(ang + 1)),
      );
      final radius = r * math.max(s.width, s.height * .7);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [_a(c, a), _a(c, 0)])
              .createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    blob(p.deep, .12, .08, 0, .55, .40 * k);
    blob(p.sky, .92, .28, 2, .42, .22 * k);
    blob(const Color(0xFF14B8A6), .65, .92, 4, .5, .18 * k);
    blob(p.amber, .02, .85, 1, .32, .10 * k);
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.t != t || old.p.dark != p.dark;
}

// =============================================================================
// App + shell (top bar, navigation, tab switching)
// =============================================================================

class HandbookApp extends StatefulWidget {
  const HandbookApp({super.key});
  @override
  State<HandbookApp> createState() => _HandbookAppState();
}

class _HandbookAppState extends State<HandbookApp> {
  ThemeMode _mode = ThemeMode.dark;

  ThemeData _theme(Brightness b) => ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F6FEB),
      brightness: b,
    ),
    splashFactory: NoSplash.splashFactory,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Interview Handbook',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _DragScroll(),
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _mode,
      home: Shell(
        onTheme: () => setState(() =>
        _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark),
      ),
    );
  }
}

const _navItems = [
  (Icons.auto_stories_rounded, 'Learn'),
  (Icons.style_rounded, 'Practice'),
  (Icons.bookmark_rounded, 'Saved'),
];

class Shell extends StatefulWidget {
  const Shell({super.key, required this.onTheme});
  final VoidCallback onTheme;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with SingleTickerProviderStateMixin {
  final Library lib = Library(parseDoc(handbookContent));
  final AppState app = AppState();
  int _tab = 0;

  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  )..value = 1;
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, .025),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _fade, curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _fade.dispose();
    app.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == _tab) return;
    setState(() => _tab = i);
    _fade.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 860;
    return Scaffold(
      backgroundColor: p.bg0,
      body: Stack(
        children: [
          const Positioned.fill(child: _Aurora()),
          SafeArea(
            bottom: false,
            child: Row(
              children: [
                if (wide) _Rail(tab: _tab, onSelect: _select),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TopBar(onTheme: widget.onTheme),
                      Expanded(
                        child: FadeTransition(
                          opacity: _fade,
                          child: SlideTransition(
                            position: _slide,
                            child: IndexedStack(
                              index: _tab,
                              children: [
                                LearnPage(lib: lib, app: app),
                                PracticePage(lib: lib, app: app, active: _tab == 1),
                                SavedPage(
                                  lib: lib,
                                  app: app,
                                  onBrowse: () => _select(0),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!wide)
            Positioned(
              left: 0,
              right: 0,
              bottom: 14 + MediaQuery.paddingOf(context).bottom,
              child: _BottomNav(tab: _tab, onSelect: _select),
            ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onTheme});
  final VoidCallback onTheme;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: p.brand,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: _a(p.sky, .4), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: const Icon(Icons.flutter_dash, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Flutter Handbook',
                    style: TextStyle(
                        color: p.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.3)),
                Text('Interview preparation',
                    style: TextStyle(color: p.muted, fontSize: 12.5)),
              ],
            ),
          ),
          _Tap(
            onTap: onTheme,
            child: Container(
              width: 44,
              height: 44,
              decoration: glassBox(p, r: 22),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (c, a) => RotationTransition(
                  turns: Tween<double>(begin: .6, end: 1).animate(a),
                  child: FadeTransition(opacity: a, child: c),
                ),
                child: Icon(
                  p.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  key: ValueKey(p.dark),
                  color: p.dark ? p.amber : p.deep,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.tab, required this.onSelect});
  final int tab;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: p.dark ? _a(const Color(0xFF0F2038), .72) : _a(Colors.white, .8),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: p.line),
              boxShadow: [BoxShadow(color: _a(Colors.black, p.dark ? .4 : .1), blurRadius: 30, offset: const Offset(0, 10))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _navItems.length; i++)
                  _Tap(
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      decoration: BoxDecoration(
                        gradient: i == tab ? p.brand : null,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_navItems[i].$1,
                              size: 22, color: i == tab ? Colors.white : p.muted),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            child: i == tab
                                ? Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(_navItems[i].$2,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14)),
                            )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.tab, required this.onSelect});
  final int tab;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: 92,
      margin: const EdgeInsets.fromLTRB(16, 14, 0, 16),
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: glassBox(p, r: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _navItems.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: _Tap(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: 68,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    gradient: i == tab ? p.brand : null,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: i == tab
                        ? [BoxShadow(color: _a(p.sky, .35), blurRadius: 16, offset: const Offset(0, 6))]
                        : null,
                  ),
                  child: Column(
                    children: [
                      Icon(_navItems[i].$1,
                          size: 24, color: i == tab ? Colors.white : p.muted),
                      const SizedBox(height: 4),
                      Text(_navItems[i].$2,
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: i == tab ? Colors.white : p.muted)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================================
// Learn tab
// =============================================================================

class _Head {
  _Head(this.index, this.count);
  final int index;
  final int count;
}

class LearnPage extends StatelessWidget {
  const LearnPage({super.key, required this.lib, required this.app});
  final Library lib;
  final AppState app;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final q = app.query.trim().toLowerCase();
        bool ok(Entry e) {
          if (app.section != null && e.sectionIndex != app.section) return false;
          if (q.isNotEmpty && !e.hay.contains(q)) return false;
          return switch (app.status) {
            Status.all => true,
            Status.review => !app.mastered.contains(e.id),
            Status.done => app.mastered.contains(e.id),
          };
        }

        final rows = <Object>[];
        var shown = 0;
        for (var si = 0; si < lib.doc.sections.length; si++) {
          final es = lib.entries.where((e) => e.sectionIndex == si && ok(e)).toList();
          if (es.isEmpty) continue;
          rows.add(_Head(si, es.length));
          rows.addAll(es);
          shown += es.length;
        }

        final w = MediaQuery.sizeOf(context).width;
        final side = math.max(20.0, (w - 900) / 2);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 8, side, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Hero(lib: lib, app: app),
                    const SizedBox(height: 18),
                    _SearchBox(app: app, count: lib.entries.length),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        children: [
                          _Chip(
                            label: 'All topics',
                            icon: Icons.apps_rounded,
                            selected: app.section == null,
                            onTap: () => app.setSection(null),
                          ),
                          for (var i = 0; i < lib.doc.sections.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: _Chip(
                                label: lib.doc.sections[i].title,
                                selected: app.section == i,
                                onTap: () => app.setSection(app.section == i ? null : i),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Segment(app: app),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        shown == 0
                            ? 'No topics match'
                            : '$shown ${shown == 1 ? 'topic' : 'topics'}',
                        style: TextStyle(color: Pal.of(context).muted, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (rows.isEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 30, side, 120),
                sliver: SliverToBoxAdapter(
                  child: _Empty(
                    icon: Icons.search_off_rounded,
                    title: 'Nothing matches that',
                    body: 'Try a shorter word, or clear the filters above.',
                    action: _GradientButton(
                      label: 'Reset filters',
                      icon: Icons.refresh_rounded,
                      onTap: app.resetFilters,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 4, side, 130),
                sliver: SliverList.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, i) {
                    final r = rows[i];
                    if (r is _Head) {
                      return _SectionHead(
                        key: ValueKey('h${r.index}'),
                        title: lib.doc.sections[r.index].title,
                        count: r.count,
                        color: Pal.of(context).accents[r.index % 6],
                      );
                    }
                    final e = r as Entry;
                    return _EntryCard(key: ValueKey('e${e.id}'), e: e, app: app);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.lib, required this.app});
  final Library lib;
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final total = lib.entries.length;
    final done = app.mastered.length;
    final pct = total == 0 ? 0.0 : done / total;
    return LayoutBuilder(builder: (context, cons) {
      final compact = cons.maxWidth < 440;
      final ring = compact ? 84.0 : 108.0;
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - t)),
            child: Transform.scale(scale: .95 + .05 * t, child: child),
          ),
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A2F80), Color(0xFF1565D8), Color(0xFF13B9FD)],
            ),
            boxShadow: [
              BoxShadow(
                color: _a(const Color(0xFF1565D8), .45),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -50,
                top: -60,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [_a(const Color(0xFFFFB84D), .55), _a(const Color(0xFFFFB84D), 0)],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -40,
                bottom: -60,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _a(Colors.white, .07),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 18 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lib.doc.subtitle,
                                style: TextStyle(
                                  color: _a(Colors.white, .8),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _Shimmer(
                                child: Text(
                                  'Walk into the\ninterview ready.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: compact ? 25 : 34,
                                    height: 1.08,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: ring,
                          height: ring,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: pct),
                            duration: const Duration(milliseconds: 1100),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, __) => CustomPaint(
                              painter: _RingPainter(v),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${(v * 100).round()}%',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: compact ? 20 : 26,
                                      ),
                                    ),
                                    Text('ready',
                                        style: TextStyle(
                                            color: _a(Colors.white, .75), fontSize: 11.5)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: _Stat(value: total, label: 'Topics')),
                        const SizedBox(width: 10),
                        Expanded(child: _Stat(value: done, label: 'Mastered')),
                        const SizedBox(width: 10),
                        Expanded(child: _Stat(value: app.saved.length, label: 'Saved')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final int value;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _a(Colors.white, .14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _a(Colors.white, .16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CountUp(
            value,
            const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
          ),
          Text(label, style: TextStyle(color: _a(Colors.white, .78), fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v);
  final double v;
  @override
  void paint(Canvas canvas, Size s) {
    const stroke = 9.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, s.width - stroke, s.height - stroke);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = _a(Colors.white, .2),
    );
    if (v <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: const [Color(0xFFFFE2A8), Color(0xFFFFB84D), Color(0xFFFFE2A8)],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v;
}

/// A soft highlight that sweeps across the headline once every few seconds.
class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.child});
  final Widget child;
  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 4200))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        final s = _c.value * 1.8 - .4;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) => LinearGradient(
            colors: const [Colors.white, Color(0xFFFFE9B8), Colors.white],
            stops: [
              (s - .22).clamp(0.0, 1.0),
              s.clamp(0.0, 1.0),
              (s + .22).clamp(0.0, 1.0),
            ],
          ).createShader(r),
          child: child,
        );
      },
    );
  }
}

class _SearchBox extends StatefulWidget {
  const _SearchBox({required this.app, required this.count});
  final AppState app;
  final int count;
  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  final _c = TextEditingController();
  final _f = FocusNode();
  bool _focus = false;

  @override
  void initState() {
    super.initState();
    _f.addListener(() => setState(() => _focus = _f.hasFocus));
  }

  @override
  void dispose() {
    _c.dispose();
    _f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      decoration: glassBox(
        p,
        r: 22,
        border: _focus ? p.sky : null,
        shadow: _focus
            ? [BoxShadow(color: _a(p.sky, .3), blurRadius: 26, offset: const Offset(0, 8))]
            : null,
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.search_rounded,
                key: ValueKey(_focus),
                color: _focus ? p.sky : p.muted,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _c,
              focusNode: _f,
              onChanged: (v) {
                widget.app.setQuery(v);
                setState(() {});
              },
              cursorColor: p.sky,
              style: TextStyle(color: p.text, fontSize: 16),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Search ${widget.count} topics, like isolate or AAB',
                hintMaxLines: 1,
                hintStyle: TextStyle(color: p.muted, fontSize: 14.5),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: _c.text.isEmpty
                ? const SizedBox(key: ValueKey('none'), width: 12)
                : _Tap(
              key: const ValueKey('clear'),
              onTap: () {
                _c.clear();
                widget.app.setQuery('');
                setState(() {});
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Icon(Icons.close_rounded, color: p.muted, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.app});
  final AppState app;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    const labels = {
      Status.all: 'Everything',
      Status.review: 'Still to learn',
      Status.done: 'Mastered',
    };
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: glassBox(p, r: 18),
      child: Row(
        children: [
          for (final s in Status.values)
            Expanded(
              child: _Tap(
                scale: .97,
                onTap: () => app.setStatus(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: app.status == s ? p.brand : null,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    labels[s]!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: app.status == s ? Colors.white : p.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({super.key, required this.title, required this.count, required this.color});
  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [BoxShadow(color: _a(color, .6), blurRadius: 12)],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: p.text,
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w900,
                letterSpacing: -.5,
              ),
            ),
          ),
          Text('$count', style: TextStyle(color: p.muted, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// =============================================================================
// Entry card (expandable answer)
// =============================================================================

class _EntryCard extends StatelessWidget {
  const _EntryCard({super.key, required this.e, required this.app, this.showSection = false});
  final Entry e;
  final AppState app;
  final bool showSection;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final color = p.accents[e.sectionIndex % p.accents.length];
    final open = app.open.contains(e.id);
    final done = app.mastered.contains(e.id);
    final saved = app.saved.contains(e.id);
    final border = done
        ? _a(p.mint, .6)
        : open
        ? _a(color, .6)
        : p.line;
    final titleStyle = TextStyle(
      color: p.text,
      fontSize: 16.5,
      height: 1.32,
      fontWeight: FontWeight.w700,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: open ? p.glassHi : p.glass,
        borderRadius: BorderRadius.circular(open ? 26 : 20),
        border: Border.all(color: border, width: open ? 1.4 : 1),
        boxShadow: open
            ? [BoxShadow(color: _a(color, p.dark ? .22 : .18), blurRadius: 32, offset: const Offset(0, 12))]
            : (p.dark ? null : [BoxShadow(color: _a(p.deep, .06), blurRadius: 16, offset: const Offset(0, 6))]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Tap(
            scale: .992,
            onTap: () => app.toggle(app.open, e.id),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: done
                          ? p.good
                          : LinearGradient(colors: [color, _a(color, .65)]),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      switchInCurve: Curves.easeOutBack,
                      transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                      child: done
                          ? const Icon(Icons.check_rounded,
                          key: ValueKey('ok'), color: Colors.white, size: 26)
                          : e.qNum != null
                          ? Center(
                        key: const ValueKey('q'),
                        child: Text(
                          e.qNum!,
                          style: TextStyle(
                            color: p.dark ? p.bg0 : Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      )
                          : Icon(Icons.auto_stories_rounded,
                          key: const ValueKey('i'),
                          color: p.dark ? p.bg0 : Colors.white,
                          size: 22),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showSection)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(e.section.title,
                                style: TextStyle(
                                    color: color, fontSize: 12.5, fontWeight: FontWeight.w700)),
                          ),
                        Text.rich(
                          TextSpan(children: richSpans(p, e.title, titleStyle)),
                          style: titleStyle,
                        ),
                      ],
                    ),
                  ),
                  _Tap(
                    onTap: () => app.toggle(app.saved, e.id),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutBack,
                        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                        child: Icon(
                          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          key: ValueKey(saved),
                          color: saved ? p.amber : p.muted,
                        ),
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: open ? .5 : 0,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: p.muted, size: 28),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 340),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: open
                ? _CardBody(e: e, app: app)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({required this.e, required this.app});
  final Entry e;
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final done = app.mastered.contains(e.id);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      builder: (_, t, child) => Opacity(opacity: t, child: child),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 1, margin: const EdgeInsets.only(bottom: 14), color: p.line),
            SelectionArea(child: _Blocks(e.unit.blocks)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Tap(
                  onTap: () => app.setMastered(e.id, !done),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: done ? p.good : null,
                      color: done ? null : _a(p.sky, .12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutBack,
                          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                          child: Icon(
                            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            key: ValueKey(done),
                            size: 18,
                            color: done ? Colors.white : p.sky,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          done ? 'Mastered' : 'Mark as mastered',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: done ? Colors.white : p.sky,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _CopyButton(text: e.plain, label: 'Copy answer'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, required this.body, this.action});
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Column(
      children: [
        _Float(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: p.brand,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: _a(p.sky, .4), blurRadius: 30, offset: const Offset(0, 12))],
            ),
            child: Icon(icon, color: Colors.white, size: 44),
          ),
        ),
        const SizedBox(height: 22),
        Text(title,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.text, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(body,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 15, height: 1.5)),
        if (action != null) ...[const SizedBox(height: 22), action!],
      ],
    );
  }
}

// =============================================================================
// Practice tab: swipeable 3D flashcards
// =============================================================================

class PracticePage extends StatefulWidget {
  const PracticePage({super.key, required this.lib, required this.app, required this.active});
  final Library lib;
  final AppState app;
  final bool active;
  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  late List<Entry> _deck = List.of(widget.lib.questions);
  final _pc = PageController();
  final _focus = FocusNode();
  final _keys = <int, GlobalKey<_FlipCardState>>{};
  int _i = 0;
  bool _skip = false;

  @override
  void didUpdateWidget(PracticePage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _focus.requestFocus();
  }

  @override
  void dispose() {
    _pc.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _reset({bool shuffle = false}) {
    final d = widget.lib.questions
        .where((e) => !_skip || !widget.app.mastered.contains(e.id))
        .toList();
    if (shuffle) d.shuffle(math.Random());
    setState(() {
      _deck = d;
      _i = 0;
      _keys.clear();
    });
    if (_pc.hasClients) _pc.jumpToPage(0);
  }

  void _go(int delta) {
    final target = (_i + delta).clamp(0, _deck.length);
    _pc.animateToPage(
      target,
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
    );
  }

  KeyEventResult _onKey(FocusNode n, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
      _go(1);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _go(-1);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.space) {
      _keys[_i]?.currentState?.flip();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final total = _deck.length;
    final atEnd = _i >= total;
    return Focus(
      focusNode: _focus,
      autofocus: widget.active,
      canRequestFocus: widget.active,
      onKeyEvent: _onKey,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Flashcards',
                          style: TextStyle(
                              color: p.text,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.6)),
                    ),
                    Text(
                      total == 0 ? '0 / 0' : '${math.min(_i + 1, total)} / $total',
                      style: TextStyle(color: p.muted, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _Chip(
                        label: 'Shuffle',
                        icon: Icons.shuffle_rounded,
                        selected: false,
                        onTap: () => _reset(shuffle: true),
                      ),
                      const SizedBox(width: 8),
                      _Chip(
                        label: 'Skip mastered',
                        icon: Icons.done_all_rounded,
                        selected: _skip,
                        onTap: () {
                          _skip = !_skip;
                          _reset();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: total == 0 ? 1 : math.min(_i, total) / total),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      height: 7,
                      color: p.line,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: v.clamp(0.0, 1.0),
                        child: Container(decoration: BoxDecoration(gradient: p.brand)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: total + 1,
              onPageChanged: (v) => setState(() => _i = v),
              itemBuilder: (context, i) {
                if (i == total) {
                  return _DeckComplete(
                    mastered: widget.app.mastered.length,
                    onRestart: () => _reset(),
                  );
                }
                return AnimatedBuilder(
                  animation: _pc,
                  builder: (_, child) {
                    var page = _i.toDouble();
                    if (_pc.hasClients && _pc.position.haveDimensions) {
                      page = _pc.page ?? page;
                    }
                    final d = (page - i).abs().clamp(0.0, 1.0);
                    return Opacity(
                      opacity: 1 - .55 * d,
                      child: Transform.scale(scale: 1 - .09 * d, child: child),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 580),
                        child: SizedBox.expand(
                          child: _FlipCard(
                            key: _keys.putIfAbsent(i, () => GlobalKey<_FlipCardState>()),
                            entry: _deck[i],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          AnimatedOpacity(
            opacity: atEnd ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(
              ignoring: atEnd,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          _Tap(
                            onTap: _i > 0 ? () => _go(-1) : null,
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: glassBox(p, r: 27),
                              child: Icon(Icons.arrow_back_rounded,
                                  color: _i > 0 ? p.text : p.muted),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ActionBtn(
                              label: 'Still learning',
                              icon: Icons.replay_rounded,
                              color: p.amber,
                              filled: false,
                              onTap: () {
                                if (_i < total) {
                                  widget.app.setMastered(_deck[_i].id, false);
                                }
                                _go(1);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ActionBtn(
                              label: 'Got it',
                              icon: Icons.check_rounded,
                              color: p.mint,
                              filled: true,
                              onTap: () {
                                if (_i < total) {
                                  widget.app.setMastered(_deck[_i].id, true);
                                }
                                _go(1);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('Tap the card to flip. Swipe or use the arrow keys to move.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.filled,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final bool filled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return _Tap(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          gradient: filled ? p.good : null,
          color: filled ? null : _a(color, .14),
          borderRadius: BorderRadius.circular(27),
          border: Border.all(color: filled ? Colors.transparent : _a(color, .5)),
          boxShadow: filled
              ? [BoxShadow(color: _a(p.mint, .4), blurRadius: 20, offset: const Offset(0, 8))]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: filled ? Colors.white : color, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    color: filled ? Colors.white : color,
                    fontWeight: FontWeight.w800,
                    fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _FlipCard extends StatefulWidget {
  const _FlipCard({super.key, required this.entry});
  final Entry entry;
  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final Animation<double> _a1 =
  CurvedAnimation(parent: _c, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void flip() {
    final shown = _c.status == AnimationStatus.completed ||
        _c.status == AnimationStatus.forward;
    shown ? _c.reverse() : _c.forward();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return GestureDetector(
      onTap: flip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedBuilder(
          animation: _a1,
          builder: (_, __) {
            final angle = _a1.value * math.pi;
            final back = angle > math.pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateY(angle),
              child: back
                  ? Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(math.pi),
                child: _backFace(p),
              )
                  : _frontFace(p),
            );
          },
        ),
      ),
    );
  }

  Widget _frontFace(Pal p) {
    final e = widget.entry;
    const ts = TextStyle(
      color: Colors.white,
      fontSize: 26,
      height: 1.25,
      fontWeight: FontWeight.w900,
      letterSpacing: -.5,
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A2F80), Color(0xFF1565D8), Color(0xFF13B9FD)],
        ),
        boxShadow: [BoxShadow(color: _a(const Color(0xFF1565D8), .5), blurRadius: 40, offset: const Offset(0, 18))],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -60,
            top: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_a(const Color(0xFFFFB84D), .5), _a(const Color(0xFFFFB84D), 0)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _a(Colors.white, .16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          e.section.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text('Q${e.qNum}',
                        style: TextStyle(
                            color: _a(Colors.white, .85),
                            fontWeight: FontWeight.w900,
                            fontSize: 18)),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Text.rich(
                        TextSpan(children: richSpans(p, e.title, ts)),
                        style: ts,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: _Float(
                    dy: 5,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.touch_app_rounded, color: _a(Colors.white, .85), size: 20),
                        const SizedBox(width: 8),
                        Text('Tap to see the answer',
                            style: TextStyle(color: _a(Colors.white, .85), fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _backFace(Pal p) {
    final e = widget.entry;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: _a(p.sky, .5), width: 1.4),
        boxShadow: [BoxShadow(color: _a(p.sky, .25), blurRadius: 36, offset: const Offset(0, 16))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(gradient: p.good, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text('Answer',
                  style: TextStyle(color: p.mint, fontWeight: FontWeight.w800, fontSize: 14)),
              const Spacer(),
              Text('Q${e.qNum}',
                  style: TextStyle(color: p.muted, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 14),
              child: _Blocks(e.unit.blocks),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckComplete extends StatelessWidget {
  const _DeckComplete({required this.mastered, required this.onRestart});
  final int mastered;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Stack(
      children: [
        const Positioned.fill(child: _Confetti()),
        Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
            child: _Empty(
              icon: Icons.emoji_events_rounded,
              title: 'Deck complete',
              body: '$mastered topics marked as mastered so far.\nShuffle and go again to lock them in.',
              action: _GradientButton(
                label: 'Start again',
                icon: Icons.replay_rounded,
                onTap: onRestart,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Confetti extends StatefulWidget {
  const _Confetti();
  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))
    ..forward();
  late final List<_Bit> _bits = () {
    final r = math.Random(7);
    const colors = [
      Color(0xFF22BFFF),
      Color(0xFF34E0B0),
      Color(0xFFFFB84D),
      Color(0xFFFF7A7A),
      Color(0xFF8AA4FF),
    ];
    return List.generate(
      46,
          (_) => _Bit(
        angle: -math.pi * (.1 + .8 * r.nextDouble()),
        speed: 260 + 420 * r.nextDouble(),
        size: 6 + 7 * r.nextDouble(),
        spin: 3 + 8 * r.nextDouble(),
        color: colors[r.nextInt(colors.length)],
      ),
    );
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _ConfettiPainter(_c.value, _bits)),
      ),
    );
  }
}

class _Bit {
  _Bit({
    required this.angle,
    required this.speed,
    required this.size,
    required this.spin,
    required this.color,
  });
  final double angle, speed, size, spin;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.bits);
  final double t;
  final List<_Bit> bits;
  @override
  void paint(Canvas canvas, Size s) {
    final origin = Offset(s.width / 2, s.height * .42);
    for (final b in bits) {
      final pos = origin +
          Offset(math.cos(b.angle) * b.speed * t,
              math.sin(b.angle) * b.speed * t + 640 * t * t);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(b.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: b.size, height: b.size * .55),
          const Radius.circular(2),
        ),
        Paint()..color = _a(b.color, (1 - t).clamp(0.0, 1.0)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

// =============================================================================
// Saved tab
// =============================================================================

class SavedPage extends StatelessWidget {
  const SavedPage({super.key, required this.lib, required this.app, required this.onBrowse});
  final Library lib;
  final AppState app;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final items = lib.entries.where((e) => app.saved.contains(e.id)).toList();
        final w = MediaQuery.sizeOf(context).width;
        final side = math.max(20.0, (w - 900) / 2);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 10, side, 14),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saved',
                        style: TextStyle(
                            color: p.text,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.6)),
                    const SizedBox(height: 4),
                    Text(
                      items.isEmpty
                          ? 'Your revision list lives here.'
                          : '${items.length} ${items.length == 1 ? 'topic' : 'topics'} to revisit before the interview.',
                      style: TextStyle(color: p.muted, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side + 10, 50, side + 10, 120),
                sliver: SliverToBoxAdapter(
                  child: _Empty(
                    icon: Icons.bookmark_add_rounded,
                    title: 'Nothing saved yet',
                    body: 'Tap the bookmark on any question and it shows up here for a quick last-minute read.',
                    action: _GradientButton(
                      label: 'Browse questions',
                      icon: Icons.auto_stories_rounded,
                      onTap: onBrowse,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 0, side, 130),
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) => _EntryCard(
                    key: ValueKey('s${items[i].id}'),
                    e: items[i],
                    app: app,
                    showSection: true,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}