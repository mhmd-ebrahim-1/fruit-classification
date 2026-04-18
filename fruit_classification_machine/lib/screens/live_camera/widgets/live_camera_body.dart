import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/live_camera/controller/live_camera_controller.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/screens/live_camera/widgets/mjpeg_stream_viewer.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';

class LiveCameraBody extends StatelessWidget {
  const LiveCameraBody({
    super.key,
    required this.onRefresh,
    required this.statusColorResolver,
  });

  final Future<void> Function() onRefresh;
  final Color Function(String status) statusColorResolver;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isTablet = width >= 820;
    final horizontalPadding = isTablet ? 20.0 : 10.0;
    final cardRadius = isTablet ? 18.0 : 14.0;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Consumer2<LiveCameraController, ControlPanelController>(
                builder: (context, cameraController, machineController, _) {
                  final hasStream = cameraController.cameraStreamUrl != null;
                  final machine = machineController.machineState;

                  final videoCard = Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1E3A5F), Color(0xFF0F1F3C)],
                      ),
                      borderRadius: BorderRadius.circular(cardRadius),
                      border: Border.all(color: const Color(0xFF3B82F6)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x3B000000),
                          blurRadius: 16,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.videocam_rounded,
                                color: Color(0xFF60A5FA),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Live Camera Feed',
                                style: TextStyle(
                                  color: Color(0xFFE0E7FF),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: hasStream
                                      ? const Color(0x2222C55E)
                                      : const Color(0x22EF4444),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: hasStream
                                        ? const Color(0x8822C55E)
                                        : const Color(0x88EF4444),
                                  ),
                                ),
                                child: Text(
                                  hasStream ? 'LIVE' : 'OFFLINE',
                                  style: TextStyle(
                                    color: hasStream
                                        ? const Color(0xFF4ADE80)
                                        : const Color(0xFFFCA5A5),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(cardRadius - 4),
                          child: Align(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: isTablet ? 920 : 560,
                              ),
                              child: AspectRatio(
                                aspectRatio: isTablet ? 16 / 6.6 : 16 / 7.2,
                                child: Container(
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFF1A2844),
                                        Color(0xFF0D1628),
                                      ],
                                    ),
                                  ),
                                  child: hasStream
                                      ? MJPEGStreamViewer(
                                          streamUrl:
                                              cameraController.cameraStreamUrl!,
                                          refreshInterval: const Duration(
                                            milliseconds: 200,
                                          ),
                                        )
                                      : const Center(
                                          child: Text(
                                            'Camera stream not available',
                                            style: TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: onRefresh,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh Feed'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0EA5A4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );

                  final detailsPanel = machine == null
                      ? ErrorMessage(
                          message: 'Unable to load classification data',
                          onRetry: () {
                            context
                                .read<ControlPanelController>()
                                .fetchMachineState();
                          },
                        )
                      : Column(
                          children: [
                            FruitStatusWidget(
                              status: machine.lastClassification,
                              score: machine.currentScore,
                              fruitLabel: machine.lastLabel,
                            ),
                            const SizedBox(height: 16),
                            SectionCard(
                              title: 'Classification Details',
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Status:',
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 14,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColorResolver(
                                            machine.lastClassification,
                                          ).withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          machine.lastClassification
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: statusColorResolver(
                                              machine.lastClassification,
                                            ),
                                            fontWeight: FontWeight.bold,
                                          ),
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
                                        'Confidence Score:',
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
                                        'Machine Status:',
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
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );

                  if (isTablet) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: videoCard),
                        const SizedBox(width: 12),
                        Expanded(flex: 5, child: detailsPanel),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      videoCard,
                      const SizedBox(height: 10),
                      detailsPanel,
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}
