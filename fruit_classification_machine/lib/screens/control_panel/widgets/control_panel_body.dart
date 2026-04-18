import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';
import 'package:fruit_classification_machine/widgets/labeled_slider.dart';
import 'package:fruit_classification_machine/widgets/button_widgets.dart';

class ControlPanelBody extends StatelessWidget {
  const ControlPanelBody({
    super.key,
    required this.speed,
    required this.threshold,
    required this.onSpeedChanged,
    required this.onThresholdChanged,
    required this.onStart,
    required this.onUpdate,
    required this.onStop,
  });

  final double speed;
  final double threshold;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<double> onThresholdChanged;
  final VoidCallback onStart;
  final VoidCallback onUpdate;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 980;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Consumer<ControlPanelController>(
                              builder: (context, machineProvider, _) {
                                final machine = machineProvider.machineState;

                                if (machine == null) {
                                  return ErrorMessage(
                                    message:
                                        machineProvider.errorMessage.isEmpty
                                        ? 'Unable to load machine state'
                                        : machineProvider.errorMessage,
                                    onRetry: () {
                                      context
                                          .read<ControlPanelController>()
                                          .fetchMachineState();
                                    },
                                  );
                                }

                                return SectionCard(
                                  title: 'Machine Status',
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Power Status:',
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 14,
                                            ),
                                          ),
                                          StatusIndicator(
                                            label: machine.isRunning
                                                ? 'Running'
                                                : 'Stopped',
                                            isActive: machine.isRunning,
                                            activeColor: Colors.green,
                                            inactiveColor: Colors.red,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Current Speed:',
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            '${machine.currentSpeed.toStringAsFixed(1)} cm/s',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Current Score:',
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            machine.currentScore
                                                .toStringAsFixed(4),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SectionCard(
                              title: 'Control Parameters',
                              child: Column(
                                children: [
                                  LabeledSlider(
                                    label: 'Machine Speed',
                                    value: speed,
                                    min: 1.0,
                                    max: 20.0,
                                    onChanged: onSpeedChanged,
                                    formatter: (value) =>
                                        '${value.toStringAsFixed(1)} cm/s',
                                  ),
                                  const SizedBox(height: 24),
                                  LabeledSlider(
                                    label: 'Score Threshold',
                                    value: threshold,
                                    min: 0.0,
                                    max: 1.0,
                                    onChanged: onThresholdChanged,
                                    formatter: (value) =>
                                        value.toStringAsFixed(2),
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    'Threshold determines the confidence level required for a fruit to be classified as "good"',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      Consumer<ControlPanelController>(
                        builder: (context, machineProvider, _) {
                          final machine = machineProvider.machineState;

                          if (machine == null) {
                            return ErrorMessage(
                              message: machineProvider.errorMessage.isEmpty
                                  ? 'Unable to load machine state'
                                  : machineProvider.errorMessage,
                              onRetry: () {
                                context
                                    .read<ControlPanelController>()
                                    .fetchMachineState();
                              },
                            );
                          }

                          return SectionCard(
                            title: 'Machine Status',
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Power Status:',
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                    StatusIndicator(
                                      label: machine.isRunning
                                          ? 'Running'
                                          : 'Stopped',
                                      isActive: machine.isRunning,
                                      activeColor: Colors.green,
                                      inactiveColor: Colors.red,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Current Speed:',
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${machine.currentSpeed.toStringAsFixed(1)} cm/s',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Current Score:',
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      machine.currentScore.toStringAsFixed(4),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      SectionCard(
                        title: 'Control Parameters',
                        child: Column(
                          children: [
                            LabeledSlider(
                              label: 'Machine Speed',
                              value: speed,
                              min: 1.0,
                              max: 20.0,
                              onChanged: onSpeedChanged,
                              formatter: (value) =>
                                  '${value.toStringAsFixed(1)} cm/s',
                            ),
                            const SizedBox(height: 24),
                            LabeledSlider(
                              label: 'Score Threshold',
                              value: threshold,
                              min: 0.0,
                              max: 1.0,
                              onChanged: onThresholdChanged,
                              formatter: (value) => value.toStringAsFixed(2),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Threshold determines the confidence level required for a fruit to be classified as "good"',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Consumer<ControlPanelController>(
                      builder: (context, machineProvider, _) {
                        if (isWide) {
                          return Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  label: 'Start Machine',
                                  onPressed: onStart,
                                  isLoading: machineProvider.isLoading,
                                  backgroundColor: Colors.green,
                                  icon: Icons.play_arrow,
                                  width: double.infinity,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomButton(
                                  label: 'Update Parameters',
                                  onPressed: onUpdate,
                                  isLoading: machineProvider.isLoading,
                                  backgroundColor: Colors.blue,
                                  icon: Icons.settings,
                                  width: double.infinity,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomButton(
                                  label: 'Stop Machine',
                                  onPressed: onStop,
                                  isLoading: machineProvider.isLoading,
                                  backgroundColor: Colors.red,
                                  icon: Icons.stop,
                                  width: double.infinity,
                                ),
                              ),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            CustomButton(
                              label: 'Start Machine',
                              onPressed: onStart,
                              isLoading: machineProvider.isLoading,
                              backgroundColor: Colors.green,
                              icon: Icons.play_arrow,
                              width: double.infinity,
                            ),
                            const SizedBox(height: 12),
                            CustomButton(
                              label: 'Update Parameters',
                              onPressed: onUpdate,
                              isLoading: machineProvider.isLoading,
                              backgroundColor: Colors.blue,
                              icon: Icons.settings,
                              width: double.infinity,
                            ),
                            const SizedBox(height: 12),
                            CustomButton(
                              label: 'Stop Machine',
                              onPressed: onStop,
                              isLoading: machineProvider.isLoading,
                              backgroundColor: Colors.red,
                              icon: Icons.stop,
                              width: double.infinity,
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    SectionCard(
                      title: 'Advanced Settings',
                      child: Column(
                        children: [
                          Text(
                            'Speed Range: 1.0 - 20.0 cm/s',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Threshold Range: 0.0 - 1.0',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Current Speed: ${speed.toStringAsFixed(1)} cm/s',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Current Threshold: ${threshold.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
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
}
