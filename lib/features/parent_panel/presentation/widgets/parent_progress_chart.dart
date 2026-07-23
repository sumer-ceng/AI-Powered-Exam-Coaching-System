import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// TYT ve AYT için ayrı ayrı grafik + analiz kartı
class ParentProgressChart extends StatelessWidget {
  final List<double> tytPoints;
  final List<double> aytPoints;

  const ParentProgressChart({
    super.key,
    required this.tytPoints,
    required this.aytPoints,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasTYT = tytPoints.isNotEmpty;
    final bool hasAYT = aytPoints.isNotEmpty;

    if (!hasTYT && !hasAYT) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.bar_chart_rounded, color: Color(0xFFCBD5E1), size: 40),
              SizedBox(height: 8),
              Text('Henüz deneme verisi yok', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TYT Grafiği
        if (hasTYT) ...[
          _ExamChartCard(
            examType: 'TYT',
            points: tytPoints,
            color: const Color(0xFF3B82F6),
            bgColor: const Color(0xFFEFF6FF),
            labelColor: const Color(0xFF1D4ED8),
            maxY: 120.0,
            unit: 'net',
          ),
          const SizedBox(height: 16),
          _ExamAnalysisCard(
            examType: 'TYT',
            points: tytPoints,
            color: const Color(0xFF3B82F6),
            bgColor: const Color(0xFFEFF6FF),
          ),
        ],

        if (hasTYT && hasAYT) const SizedBox(height: 20),

        // AYT Grafiği
        if (hasAYT) ...[
          _ExamChartCard(
            examType: 'AYT',
            points: aytPoints,
            color: const Color(0xFF10B981),
            bgColor: const Color(0xFFECFDF5),
            labelColor: const Color(0xFF059669),
            maxY: 160.0,
            unit: 'net',
          ),
          const SizedBox(height: 16),
          _ExamAnalysisCard(
            examType: 'AYT',
            points: aytPoints,
            color: const Color(0xFF10B981),
            bgColor: const Color(0xFFECFDF5),
          ),
        ],
      ],
    );
  }
}

// ─── Grafik Kartı ──────────────────────────────────────────────────────────────

class _ExamChartCard extends StatelessWidget {
  final String examType;
  final List<double> points;
  final Color color;
  final Color bgColor;
  final Color labelColor;
  final double maxY;
  final String unit;

  const _ExamChartCard({
    required this.examType,
    required this.points,
    required this.color,
    required this.bgColor,
    required this.labelColor,
    required this.maxY,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final double computedMax = points.isEmpty
        ? maxY
        : (points.reduce((a, b) => a > b ? a : b) + 15.0).clamp(0.0, maxY);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık satırı
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  examType,
                  style: TextStyle(
                    color: labelColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Deneme Netleri Grafiği',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Grafik
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: const Color(0xFF94A3B8).withOpacity(0.12),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < points.length) {
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(
                              'D${idx + 1}',
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 20,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (points.length - 1).toDouble().clamp(1, double.infinity),
                minY: 0,
                maxY: computedMax,
                lineBarsData: [
                  LineChartBarData(
                    spots: points.length == 1
                        ? [FlSpot(0.0, points[0]), FlSpot(1.0, points[0])]
                        : points.asMap().entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value))
                            .toList(),
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                        radius: 4,
                        color: color,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withOpacity(0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Analiz Kartı ──────────────────────────────────────────────────────────────

class _ExamAnalysisCard extends StatelessWidget {
  final String examType;
  final List<double> points;
  final Color color;
  final Color bgColor;

  const _ExamAnalysisCard({
    required this.examType,
    required this.points,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();

    final double avg = points.reduce((a, b) => a + b) / points.length;
    final double best = points.reduce((a, b) => a > b ? a : b);
    final double worst = points.reduce((a, b) => a < b ? a : b);
    final double last = points.last;
    final double trend = points.length > 1 ? last - points[points.length - 2] : 0;
    final bool isUp = trend >= 0;

    // Trend yüzdesi
    final double trendPct = points.length > 1 && points[points.length - 2] != 0
        ? (trend / points[points.length - 2]) * 100
        : 0;

    // Genel değerlendirme mesajı
    final String comment = _buildComment(avg, trend, points.length);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_outlined, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                '$examType Analiz',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // İstatistik satırı
          Row(
            children: [
              _StatBox(label: 'Ortalama', value: avg.toStringAsFixed(1), color: color),
              const SizedBox(width: 8),
              _StatBox(label: 'En Yüksek', value: best.toStringAsFixed(0), color: const Color(0xFF10B981)),
              const SizedBox(width: 8),
              _StatBox(label: 'En Düşük', value: worst.toStringAsFixed(0), color: const Color(0xFFEF4444)),
              const SizedBox(width: 8),
              // Trend kutusu
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  decoration: BoxDecoration(
                    color: isUp ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                            size: 14,
                            color: isUp ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${isUp ? '+' : ''}${trend.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isUp ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Değişim',
                        style: TextStyle(
                          fontSize: 10,
                          color: isUp ? const Color(0xFF059669) : const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Yorum satırı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.15)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: color, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    comment,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF334155),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // İlerleme çubuğu (yüzde gösterge)
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Son deneme: ${last.toStringAsFixed(0)} net',
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              if (points.length > 1) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isUp ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${isUp ? '+' : ''}${trendPct.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isUp ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _buildComment(double avg, double trend, int count) {
    if (count < 2) {
      return 'Henüz yeterli veri yok. Daha fazla deneme sonucu eklendikçe trend analizi yapılacak.';
    }
    if (trend > 5) {
      return '$examType netlerinde güçlü bir yükseliş var! Bu ivmeyi korumak için düzenli tekrar şart.';
    } else if (trend > 0) {
      return '$examType netleri artıyor. Düzenli çalışma meyvesini veriyor, devam!';
    } else if (trend == 0) {
      return '$examType netleri sabit seyrediyor. Yeni konulara odaklanarak artış sağlanabilir.';
    } else if (trend > -5) {
      return '$examType netlerinde küçük bir düşüş var. Zayıf konuları gözden geçirmek faydalı olabilir.';
    } else {
      return '$examType netlerinde belirgin düşüş gözlemlendi. Öğretmen ile görüşülmesi önerilir.';
    }
  }
}

// ─── İstatistik Kutusu ─────────────────────────────────────────────────────────

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
