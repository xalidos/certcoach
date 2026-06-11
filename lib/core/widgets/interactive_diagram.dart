import 'package:flutter/material.dart';

import '../../app/theme.dart';

class DiagramNode {
  const DiagramNode(this.label, this.explanation);
  final String label;
  final String explanation;
}

/// Clickable diagrams (PRD §23): each node opens an explanation. Diagram data
/// is keyed by the lesson's diagramId; unknown ids fall back to a label chip.
const _diagrams = <String, List<DiagramNode>>{
  'cloud-basic-001': [
    DiagramNode('User', 'İstifadəçi internet üzərindən xidmətə qoşulur.'),
    DiagramNode('Internet', 'Resurslara çıxış internet üzərindən olur.'),
    DiagramNode('Compute', 'VM / App Service — kodu işlədən emal gücü.'),
    DiagramNode('Storage', 'Blob / disk — məlumatın saxlandığı yer.'),
  ],
  'azure-hierarchy-001': [
    DiagramNode('Region', 'Datacenter-lərin yerləşdiyi coğrafi ərazi.'),
    DiagramNode('Availability Zone', 'Region daxilində fiziki ayrı datacenter.'),
    DiagramNode('Resource Group', 'Resursları birləşdirən məntiqi konteyner.'),
    DiagramNode('Resource', 'VM, SQL, Storage kimi konkret xidmət.'),
  ],
};

class InteractiveDiagram extends StatelessWidget {
  const InteractiveDiagram({super.key, required this.diagramId});
  final String diagramId;

  @override
  Widget build(BuildContext context) {
    final nodes = _diagrams[diagramId];
    if (nodes == null) {
      return Container(
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text('📊 $diagramId'),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.seed.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.seed.withValues(alpha: 0.2)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < nodes.length; i++) ...[
              _Node(node: nodes[i]),
              if (i < nodes.length - 1)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.arrow_forward, size: 18),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.node});
  final DiagramNode node;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(node.label),
          content: Text(node.explanation),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Bağla')),
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.seed.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Text(node.label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            const Icon(Icons.touch_app, size: 13, color: AppColors.seed),
          ],
        ),
      ),
    );
  }
}
