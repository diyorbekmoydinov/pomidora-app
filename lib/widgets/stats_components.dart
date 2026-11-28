import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/theme.dart';

class SummaryCard extends ConsumerWidget {
  final String emoji, label, value, sub;
  final LinearGradient gradient;

  const SummaryCard({
    super.key,
    required this.emoji,
    required this.label,
    required this.value,
    required this.sub,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gradient.colors.first.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ShaderMask(
            shaderCallback: (rect) => gradient.createShader(rect),
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(
              color: context.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class RecordRow extends ConsumerWidget {
  final String emoji, label, value;
  final bool isLast;

  const RecordRow({
    super.key,
    required this.emoji,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    color: context.textSecondary,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: context.dividerColor,
          ),
      ],
    );
  }
}

class GitHubHeatmap extends ConsumerWidget {
  final List<Map<String, dynamic>> stats;

  const GitHubHeatmap({super.key, required this.stats});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    int maxCount = 1;
    for (final s in stats) {
      final c = s['pomodoroCount'] as int? ?? 0;
      if (c > maxCount) maxCount = c;
    }

    final chronoSorted = stats;
    final List<List<Map<String, dynamic>>> weeks = [];
    for (int i = 0; i < chronoSorted.length; i += 7) {
      weeks.add(chronoSorted.sublist(i, (i + 7 > chronoSorted.length) ? chronoSorted.length : i + 7));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: weeks.map((week) {
          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Column(
              children: week.map((s) {
                final count = s['pomodoroCount'] as int? ?? 0;
                final intensity = count == 0 ? 0.0 : (count / maxCount).clamp(0.2, 1.0);

                return Tooltip(
                  message: '${s['date']}: $count 🍅',
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: count == 0
                          ? context.cardElevated
                          : AppColors.success.withValues(alpha: intensity),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}
