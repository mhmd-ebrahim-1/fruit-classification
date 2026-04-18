import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/screens/statistics/controller/statistics_controller.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';

class DashboardBody extends StatelessWidget {
  const DashboardBody({super.key, required this.statusColorResolver});

  final Color Function(String status) statusColorResolver;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 980;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Consumer<ControlPanelController>(
                      builder: (context, machineController, _) {
                        final machine = machineController.machineState;

                        if (machine == null) {
                          return ErrorMessage(
                            message: machineController.errorMessage.isEmpty
                                ? 'Unable to load machine state'
                                : machineController.errorMessage,
                            onRetry: () {
                              context
                                  .read<ControlPanelController>()
                                  .fetchMachineState();
                            },
                          );
                        }

                        return Column(
                          children: [
                            GridView.count(
                              crossAxisCount: isWide ? 4 : 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: isWide ? 1.45 : 1.12,
                              children: [
                                StatisticCard(
                                  label: 'Total Processed',
                                  value: '${machine.totalFruitsProcessed}',
                                  icon: Icons.inventory_2,
                                  iconColor: Colors.blue[300],
                                ),
                                StatisticCard(
                                  label: 'Healthy Fruits',
                                  value: '${machine.healthyFruits}',
                                  icon: Icons.favorite,
                                  iconColor: Colors.green[300],
                                ),
                                StatisticCard(
                                  label: 'Rotten Fruits',
                                  value: '${machine.rottenFruits}',
                                  icon: Icons.warning,
                                  iconColor: Colors.red[300],
                                ),
                                StatisticCard(
                                  label: 'Machine Speed',
                                  value: machine.currentSpeed.toStringAsFixed(
                                    1,
                                  ),
                                  icon: Icons.speed,
                                  iconColor: Colors.orange[300],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SectionCard(
                              title: 'Machine Status',
                              child: Column(
                                children: [
                                  StatusIndicator(
                                    label: machine.isRunning
                                        ? 'Running'
                                        : 'Stopped',
                                    isActive: machine.isRunning,
                                    activeColor: Colors.green,
                                    inactiveColor: Colors.red,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Current Score',
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            machine.currentScore
                                                .toStringAsFixed(3),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Last Classification',
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusColorResolver(
                                                machine.lastClassification,
                                              ).withValues(alpha: 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              machine.lastClassification
                                                  .toUpperCase(),
                                              style: TextStyle(
                                                color: statusColorResolver(
                                                  machine.lastClassification,
                                                ),
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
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
                                                            0xFF22C55E,
                                                          ),
                                                          value: stats
                                                              .goodPercentage,
                                                          title:
                                                              '${stats.healthyPercentage.toStringAsFixed(1)}%',
                                                          radius: 56,
                                                          titleStyle:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize: 12,
                                                              ),
                                                        ),
                                                        PieChartSectionData(
                                                          color: const Color(
                                                            0xFFF97316,
                                                          ),
                                                          value: stats
                                                              .badPercentage,
                                                          title:
                                                              '${stats.rottenPercentage.toStringAsFixed(1)}%',
                                                          radius: 56,
                                                          titleStyle:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize: 12,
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
                                        : SectionCard(
                                            title: 'Fruit Distribution',
                                            child: Center(
                                              child: Text(
                                                'No data available',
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
                                      title: 'Summary',
                                      child: Column(
                                        children: [
                                          _summaryRow(
                                            'Total Fruits:',
                                            '${stats.totalFruits}',
                                            Colors.white,
                                          ),
                                          const SizedBox(height: 8),
                                          _summaryRow(
                                            'Good Fruits:',
                                            '${stats.healthyFruits}',
                                            Colors.green,
                                          ),
                                          const SizedBox(height: 8),
                                          _summaryRow(
                                            'Bad Fruits:',
                                            '${stats.rottenFruits}',
                                            Colors.red,
                                          ),
                                          const SizedBox(height: 8),
                                          _summaryRow(
                                            'Average Score:',
                                            stats.averageScore.toStringAsFixed(
                                              3,
                                            ),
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
                                                color: const Color(0xFF22C55E),
                                                value: stats.healthyPercentage,
                                                title:
                                                    '${stats.healthyPercentage.toStringAsFixed(1)}%',
                                                radius: 56,
                                                titleStyle: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              PieChartSectionData(
                                                color: const Color(0xFFF97316),
                                                value: stats.rottenPercentage,
                                                title:
                                                    '${stats.rottenPercentage.toStringAsFixed(1)}%',
                                                radius: 56,
                                                titleStyle: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12,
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
                                      'No data available',
                                      style: TextStyle(color: Colors.grey[400]),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              SectionCard(
                                title: 'Summary',
                                child: Column(
                                  children: [
                                    _summaryRow(
                                      'Total Fruits:',
                                      '${stats.totalFruits}',
                                      Colors.white,
                                    ),
                                    const SizedBox(height: 8),
                                    _summaryRow(
                                      'Good Fruits:',
                                      '${stats.healthyFruits}',
                                      Colors.green,
                                    ),
                                    const SizedBox(height: 8),
                                    _summaryRow(
                                      'Bad Fruits:',
                                      '${stats.rottenFruits}',
                                      Colors.red,
                                    ),
                                    const SizedBox(height: 8),
                                    _summaryRow(
                                      'Average Score:',
                                      stats.averageScore.toStringAsFixed(3),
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
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400])),
        Text(
          value,
          style: TextStyle(color: valueColor, fontWeight: FontWeight.bold),
        ),
      ],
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
