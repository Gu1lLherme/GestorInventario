import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';

class AssetDistributionChart extends StatelessWidget {
  const AssetDistributionChart({super.key, required this.items});

  final List<Bem> items;

  static const _colors = [
    AppColors.neutral,
    AppColors.secondary,
    AppColors.tertiary,
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFF0891B2),
  ];

  @override
  Widget build(BuildContext context) {
    final grouped = <String, double>{};
    for (final item in items.where(
      (item) => item.natureza == 'ativo' && item.valor > 0,
    )) {
      grouped.update(
        item.tipo,
        (value) => value + item.valor,
        ifAbsent: () => item.valor,
      );
    }
    final ordered = grouped.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final entries = <_AssetSlice>[];
    for (var index = 0; index < ordered.length; index++) {
      final entry = ordered[index];
      entries.add(
        _AssetSlice(
          label: _assetLabel(entry.key),
          value: entry.value,
          color: _colors[index % _colors.length],
        ),
      );
    }
    final total = entries.fold<double>(0, (sum, item) => sum + item.value);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Composição dos ativos',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text('Distribuição do patrimônio por categoria.'),
          const SizedBox(height: AppSpacing.lg),
          if (entries.isEmpty)
            const _ChartEmpty(
              message: 'Cadastre bens para visualizar a composição.',
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final chart = Semantics(
                  label: entries
                      .map(
                        (item) => '${item.label}: ${formatMoney(item.value)}',
                      )
                      .join(', '),
                  child: SizedBox.square(
                    dimension: 164,
                    child: CustomPaint(
                      painter: _DonutPainter(entries: entries, total: total),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${entries.length}',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const Text('categorias'),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                final legend = Column(
                  children: [
                    for (final item in entries.take(6))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(item.value / total * 100).round()}%',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                  ],
                );
                if (constraints.maxWidth >= 440) {
                  return Row(
                    children: [
                      chart,
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(child: legend),
                    ],
                  );
                }
                return Column(
                  children: [
                    chart,
                    const SizedBox(height: AppSpacing.lg),
                    legend,
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class CashFlowChart extends StatelessWidget {
  const CashFlowChart({super.key, required this.transactions});

  final List<Transacao> transactions;

  @override
  Widget build(BuildContext context) {
    final points = _cashFlowPoints(transactions);
    final maximum = points.fold<double>(
      0,
      (value, point) => math.max(value, math.max(point.income, point.expense)),
    );
    final income = points.fold<double>(0, (sum, item) => sum + item.income);
    final expense = points.fold<double>(0, (sum, item) => sum + item.expense);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Fluxo financeiro',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text('Entradas e saídas nos últimos seis meses.'),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: const [
              _ChartLegend(color: AppColors.secondary, label: 'Entradas'),
              _ChartLegend(color: AppColors.danger, label: 'Saídas'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (maximum == 0)
            const _ChartEmpty(
              message: 'As movimentações aparecerão aqui após o primeiro lançamento.',
            )
          else ...[
            Semantics(
              label:
                  'Fluxo financeiro. Entradas: ${formatMoney(income)}. Saídas: ${formatMoney(expense)}.',
              child: SizedBox(
                height: 170,
                child: CustomPaint(
                  painter: _CashFlowPainter(points: points, maximum: maximum),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                for (final point in points)
                  Expanded(
                    child: Text(
                      point.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ChartEmpty extends StatelessWidget {
  const _ChartEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 164),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.control),
      border: Border.all(color: AppColors.border),
    ),
    alignment: Alignment.center,
    child: Text(message, textAlign: TextAlign.center),
  );
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.labelMedium),
    ],
  );
}

class _AssetSlice {
  const _AssetSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.entries, required this.total});

  final List<_AssetSlice> entries;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.min(size.width, size.height) * 0.16;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final background = Paint()
      ..color = AppColors.hover
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, background);

    var start = -math.pi / 2;
    for (final entry in entries) {
      final sweep = math.pi * 2 * (entry.value / total);
      final paint = Paint()
        ..color = entry.color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.butt
        ..strokeWidth = stroke;
      canvas.drawArc(arcRect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    if (oldDelegate.total != total ||
        oldDelegate.entries.length != entries.length) {
      return true;
    }
    for (var index = 0; index < entries.length; index++) {
      final current = entries[index];
      final previous = oldDelegate.entries[index];
      if (current.label != previous.label ||
          current.value != previous.value ||
          current.color != previous.color) {
        return true;
      }
    }
    return false;
  }
}

class _CashFlowPoint {
  const _CashFlowPoint({
    required this.label,
    required this.income,
    required this.expense,
  });

  final String label;
  final double income;
  final double expense;
}

class _CashFlowPainter extends CustomPainter {
  const _CashFlowPainter({required this.points, required this.maximum});

  final List<_CashFlowPoint> points;
  final double maximum;

  @override
  void paint(Canvas canvas, Size size) {
    final baseline = size.height - 2;
    final groupWidth = size.width / points.length;
    final barWidth = math.min(18.0, groupWidth * 0.25);
    final availableHeight = size.height - 10;
    final guide = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var line = 0; line <= 3; line++) {
      final y = availableHeight * line / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
    }

    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      final center = groupWidth * index + groupWidth / 2;
      _drawBar(
        canvas,
        center - barWidth - 2,
        baseline,
        barWidth,
        availableHeight * point.income / maximum,
        AppColors.secondary,
      );
      _drawBar(
        canvas,
        center + 2,
        baseline,
        barWidth,
        availableHeight * point.expense / maximum,
        AppColors.danger,
      );
    }
  }

  void _drawBar(
    Canvas canvas,
    double left,
    double baseline,
    double width,
    double height,
    Color color,
  ) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, baseline - height, width, height),
      const Radius.circular(4),
    );
    canvas.drawRRect(rect, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CashFlowPainter oldDelegate) {
    if (oldDelegate.maximum != maximum ||
        oldDelegate.points.length != points.length) {
      return true;
    }
    for (var index = 0; index < points.length; index++) {
      final current = points[index];
      final previous = oldDelegate.points[index];
      if (current.label != previous.label ||
          current.income != previous.income ||
          current.expense != previous.expense) {
        return true;
      }
    }
    return false;
  }
}

List<_CashFlowPoint> _cashFlowPoints(List<Transacao> transactions) {
  const monthLabels = [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];
  final now = DateTime.now();
  final points = <_CashFlowPoint>[];
  for (var offset = 5; offset >= 0; offset--) {
    final month = DateTime(now.year, now.month - offset);
    var income = 0.0;
    var expense = 0.0;
    for (final transaction in transactions) {
      final date = transaction.dataTransacao;
      if (date.year != month.year || date.month != month.month) continue;
      if (transaction.tipo == 'receita') {
        income += transaction.valor;
      } else {
        expense += transaction.valor;
      }
    }
    points.add(
      _CashFlowPoint(
        label: monthLabels[month.month - 1],
        income: income,
        expense: expense,
      ),
    );
  }
  return points;
}

String _assetLabel(String type) => switch (type) {
  'imovel' => 'Imóveis',
  'veiculo' => 'Veículos',
  'conta_bancaria' => 'Contas bancárias',
  'investimento' => 'Investimentos',
  'empresa' => 'Empresas',
  'joia_arte' => 'Joias e arte',
  'divida_financiamento' => 'Dívidas',
  _ => 'Outros',
};
