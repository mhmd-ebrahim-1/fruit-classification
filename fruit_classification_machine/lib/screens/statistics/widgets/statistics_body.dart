import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/models/fruit_log.dart';
import 'package:fruit_classification_machine/screens/statistics/controller/statistics_controller.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';

class StatisticsBody extends StatelessWidget {
  const StatisticsBody({
    super.key,
    required this.selectedHours,
    required this.onRefresh,
    required this.onChangeTimeRange,
    required this.onClearLogs,
  });

  final int selectedHours;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onChangeTimeRange;
  final VoidCallback onClearLogs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 980;

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1160),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Time Range',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _timeRangeButton('All Time', 0),
                                const SizedBox(width: 8),
                                _timeRangeButton('Last 24h', 24),
                                const SizedBox(width: 8),
                                _timeRangeButton('Last 7d', 168),
                                const SizedBox(width: 8),
                                _timeRangeButton('Last 30d', 720),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Consumer<StatisticsController>(
                        builder: (context, statsController, _) {
                          final stats = statsController.statistics;

                          return GridView.count(
                            crossAxisCount: isWide ? 4 : 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: isWide ? 1.45 : 1.12,
                            children: [
                              StatisticCard(
                                label: 'Total Fruits',
                                value: '${stats.totalFruits}',
                                icon: Icons.inventory_2,
                                iconColor: Colors.blue[300],
                              ),
                              StatisticCard(
                                label: 'Healthy Fruits',
                                value: '${stats.healthyFruits}',
                                icon: Icons.favorite,
                                iconColor: Colors.green[300],
                              ),
                              StatisticCard(
                                label: 'Rotten Fruits',
                                value: '${stats.rottenFruits}',
                                icon: Icons.warning,
                                iconColor: Colors.red[300],
                              ),
                              StatisticCard(
                                label: 'Avg Score',
                                value: stats.averageScore.toStringAsFixed(3),
                                icon: Icons.show_chart,
                                iconColor: Colors.purple[300],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Consumer<StatisticsController>(
                        builder: (context, statsController, _) {
                          final stats = statsController.statistics;
                          return Column(
                            children: [
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: stats.totalFruits > 0
                                          ? SectionCard(
                                              title: 'Fruit Distribution',
                                              child: Column(
                                                children: [
                                                  SizedBox(
                                                    height: 220,
                                                    child: PieChart(
                                                      PieChartData(
                                                        sectionsSpace: 2,
                                                        centerSpaceRadius: 44,
                                                        sections: [
                                                          PieChartSectionData(
                                                            color: const Color(
                                                              0xFF059669,
                                                            ),
                                                            value: stats
                                                                .goodPercentage,
                                                            title:
                                                                '${stats.healthyPercentage.toStringAsFixed(1)}%\n${stats.healthyFruits}',
                                                            radius: 56,
                                                            titleStyle:
                                                                const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                          ),
                                                          PieChartSectionData(
                                                            color: const Color(
                                                              0xFFDC2626,
                                                            ),
                                                            value: stats
                                                                .badPercentage,
                                                            title:
                                                                '${stats.rottenPercentage.toStringAsFixed(1)}%\n${stats.rottenFruits}',
                                                            radius: 56,
                                                            titleStyle:
                                                                const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: const [
                                                      _LegendDot(
                                                        color: Color(
                                                          0xFF059669,
                                                        ),
                                                        label: 'Good',
                                                      ),
                                                      SizedBox(width: 16),
                                                      _LegendDot(
                                                        color: Color(
                                                          0xFFDC2626,
                                                        ),
                                                        label: 'Bad',
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            )
                                          : SectionCard(
                                              title: 'Fruit Distribution',
                                              child: Center(
                                                child: Text(
                                                  'No data available for selected time range',
                                                  style: TextStyle(
                                                    color: Colors.grey[400],
                                                  ),
                                                ),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: SectionCard(
                                        title: 'Statistics Summary',
                                        child: Column(
                                          children: [
                                            _statRow(
                                              'Total Fruits Processed:',
                                              '${stats.totalFruits}',
                                              Colors.white,
                                            ),
                                            const SizedBox(height: 12),
                                            _statRow(
                                              'Good Fruits:',
                                              '${stats.healthyFruits} (${stats.healthyPercentage.toStringAsFixed(1)}%)',
                                              Colors.green,
                                            ),
                                            const SizedBox(height: 12),
                                            _statRow(
                                              'Bad Fruits:',
                                              '${stats.rottenFruits} (${stats.rottenPercentage.toStringAsFixed(1)}%)',
                                              Colors.red,
                                            ),
                                            const SizedBox(height: 12),
                                            _statRow(
                                              'Average Confidence Score:',
                                              stats.averageScore
                                                  .toStringAsFixed(4),
                                              Colors.blue,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                if (stats.totalFruits > 0)
                                  SectionCard(
                                    title: 'Fruit Distribution',
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: 220,
                                          child: PieChart(
                                            PieChartData(
                                              sectionsSpace: 2,
                                              centerSpaceRadius: 44,
                                              sections: [
                                                PieChartSectionData(
                                                  color: const Color(
                                                    0xFF059669,
                                                  ),
                                                  value: stats.healthyPercentage,
                                                  title:
                                                      '${stats.healthyPercentage.toStringAsFixed(1)}%\n${stats.healthyFruits}',
                                                  radius: 56,
                                                  titleStyle: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                PieChartSectionData(
                                                  color: const Color(
                                                    0xFFDC2626,
                                                  ),
                                                  value: stats.rottenPercentage,
                                                  title:
                                                      '${stats.rottenPercentage.toStringAsFixed(1)}%\n${stats.rottenFruits}',
                                                  radius: 56,
                                                  titleStyle: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: const [
                                            _LegendDot(
                                              color: Color(0xFF22C55E),
                                              label: 'Good',
                                            ),
                                            SizedBox(width: 16),
                                            _LegendDot(
                                              color: Color(0xFFF97316),
                                              label: 'Bad',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  SectionCard(
                                    title: 'Fruit Distribution',
                                    child: Center(
                                      child: Text(
                                        'No data available for selected time range',
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                        ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 24),
                                SectionCard(
                                  title: 'Statistics Summary',
                                  child: Column(
                                    children: [
                                      _statRow(
                                        'Total Fruits Processed:',
                                        '${stats.totalFruits}',
                                        Colors.white,
                                      ),
                                      const SizedBox(height: 12),
                                      _statRow(
                                        'Good Fruits:',
                                        '${stats.healthyFruits} (${stats.healthyPercentage.toStringAsFixed(1)}%)',
                                        Colors.green,
                                      ),
                                      const SizedBox(height: 12),
                                      _statRow(
                                        'Bad Fruits:',
                                        '${stats.rottenFruits} (${stats.rottenPercentage.toStringAsFixed(1)}%)',
                                        Colors.red,
                                      ),
                                      const SizedBox(height: 12),
                                      _statRow(
                                        'Average Confidence Score:',
                                        stats.averageScore.toStringAsFixed(4),
                                        Colors.blue,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Consumer<StatisticsController>(
                        builder: (context, statsController, _) {
                          final logs = statsController.fruitLogs;

                          if (logs.isEmpty) {
                            return SectionCard(
                              title: 'Recent Logs',
                              child: Center(
                                child: Text(
                                  'No logs available',
                                  style: TextStyle(color: Colors.grey[400]),
                                ),
                              ),
                            );
                          }

                          return SectionCard(
                            title: 'Recent Logs (Last ${logs.length})',
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: logs.length > 10 ? 10 : logs.length,
                              itemBuilder: (context, index) =>
                                  _logItem(logs[index]),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        onPressed: onClearLogs,
                        icon: const Icon(Icons.delete),
                        label: const Text('Clear All Logs'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[700],
                          minimumSize: const Size(double.infinity, 48),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _timeRangeButton(String label, int hours) {
    final isSelected = selectedHours == hours;

    return ElevatedButton(
      onPressed: () => onChangeTimeRange(hours),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue : const Color(0xFF1F1F1F),
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.grey[700] ?? Colors.grey,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(color: isSelected ? Colors.white : Colors.grey[400]),
      ),
    );
  }

  Widget _statRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _logItem(FruitLog log) {
    final color = log.status.toLowerCase() == 'good'
        ? Colors.green
        : Colors.red;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            log.status.toLowerCase() == 'good'
                ? Icons.check_circle
                : Icons.cancel,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.status.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Score: ${log.score.toStringAsFixed(4)} | Speed: ${log.machineSpeed.toStringAsFixed(1)} cm/s',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            DateFormat('HH:mm:ss').format(log.timestamp),
            style: TextStyle(color: Colors.grey[500], fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Color(0xFFE2E8F0))),
      ],
    );
  }
}
