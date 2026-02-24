import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../config/theme.dart';
import '../../../core/providers/providers.dart';
import '../../../core/models/health_metric_model.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(healthMetricsProvider.notifier).loadMetrics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final metrics = ref.watch(healthMetricsProvider);
    final messageCount = ref.watch(messageCountProvider);
    final adherence = ref.watch(medicationAdherenceProvider);

    final bmiMetrics = metrics.where((m) => m.type == 'bmi').toList();

    return Scaffold(
      backgroundColor: HealixTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: HealixTheme.surfaceDark,
        title: Text('📊 Analytics',
            style: GoogleFonts.poppins(
                fontSize: 20, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Messages',
                    value: messageCount.when(
                      data: (d) => d.toString(),
                      loading: () => '...',
                      error: (_, __) => '0',
                    ),
                    icon: Icons.chat_rounded,
                    color: HealixTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Adherence',
                    value: adherence.when(
                      data: (d) => '${d.toStringAsFixed(0)}%',
                      loading: () => '...',
                      error: (_, __) => '0%',
                    ),
                    icon: Icons.medication_rounded,
                    color: HealixTheme.success,
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'BMI Records',
                    value: bmiMetrics.length.toString(),
                    icon: Icons.monitor_weight_rounded,
                    color: HealixTheme.info,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Latest BMI',
                    value: bmiMetrics.isNotEmpty
                        ? bmiMetrics.first.value.toStringAsFixed(1)
                        : 'N/A',
                    icon: Icons.speed_rounded,
                    color: HealixTheme.warning,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 28),

            // BMI History Chart
            Text('BMI History',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
            const SizedBox(height: 16),

            Container(
              height: 250,
              padding: const EdgeInsets.all(16),
              decoration: HealixTheme.glassDecoration,
              child: bmiMetrics.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bar_chart_rounded,
                              size: 40, color: HealixTheme.textMuted),
                          const SizedBox(height: 8),
                          Text('No BMI data yet',
                              style: GoogleFonts.poppins(
                                  color: HealixTheme.textMuted, fontSize: 14)),
                          Text('Calculate your BMI in Health Tools',
                              style: GoogleFonts.poppins(
                                  color: HealixTheme.textMuted, fontSize: 12)),
                        ],
                      ),
                    )
                  : _buildBMIChart(bmiMetrics),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 28),

            // Medication Adherence Chart
            Text('Medication Adherence',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w600, color: HealixTheme.textPrimary)),
            const SizedBox(height: 16),

            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: HealixTheme.glassDecoration,
              child: adherence.when(
                data: (rate) => rate > 0
                    ? _buildAdherenceChart(rate)
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.pie_chart_rounded,
                                size: 40, color: HealixTheme.textMuted),
                            const SizedBox(height: 8),
                            Text('No medication data yet',
                                style: GoogleFonts.poppins(
                                    color: HealixTheme.textMuted, fontSize: 14)),
                          ],
                        ),
                      ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: HealixTheme.primaryColor),
                ),
                error: (_, __) => Center(
                  child: Text('Unable to load data',
                      style: GoogleFonts.poppins(color: HealixTheme.textMuted)),
                ),
              ),
            ).animate().fadeIn(delay: 600.ms),

            const SizedBox(height: 28),

            // Health Score
            _buildHealthScore(bmiMetrics).animate().fadeIn(delay: 800.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: HealixTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBMIChart(List<HealthMetricModel> bmiData) {
    final spots = bmiData
        .reversed
        .toList()
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.value))
        .toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: HealixTheme.cardDarkAlt,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(0),
                style: GoogleFonts.poppins(
                    fontSize: 10, color: HealixTheme.textMuted),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: HealixTheme.primaryColor,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 4,
                color: HealixTheme.primaryColor,
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: HealixTheme.primaryColor.withValues(alpha: 0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            tooltipRoundedRadius: 8,
            getTooltipItems: (spots) =>
                spots
                    .map((s) => LineTooltipItem(
                          'BMI: ${s.y.toStringAsFixed(1)}',
                          GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ))
                    .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildAdherenceChart(double rate) {
    return Row(
      children: [
        SizedBox(
          width: 150,
          height: 150,
          child: PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  value: rate,
                  color: HealixTheme.success,
                  title: '${rate.toStringAsFixed(0)}%',
                  titleStyle: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  radius: 60,
                ),
                PieChartSectionData(
                  value: 100 - rate,
                  color: HealixTheme.error.withValues(alpha: 0.3),
                  title: '',
                  radius: 50,
                ),
              ],
              sectionsSpace: 2,
              centerSpaceRadius: 0,
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _legendItem('Taken', HealixTheme.success),
              const SizedBox(height: 8),
              _legendItem('Missed/Skipped', HealixTheme.error.withValues(alpha: 0.3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 8),
        Text(label,
            style: GoogleFonts.poppins(fontSize: 13, color: HealixTheme.textSecondary)),
      ],
    );
  }

  Widget _buildHealthScore(List<HealthMetricModel> bmiData) {
    int score = 50; // Base score
    if (bmiData.isNotEmpty) {
      final latestBmi = bmiData.first.value;
      if (latestBmi >= 18.5 && latestBmi < 25) score += 30;
      else if (latestBmi >= 25 && latestBmi < 30) score += 15;
      else score += 5;
    }
    if (bmiData.length > 1) score += 10;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: HealixTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: HealixTheme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text('Health Score',
              style: GoogleFonts.poppins(
                  fontSize: 16, color: Colors.white.withValues(alpha: 0.8))),
          const SizedBox(height: 8),
          Text('$score / 100',
              style: GoogleFonts.poppins(
                  fontSize: 40, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 8),
          Text(
            score >= 80
                ? 'Excellent! Keep it up! 🌟'
                : score >= 60
                    ? 'Good progress! 💪'
                    : 'Start tracking to improve! 📈',
            style: GoogleFonts.poppins(
                fontSize: 14, color: Colors.white.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }
}
