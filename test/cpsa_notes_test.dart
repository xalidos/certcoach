import 'dart:convert';
import 'dart:io';

import 'package:certcoach/core/models/certification.dart';
import 'package:certcoach/core/models/content_block.dart';
import 'package:certcoach/core/models/enums.dart';
import 'package:certcoach/features/notes/notes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dir = 'assets/data/certifications/cpsa_f';

  test('every lesson picture exists and has a caption', () {
    final json =
        jsonDecode(File('$dir/lessons.json').readAsStringSync())
            as Map<String, dynamic>;
    var images = 0;
    for (final l in json['lessons'] as List<dynamic>) {
      for (final b
          in (l as Map<String, dynamic>)['contentBlocks'] as List<dynamic>) {
        final block = ContentBlock.fromJson(b as Map<String, dynamic>);
        if (block.type != ContentBlockType.image) continue;
        images++;
        expect(File(block.image!).existsSync(), isTrue, reason: block.image);
        expect(block.text, isNotEmpty);
      }
    }
    expect(images, greaterThan(40));
  });

  test('notes chapters load, parse and point to existing pictures', () {
    final cert = Certification.fromJson(
      jsonDecode(File('$dir/certification.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    expect(cert.notes, hasLength(6));
    for (final ch in cert.notes) {
      final src = File(ch.asset).readAsStringSync();
      expect(parseNotes(src), isNotEmpty);
      for (final m in RegExp(r'^!img (\S+)', multiLine: true).allMatches(src)) {
        expect(File(m.group(1)!).existsSync(), isTrue, reason: m.group(1));
      }
    }
  });

  testWidgets('a notes chapter renders without layout errors', (tester) async {
    final blocks = parseNotes(File('$dir/notes/ch4.md').readAsStringSync());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [for (final b in blocks) Builder(builder: b.build)],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
