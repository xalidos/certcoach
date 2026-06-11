import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';

/// Career Mode (PRD §22) + Learning Journey Map (§24): a long-term progression
/// ladder. The current stage is derived from accumulated XP.
class CareerModeScreen extends ConsumerWidget {
  const CareerModeScreen({super.key});

  static const _stages = [
    _Stage('Intern', 0, '☁️', 'Cloud Village'),
    _Stage('Junior Engineer', 150, '🌱', 'Azure City'),
    _Stage('Cloud Engineer', 400, '⚙️', 'Service District'),
    _Stage('Senior Engineer', 800, '🔧', 'Security Gate'),
    _Stage('Solution Architect', 1400, '🏛️', 'Governance Tower'),
    _Stage('Enterprise Architect', 2200, '👑', 'Architect Castle'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xp = ref.watch(progressControllerProvider).value?.xp ?? 0;
    var currentIndex = 0;
    for (var i = 0; i < _stages.length; i++) {
      if (xp >= _stages[i].xpRequired) currentIndex = i;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Career Mode')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Karyera yolu',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text('$xp XP toplanıb',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          for (var i = 0; i < _stages.length; i++)
            _StageNode(
              stage: _stages[i],
              isLast: i == _stages.length - 1,
              reached: i <= currentIndex,
              current: i == currentIndex,
              nextXp: i < _stages.length - 1
                  ? _stages[i + 1].xpRequired
                  : null,
              currentXp: xp,
            ),
        ],
      ),
    );
  }
}

class _StageNode extends StatelessWidget {
  const _StageNode({
    required this.stage,
    required this.isLast,
    required this.reached,
    required this.current,
    required this.nextXp,
    required this.currentXp,
  });

  final _Stage stage;
  final bool isLast;
  final bool reached;
  final bool current;
  final int? nextXp;
  final int currentXp;

  @override
  Widget build(BuildContext context) {
    final color = current
        ? AppColors.accent
        : reached
            ? AppColors.success
            : Theme.of(context).colorScheme.outline;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withValues(alpha: 0.18),
                child: Text(stage.emoji, style: const TextStyle(fontSize: 20)),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                      width: 3, color: color.withValues(alpha: 0.4)),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Card(
                color: current ? AppColors.accent.withValues(alpha: 0.07) : null,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(stage.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                          ),
                          if (current)
                            const Chip(
                              label: Text('Sən buradasan'),
                              visualDensity: VisualDensity.compact,
                            )
                          else if (reached)
                            const Icon(Icons.check_circle,
                                color: AppColors.success, size: 20),
                        ],
                      ),
                      Text('${stage.region} • ${stage.xpRequired} XP',
                          style: Theme.of(context).textTheme.bodySmall),
                      if (current && nextXp != null) ...[
                        const SizedBox(height: 8),
                        Text('Növbəti mərhələ: ${nextXp! - currentXp} XP qalıb',
                            style: Theme.of(context).textTheme.labelMedium),
                      ],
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

class _Stage {
  const _Stage(this.title, this.xpRequired, this.emoji, this.region);
  final String title;
  final int xpRequired;
  final String emoji;
  final String region;
}
