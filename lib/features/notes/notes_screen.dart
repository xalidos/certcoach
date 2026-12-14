import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/widgets/note_image.dart';

/// List of the reading-notes chapters of the selected certification.
class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kitab qeydləri')),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Kontent yüklənmədi: $e')),
        data: (repo) {
          final notes = repo.certification.notes;
          if (notes.isEmpty) {
            return const Center(child: Text('Bu sertifikat üçün qeyd yoxdur.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.seed.withValues(alpha: 0.12),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(color: AppColors.seed),
                  ),
                ),
                title: Text(notes[i].title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notes/$i'),
              ),
            ),
          );
        },
      ),
    );
  }
}

final _notesTextProvider = FutureProvider.family<String, String>(
  (ref, asset) => rootBundle.loadString(asset),
);

/// One chapter of the notes, rendered from its markup file.
class NotesChapterScreen extends ConsumerWidget {
  const NotesChapterScreen({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentLoadProvider);
    return content.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (repo) {
        final notes = repo.certification.notes;
        if (index < 0 || index >= notes.length) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Fəsil tapılmadı.')),
          );
        }
        final chapter = notes[index];
        final text = ref.watch(_notesTextProvider(chapter.asset));
        return Scaffold(
          appBar: AppBar(
            title: Text(
              chapter.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: text.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Fayl açılmadı: $e')),
            data: (src) {
              final blocks = parseNotes(src);
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                itemCount: blocks.length + 1,
                itemBuilder: (context, i) {
                  if (i == blocks.length) {
                    return _ChapterNav(index: index, count: notes.length);
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: blocks[i].build(context),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _ChapterNav extends StatelessWidget {
  const _ChapterNav({required this.index, required this.count});
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          if (index > 0)
            OutlinedButton.icon(
              onPressed: () => context.pushReplacement('/notes/${index - 1}'),
              icon: const Icon(Icons.chevron_left),
              label: const Text('Əvvəlki fəsil'),
            ),
          const Spacer(),
          if (index < count - 1)
            FilledButton.icon(
              onPressed: () => context.pushReplacement('/notes/${index + 1}'),
              icon: const Icon(Icons.chevron_right),
              label: const Text('Növbəti fəsil'),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Markup
//
// The notes use a small line-based markup:
//   # title, !sub subtitle, ## and ### headings, - bullet, -- nested bullet,
//   | a | b | table rows (first row is the header), >> Title starts a box
//   whose lines start with "> ", --- is a divider, !img path | caption,
//   and inline **bold**, *italic* and `code`.
// ---------------------------------------------------------------------------

abstract class NoteBlock {
  Widget build(BuildContext context);
}

List<NoteBlock> parseNotes(String src) {
  final lines = src.replaceAll('\r\n', '\n').split('\n');
  final blocks = <NoteBlock>[];
  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final t = line.trimRight();
    if (t.isEmpty) {
      i++;
      continue;
    }
    if (t == '---') {
      blocks.add(_DividerBlock());
      i++;
    } else if (t.startsWith('### ')) {
      blocks.add(_HeadingBlock(t.substring(4), 3));
      i++;
    } else if (t.startsWith('## ')) {
      blocks.add(_HeadingBlock(t.substring(3), 2));
      i++;
    } else if (t.startsWith('# ')) {
      blocks.add(_HeadingBlock(t.substring(2), 1));
      i++;
    } else if (t.startsWith('!sub ')) {
      blocks.add(_SubtitleBlock(t.substring(5)));
      i++;
    } else if (t.startsWith('!img ')) {
      final rest = t.substring(5);
      final bar = rest.indexOf('|');
      final path = (bar < 0 ? rest : rest.substring(0, bar)).trim();
      final caption = bar < 0 ? '' : rest.substring(bar + 1).trim();
      blocks.add(_ImageBlock(path, caption));
      i++;
    } else if (t.startsWith('>> ') || t == '>>') {
      final title = t.length > 3 ? t.substring(3).trim() : '';
      i++;
      final body = <String>[];
      while (i < lines.length &&
          lines[i].startsWith('>') &&
          !lines[i].startsWith('>>')) {
        body.add(lines[i].length > 1 ? lines[i].substring(1).trimLeft() : '');
        i++;
      }
      blocks.add(_BoxBlock(title, body));
    } else if (t.startsWith('>')) {
      final body = <String>[];
      while (i < lines.length &&
          lines[i].startsWith('>') &&
          !lines[i].startsWith('>>')) {
        body.add(lines[i].length > 1 ? lines[i].substring(1).trimLeft() : '');
        i++;
      }
      blocks.add(_BoxBlock('', body));
    } else if (t.startsWith('|')) {
      final rows = <List<String>>[];
      while (i < lines.length && lines[i].trimLeft().startsWith('|')) {
        rows.add(_splitRow(lines[i].trim()));
        i++;
      }
      blocks.add(_TableBlock(rows));
    } else if (t.startsWith('- ') || t.startsWith('-- ')) {
      final items = <(int, String)>[];
      while (i < lines.length) {
        final l = lines[i].trimRight();
        if (l.startsWith('-- ')) {
          items.add((1, l.substring(3)));
        } else if (l.startsWith('- ')) {
          items.add((0, l.substring(2)));
        } else {
          break;
        }
        i++;
      }
      blocks.add(_ListBlock(items));
    } else {
      final para = <String>[];
      while (i < lines.length) {
        final l = lines[i].trimRight();
        if (l.isEmpty || _startsBlock(l)) break;
        para.add(l);
        i++;
      }
      blocks.add(_ParagraphBlock(para.join(' ')));
    }
  }
  return blocks;
}

bool _startsBlock(String l) =>
    l == '---' ||
    l.startsWith('#') ||
    l.startsWith('!sub ') ||
    l.startsWith('!img ') ||
    l.startsWith('>') ||
    l.startsWith('|') ||
    l.startsWith('- ') ||
    l.startsWith('-- ');

List<String> _splitRow(String row) {
  var r = row;
  if (r.startsWith('|')) r = r.substring(1);
  if (r.endsWith('|')) r = r.substring(0, r.length - 1);
  return r.split('|').map((c) => c.trim()).toList();
}

/// Turns **bold**, *italic* and `code` into styled spans.
TextSpan inlineSpan(String text, TextStyle? base) {
  final spans = <InlineSpan>[];
  final re = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`|\*([^*]+)\*');
  var pos = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > pos) spans.add(TextSpan(text: text.substring(pos, m.start)));
    if (m.group(1) != null) {
      spans.add(
        TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    } else if (m.group(2) != null) {
      spans.add(
        TextSpan(
          text: m.group(2),
          style: TextStyle(
            fontFamily: 'monospace',
            backgroundColor: Colors.grey.withValues(alpha: 0.15),
          ),
        ),
      );
    } else {
      spans.add(
        TextSpan(
          text: m.group(3),
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }
    pos = m.end;
  }
  if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
  return TextSpan(style: base, children: spans);
}

Widget _rich(BuildContext context, String text, {TextStyle? style}) {
  final base =
      style ?? Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5);
  return Text.rich(inlineSpan(text, base));
}

class _HeadingBlock extends NoteBlock {
  _HeadingBlock(this.text, this.level);
  final String text;
  final int level;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final style = switch (level) {
      1 => tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
      2 => tt.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.seed,
      ),
      _ => tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    };
    return Padding(
      padding: EdgeInsets.only(top: level == 1 ? 0 : 8),
      child: _rich(context, text, style: style),
    );
  }
}

class _SubtitleBlock extends NoteBlock {
  _SubtitleBlock(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => _rich(
    context,
    text,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _ParagraphBlock extends NoteBlock {
  _ParagraphBlock(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => _rich(context, text);
}

class _DividerBlock extends NoteBlock {
  @override
  Widget build(BuildContext context) => const Divider(height: 24);
}

class _ImageBlock extends NoteBlock {
  _ImageBlock(this.asset, this.caption);
  final String asset;
  final String caption;

  @override
  Widget build(BuildContext context) =>
      NoteImage(asset: asset, caption: caption);
}

class _ListBlock extends NoteBlock {
  _ListBlock(this.items);
  final List<(int, String)> items;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (level, text) in items)
          Padding(
            padding: EdgeInsets.only(left: level * 20.0, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(level == 0 ? '•  ' : '◦  ', style: style),
                Expanded(child: _rich(context, text, style: style)),
              ],
            ),
          ),
      ],
    );
  }
}

class _BoxBlock extends NoteBlock {
  _BoxBlock(this.title, this.lines);
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(height: 1.45);
    final children = <Widget>[];
    final para = <String>[];
    void flush() {
      if (para.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _rich(context, para.join(' '), style: style),
          ),
        );
        para.clear();
      }
    }

    for (final l in lines) {
      if (l.isEmpty) {
        flush();
      } else if (l.startsWith('- ')) {
        flush();
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: style),
                Expanded(child: _rich(context, l.substring(2), style: style)),
              ],
            ),
          ),
        );
      } else {
        para.add(l);
      }
    }
    flush();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.seed.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: AppColors.seed, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.seed,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

class _TableBlock extends NoteBlock {
  _TableBlock(this.rows);
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final cols = rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35);
    final border = Theme.of(context).dividerColor;
    return Table(
      border: TableBorder.all(color: border, width: 0.6),
      columnWidths: {for (var c = 0; c < cols; c++) c: const FlexColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      children: [
        for (var r = 0; r < rows.length; r++)
          TableRow(
            decoration: r == 0
                ? BoxDecoration(color: AppColors.seed.withValues(alpha: 0.10))
                : null,
            children: [
              for (var c = 0; c < cols; c++)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: _rich(
                    context,
                    c < rows[r].length ? rows[r][c] : '',
                    style: r == 0
                        ? style?.copyWith(fontWeight: FontWeight.bold)
                        : style,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
