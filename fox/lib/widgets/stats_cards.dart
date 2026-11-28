import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/diary_entry.dart';
import '../helpers/database_helper.dart';
import '../helpers/rating_palette.dart';

/// Card statistica singola riutilizzabile.
class _StatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String value;

  const _StatCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: SizedBox(
        width: 120,
        height: 160,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  // Segue il tema: il grigio fisso spariva sul fondo notturno.
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mostra 4 statistiche (valutazioni totali, media, mese corrente, migliore)
/// con una singola query al database.
class StatsCards extends StatelessWidget {
  const StatsCards({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<List<DiaryEntry>>(
      future: DatabaseHelper().getAllEntries(),
      builder: (context, snapshot) {
        // Valori di default finché i dati non arrivano
        final entries = snapshot.data ?? [];
        final now = DateTime.now();

        final total = entries.length;

        final avg = entries.isEmpty
            ? 0.0
            : entries.map((e) => e.rating).reduce((a, b) => a + b) /
                entries.length;

        final thisMonth = entries.where((e) {
          final d = DateTime.parse(e.date);
          return d.year == now.year && d.month == now.month;
        }).length;

        final best = entries.isEmpty
            ? 0
            : entries.map((e) => e.rating).reduce((a, b) => a > b ? a : b);

        final avgColor = entries.isNotEmpty
            ? RatingPalette.of(context, avg.round())
            : RatingPalette.of(context, 8);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: l10n.valutazioni,
                      icon: Icons.star_rounded,
                      color: cs.primary,
                      value: snapshot.hasData ? '$total' : '--',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: l10n.media,
                      icon: Icons.trending_up,
                      color: avgColor,
                      value: snapshot.hasData && entries.isNotEmpty
                          ? avg.toStringAsFixed(1)
                          : '--',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: l10n.thisM,
                      icon: Icons.calendar_month,
                      color: isDark
                          ? const Color(0xFFEAA854)
                          : const Color(0xFFD98A2B),
                      value: snapshot.hasData ? '$thisMonth' : '--',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: l10n.best,
                      icon: Icons.emoji_events,
                      color: isDark
                          ? const Color(0xFFB594E0)
                          : const Color(0xFF8E6BBF),
                      value: snapshot.hasData && entries.isNotEmpty
                          ? '$best'
                          : '--',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
