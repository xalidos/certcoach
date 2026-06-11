import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';

/// Architecture Builder (PRD §14, simplified): pick the Azure services that
/// satisfy a requirement; the system checks against the expected set and
/// explains. Foundation for AZ-305 / System Design later.
class ArchitectureBuilderScreen extends ConsumerStatefulWidget {
  const ArchitectureBuilderScreen({super.key});

  @override
  ConsumerState<ArchitectureBuilderScreen> createState() =>
      _ArchitectureBuilderScreenState();
}

class _ArchitectureBuilderScreenState
    extends ConsumerState<ArchitectureBuilderScreen> {
  static const _services = [
    'App Service',
    'Azure VM',
    'Azure SQL',
    'Blob Storage',
    'CDN',
    'Key Vault',
    'Load Balancer',
    'Azure DNS',
  ];

  static const _challenges = [
    _Challenge(
      title: 'Şəkilli veb tətbiq',
      requirement:
          'Serveri idarə etmədən bir web API host et, istifadəçi şəkillərini ucuz saxla və sirləri təhlükəsiz tut.',
      correct: {'App Service', 'Blob Storage', 'Key Vault'},
      explanation:
          'App Service (PaaS) serversiz host edir, Blob Storage şəkillər üçün ucuzdur, Key Vault sirləri saxlayır. VM/SQL bu iş üçün lazım deyil.',
    ),
    _Challenge(
      title: 'Qlobal sürətli paylama',
      requirement:
          'Statik məzmunu dünya üzrə sürətli çatdır və yükü bölüşdür.',
      correct: {'Blob Storage', 'CDN', 'Load Balancer'},
      explanation:
          'Blob Storage məzmunu saxlayır, CDN qlobal keşləyir, Load Balancer yükü bölüşdürür.',
    ),
  ];

  int _challengeIndex = 0;
  final Set<String> _selected = {};
  bool _checked = false;

  _Challenge get _challenge => _challenges[_challengeIndex];

  void _check() {
    setState(() => _checked = true);
    if (_selected.length == _challenge.correct.length &&
        _selected.containsAll(_challenge.correct)) {
      ref.read(progressControllerProvider.notifier).awardXp(30);
    }
  }

  void _nextChallenge() {
    setState(() {
      _challengeIndex = (_challengeIndex + 1) % _challenges.length;
      _selected.clear();
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final correct = _checked &&
        _selected.length == _challenge.correct.length &&
        _selected.containsAll(_challenge.correct);
    return Scaffold(
      appBar: AppBar(title: const Text('Architecture Builder')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppColors.seed.withValues(alpha: 0.06),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_challenge.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(_challenge.requirement),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Servisləri seç:',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _services)
                FilterChip(
                  label: Text(s),
                  selected: _selected.contains(s),
                  onSelected: _checked
                      ? null
                      : (v) => setState(() {
                            if (v) {
                              _selected.add(s);
                            } else {
                              _selected.remove(s);
                            }
                          }),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (!_checked)
            FilledButton(
              onPressed: _selected.isEmpty ? null : _check,
              child: const Text('Yoxla'),
            )
          else ...[
            Card(
              color: (correct ? AppColors.success : AppColors.danger)
                  .withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(correct ? 'Düzgün arxitektura! +30 XP ✓' : 'Tam düz deyil',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: correct
                                ? AppColors.success
                                : AppColors.danger)),
                    const SizedBox(height: 6),
                    Text('Düzgün dəst: ${_challenge.correct.join(", ")}'),
                    const SizedBox(height: 6),
                    Text(_challenge.explanation),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _nextChallenge,
              child: const Text('Növbəti tapşırıq'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Challenge {
  const _Challenge({
    required this.title,
    required this.requirement,
    required this.correct,
    required this.explanation,
  });
  final String title;
  final String requirement;
  final Set<String> correct;
  final String explanation;
}
