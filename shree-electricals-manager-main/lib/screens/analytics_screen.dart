import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:estimation/models/project_model.dart';
import 'package:estimation/utils/color_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late final Box<Project> _projectsBox;

  @override
  void initState() {
    super.initState();
    _projectsBox = Hive.box<Project>('projects');
  }

  _AnalyticsSummary _computeSummary(Box<Project> box) {
    double totalBilled = 0;
    double totalReceived = 0;
    final monthly = <int, double>{for (var i = 1; i <= 12; i++) i: 0.0};
    final materials = <String, double>{};

    for (final project in box.values) {
      totalReceived += project.advanceAmount;

      double projectTotal = 0;
      final workAreas = project.workAreas;
      if (workAreas != null) {
        for (final area in workAreas) {
          final works = area.works;
          if (works != null) {
            for (final work in works) {
              projectTotal += work.total;
            }
          }
        }
      }
      totalBilled += projectTotal;

      final month = project.createdAt.month;
      monthly[month] = (monthly[month] ?? 0) + projectTotal;

      final matAreas = project.materialAreas;
      if (matAreas != null) {
        for (final area in matAreas) {
          final mats = area.materials;
          if (mats != null) {
            for (final mat in mats) {
              materials[mat.name] = (materials[mat.name] ?? 0) + mat.quantity;
            }
          }
        }
      }
    }

    final topMaterials = materials.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _AnalyticsSummary(
      totalBilled: totalBilled,
      totalReceived: totalReceived,
      monthlyRevenue: monthly,
      topMaterials: topMaterials.take(5).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text("Financial Analytics"),
      ),
      body: ValueListenableBuilder(
        valueListenable: _projectsBox.listenable(),
        builder: (context, Box<Project> box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bar_chart_rounded, size: 48, color: appTextSecondary),
                  SizedBox(height: 12),
                  Text(
                    "No analytics data yet",
                    style: TextStyle(
                      color: appTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Create a customer project to see revenue and material stats.",
                    style: TextStyle(color: appTextSecondary, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          final summary = _computeSummary(box);
          final balance = (summary.totalBilled - summary.totalReceived).clamp(0.0, double.infinity);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryCards(summary.totalBilled, summary.totalReceived, balance),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: "Received vs Pending",
                  child: _buildPieChart(summary.totalBilled, balance, summary.totalReceived),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  title: "Monthly Revenue (Billed)",
                  child: _buildBarChart(summary.monthlyRevenue),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  title: "Top 5 Used Materials",
                  child: _buildTopMaterialsList(summary.topMaterials),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: appTextPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(double billed, double received, double balance) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _metricTile("Total Billed", "₹${billed.toStringAsFixed(0)}", appPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricTile("Received", "₹${received.toStringAsFixed(0)}", appGreen),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: _metricTile("Balance Due", "₹${balance.toStringAsFixed(0)}", appRed),
        ),
      ],
    );
  }

  Widget _metricTile(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: appTextPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart(double totalBilled, double balance, double received) {
    if (totalBilled == 0) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text("No billing data yet.", style: TextStyle(color: appTextSecondary)),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PieChart(
            duration: const Duration(milliseconds: 180),
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 42,
              sections: [
                PieChartSectionData(
                  color: appGreen,
                  value: received,
                  title: '',
                  radius: 52,
                ),
                PieChartSectionData(
                  color: appRed,
                  value: balance,
                  title: '',
                  radius: 48,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legendDot("Received", appGreen),
            const SizedBox(width: 24),
            _legendDot("Pending", appRed),
          ],
        ),
      ],
    );
  }

  Widget _legendDot(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: appTextSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart(Map<int, double> monthlyData) {
    double maxVal = monthlyData.values.isEmpty
        ? 0
        : monthlyData.values.reduce((a, b) => a > b ? a : b);
    if (maxVal == 0) maxVal = 1000;

    return SizedBox(
      height: 220,
      child: BarChart(
        duration: const Duration(milliseconds: 180),
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal * 1.2,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
                  final idx = value.toInt() - 1;
                  if (idx < 0 || idx >= months.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      months[idx],
                      style: const TextStyle(
                        color: appTextSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: monthlyData.entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value,
                  color: appPrimary,
                  width: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTopMaterialsList(List<MapEntry<String, double>> topMats) {
    if (topMats.isEmpty) {
      return const Text(
        "No materials used yet.",
        style: TextStyle(color: appTextSecondary),
      );
    }

    return Column(
      children: topMats.map((e) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: appTeal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.hardware_outlined, color: appTeal, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  e.key,
                  style: const TextStyle(
                    color: appTextPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                "Qty: ${e.value.toStringAsFixed(0)}",
                style: const TextStyle(
                  color: appTeal,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _AnalyticsSummary {
  final double totalBilled;
  final double totalReceived;
  final Map<int, double> monthlyRevenue;
  final List<MapEntry<String, double>> topMaterials;

  const _AnalyticsSummary({
    required this.totalBilled,
    required this.totalReceived,
    required this.monthlyRevenue,
    required this.topMaterials,
  });
}
