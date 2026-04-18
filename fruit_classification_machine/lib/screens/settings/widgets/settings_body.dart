import 'package:flutter/material.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';
import 'package:fruit_classification_machine/widgets/input_widgets.dart';

class SettingsBody extends StatelessWidget {
  const SettingsBody({
    super.key,
    required this.baseUrlController,
    required this.serialPortController,
    required this.selectedRefreshInterval,
    required this.selectedThemeMode,
    required this.isTestingConnection,
    required this.isSavingSerialPort,
    required this.onBaseUrlChanged,
    required this.onTestConnection,
    required this.onSaveBaseUrl,
    required this.onRefreshIntervalChanged,
    required this.onThemeModeChanged,
    required this.onClearData,
    required this.onSaveSerialPort,
  });

  final TextEditingController baseUrlController;
  final TextEditingController serialPortController;
  final int selectedRefreshInterval;
  final ThemeMode selectedThemeMode;
  final bool isTestingConnection;
  final bool isSavingSerialPort;
  final VoidCallback onBaseUrlChanged;
  final VoidCallback onTestConnection;
  final VoidCallback onSaveBaseUrl;
  final ValueChanged<int> onRefreshIntervalChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onClearData;
  final VoidCallback onSaveSerialPort;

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
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                SectionCard(
                                  title: 'API Configuration',
                                  child: Column(
                                    children: [
                                      CustomTextField(
                                        label: 'Machine IP Address / Base URL',
                                        hint:
                                            'e.g., 192.168.1.6 or http://192.168.1.6:5000',
                                        controller: baseUrlController,
                                        keyboardType: TextInputType.url,
                                        onChanged: (_) => onBaseUrlChanged(),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: onTestConnection,
                                              icon: isTestingConnection
                                                  ? const SizedBox(
                                                      width: 16,
                                                      height: 16,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                              Color
                                                            >(Colors.white),
                                                      ),
                                                    )
                                                  : const Icon(Icons.cloud_queue),
                                              label: Text(
                                                isTestingConnection
                                                    ? 'Testing...'
                                                    : 'Test Connection',
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: onSaveBaseUrl,
                                              icon: const Icon(Icons.save),
                                              label: const Text('Save'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.green,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.blue.withValues(
                                              alpha: 0.3,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.info,
                                              color: Colors.blue,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Make sure the IP address matches your machine\'s network address',
                                                style: TextStyle(
                                                  color: Colors.blue[300],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SectionCard(
                                  title: 'Serial Port Configuration',
                                  child: Column(
                                    children: [
                                      CustomTextField(
                                        label: 'Arduino Serial Port',
                                        hint: 'e.g., /dev/ttyACM0 or COM3',
                                        controller: serialPortController,
                                        keyboardType: TextInputType.text,
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: isSavingSerialPort
                                            ? null
                                            : onSaveSerialPort,
                                        icon: isSavingSerialPort
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<Color>(
                                                        Colors.white,
                                                      ),
                                                ),
                                              )
                                            : const Icon(Icons.save),
                                        label: Text(
                                          isSavingSerialPort
                                              ? 'Updating...'
                                              : 'Update Serial Port',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.purple,
                                          minimumSize: const Size(
                                            double.infinity,
                                            48,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.purple.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.purple.withValues(
                                              alpha: 0.3,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.info,
                                              color: Colors.purple,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Default: /dev/ttyACM0 on Linux, COM3 on Windows',
                                                style: TextStyle(
                                                  color: Colors.purple[300],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SectionCard(
                                  title: 'Refresh Settings',
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Auto Refresh Interval',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2A2A2A),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.grey[700] ?? Colors.grey,
                                          ),
                                        ),
                                        child: DropdownButton<int>(
                                          value: selectedRefreshInterval,
                                          isExpanded: true,
                                          underline: const SizedBox.shrink(),
                                          dropdownColor: const Color(0xFF1F1F1F),
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                          items: [1, 2, 5, 10]
                                              .map(
                                                (value) => DropdownMenuItem(
                                                  value: value,
                                                  child: Text(
                                                    '$value second${value > 1 ? 's' : ''}',
                                                    style: TextStyle(
                                                      color: Colors.grey[300],
                                                    ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (value) {
                                            if (value != null) {
                                              onRefreshIntervalChanged(value);
                                            }
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'How often the app refreshes data from the machine',
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SectionCard(
                                  title: 'Appearance',
                                  child: _buildThemeModeSelector(context),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              children: [
                                SectionCard(
                                  title: 'Data Management',
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.orange.withValues(
                                              alpha: 0.3,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.warning,
                                              color: Colors.orange,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Data Logs',
                                                    style: TextStyle(
                                                      color: Colors.orange,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Logs are currently kept in memory for this session',
                                                    style: TextStyle(
                                                      color: Colors.orange[300],
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: onClearData,
                                        icon: const Icon(Icons.delete),
                                        label: const Text('Clear All Data'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red[700],
                                          minimumSize: const Size(
                                            double.infinity,
                                            48,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SectionCard(
                                  title: 'App Information',
                                  child: Column(
                                    children: [
                                      _buildInfoRow(
                                        'App Name',
                                        'Fruit Classification Machine',
                                      ),
                                      const SizedBox(height: 12),
                                      _buildInfoRow('Version', '1.0.0'),
                                      const SizedBox(height: 12),
                                      _buildInfoRow('Build', '1'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          SectionCard(
                            title: 'API Configuration',
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: 'Machine IP Address / Base URL',
                                  hint:
                                      'e.g., 192.168.1.6 or http://192.168.1.6:5000',
                                  controller: baseUrlController,
                                  keyboardType: TextInputType.url,
                                  onChanged: (_) => onBaseUrlChanged(),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: onTestConnection,
                                        icon: isTestingConnection
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<Color>(
                                                        Colors.white,
                                                      ),
                                                ),
                                              )
                                            : const Icon(Icons.cloud_queue),
                                        label: Text(
                                          isTestingConnection
                                              ? 'Testing...'
                                              : 'Test Connection',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: onSaveBaseUrl,
                                        icon: const Icon(Icons.save),
                                        label: const Text('Save'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.blue.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.info,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Make sure the IP address matches your machine\'s network address',
                                          style: TextStyle(
                                            color: Colors.blue[300],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SectionCard(
                            title: 'Serial Port Configuration',
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: 'Arduino Serial Port',
                                  hint: 'e.g., /dev/ttyACM0 or COM3',
                                  controller: serialPortController,
                                  keyboardType: TextInputType.text,
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: isSavingSerialPort
                                      ? null
                                      : onSaveSerialPort,
                                  icon: isSavingSerialPort
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : const Icon(Icons.save),
                                  label: Text(
                                    isSavingSerialPort
                                        ? 'Updating...'
                                        : 'Update Serial Port',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple,
                                    minimumSize: const Size(double.infinity, 48),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.purple.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.purple.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.info,
                                        color: Colors.purple,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Default: /dev/ttyACM0 on Linux, COM3 on Windows',
                                          style: TextStyle(
                                            color: Colors.purple[300],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SectionCard(
                            title: 'Refresh Settings',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Auto Refresh Interval',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey[700] ?? Colors.grey,
                                    ),
                                  ),
                                  child: DropdownButton<int>(
                                    value: selectedRefreshInterval,
                                    isExpanded: true,
                                    underline: const SizedBox.shrink(),
                                    dropdownColor: const Color(0xFF1F1F1F),
                                    style: const TextStyle(color: Colors.white),
                                    items: [1, 2, 5, 10]
                                        .map(
                                          (value) => DropdownMenuItem(
                                            value: value,
                                            child: Text(
                                              '$value second${value > 1 ? 's' : ''}',
                                              style: TextStyle(
                                                color: Colors.grey[300],
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        onRefreshIntervalChanged(value);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'How often the app refreshes data from the machine',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SectionCard(
                            title: 'Appearance',
                            child: _buildThemeModeSelector(context),
                          ),
                          const SizedBox(height: 24),
                          SectionCard(
                            title: 'Data Management',
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.orange.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.warning,
                                        color: Colors.orange,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Data Logs',
                                              style: TextStyle(
                                                color: Colors.orange,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Logs are currently kept in memory for this session',
                                              style: TextStyle(
                                                color: Colors.orange[300],
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: onClearData,
                                  icon: const Icon(Icons.delete),
                                  label: const Text('Clear All Data'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red[700],
                                    minimumSize: const Size(double.infinity, 48),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SectionCard(
                            title: 'App Information',
                            child: Column(
                              children: [
                                _buildInfoRow(
                                  'App Name',
                                  'Fruit Classification Machine',
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow('Version', '1.0.0'),
                                const SizedBox(height: 12),
                                _buildInfoRow('Build', '1'),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeModeSelector(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _themeChip(label: 'System', mode: ThemeMode.system),
        _themeChip(label: 'Light', mode: ThemeMode.light),
        _themeChip(label: 'Dark', mode: ThemeMode.dark),
      ],
    );
  }

  Widget _themeChip({required String label, required ThemeMode mode}) {
    final selected = selectedThemeMode == mode;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onThemeModeChanged(mode),
      selectedColor: const Color(0x330EA5A4),
      side: BorderSide(
        color: selected ? const Color(0xFF0EA5A4) : const Color(0xFF94A3B8),
      ),
      labelStyle: TextStyle(
        color: selected ? const Color(0xFF0EA5A4) : const Color(0xFF64748B),
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: Colors.transparent,
    );
  }
}
