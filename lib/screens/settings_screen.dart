import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../widgets/animated_background.dart';
import '../providers/settings_provider.dart';
import '../config/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _playerNameController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = Provider.of<SettingsProvider>(context, listen: false);
      _playerNameController.text = settings.playerName;
    });
  }
  
  @override
  void dispose() {
    _playerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, child) {
        return PopScope(
          canPop: true,
          child: Scaffold(
          body: Stack(
            children: [
              const AnimatedBackground(),
              SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            _buildPlayerSection(settings),
                            const SizedBox(height: 16),
                            _buildGameSection(settings),
                            const SizedBox(height: 16),
                            _buildAudioSection(settings),
                            const SizedBox(height: 16),
                            _buildInterfaceSection(settings),
                            const SizedBox(height: 16),
                            _buildDataSection(settings),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        );
      },
    );
  }
  
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              padding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              '⚙️ Settings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'v1.0.0',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPlayerSection(SettingsProvider settings) {
    return _buildSettingsCard(
      title: '👤 Player Profile',
      children: [
        _buildTextFieldSetting(
          'Player Name',
          _playerNameController,
          onChanged: (value) => settings.setPlayerName(value),
          hint: 'Enter your name',
        ),
      ],
    );
  }
  
  Widget _buildGameSection(SettingsProvider settings) {
    return _buildSettingsCard(
      title: '🎮 Game Settings',
      children: [
        _buildDropdownSetting<DifficultyLevel>(
          'Default Difficulty',
          settings.defaultDifficulty,
          DifficultyLevel.values,
          (value) => settings.setDefaultDifficulty(value),
          itemBuilder: (level) => _capitalizeFirst(level.name),
        ),
        _buildDropdownSetting<GameSpeed>(
          'Game Speed',
          settings.gameSpeed,
          GameSpeed.values,
          (value) => settings.setGameSpeed(value),
          itemBuilder: (speed) => _capitalizeFirst(speed.name),
        ),
        _buildSwitchSetting(
          'Auto-Save Progress',
          settings.autoSaveEnabled,
          (value) => settings.setAutoSaveEnabled(value),
          subtitle: 'Automatically save your game progress',
        ),
      ],
    );
  }
  
  Widget _buildAudioSection(SettingsProvider settings) {
    return _buildSettingsCard(
      title: '🔊 Audio & Feedback',
      children: [
        _buildSwitchSetting(
          'Sound Effects',
          settings.soundEnabled,
          (value) => settings.setSoundEnabled(value),
          subtitle: 'Play sound effects during gameplay',
        ),
        if (settings.soundEnabled)
          _buildSliderSetting(
            'Sound Volume',
            settings.soundVolume,
            (value) => settings.setSoundVolume(value),
            min: 0.0,
            max: 1.0,
          ),
        _buildSwitchSetting(
          'Haptic Feedback',
          settings.hapticsEnabled,
          (value) => settings.setHapticsEnabled(value),
          subtitle: 'Vibration feedback for interactions',
        ),
        _buildSwitchSetting(
          'Notifications',
          settings.notificationsEnabled,
          (value) => settings.setNotificationsEnabled(value),
          subtitle: 'Receive game notifications',
        ),
      ],
    );
  }
  
  Widget _buildInterfaceSection(SettingsProvider settings) {
    return _buildSettingsCard(
      title: '🎨 Interface',
      children: [
        _buildSwitchSetting(
          'Animations',
          settings.animationsEnabled,
          (value) => settings.setAnimationsEnabled(value),
          subtitle: 'Enable smooth animations and transitions',
        ),
        _buildSwitchSetting(
          'Show Tooltips',
          settings.showTooltips,
          (value) => settings.setShowTooltips(value),
          subtitle: 'Display helpful tips and hints',
        ),
      ],
    );
  }
  
  Widget _buildDataSection(SettingsProvider settings) {
    return _buildSettingsCard(
      title: '📊 Data Management',
      children: [
        _buildActionSetting(
          'Reset All Settings',
          'Restore default settings',
          Icons.refresh,
          () => _showResetConfirmation(settings),
          isDestructive: true,
        ),
        _buildActionSetting(
          'Export Settings',
          'Save your settings to file',
          Icons.upload_file,
          () => _exportSettings(settings),
        ),
        _buildActionSetting(
          'Import Settings',
          'Load settings from file',
          Icons.download_outlined,
          () => _importSettings(settings),
        ),
      ],
    );
  }
  
  Widget _buildSettingsCard({required String title, required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
  
  Widget _buildSwitchSetting(
    String title,
    bool value,
    Function(bool) onChanged, {
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...
                [
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (newValue) {
              if (Provider.of<SettingsProvider>(context, listen: false).hapticsEnabled) {
                HapticFeedback.lightImpact();
              }
              onChanged(newValue);
            },
            activeColor: AppTheme.primaryBlue,
          ),
        ],
      ),
    );
  }
  
  Widget _buildSliderSetting(
    String title,
    double value,
    Function(double) onChanged, {
    double min = 0.0,
    double max = 1.0,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(value * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            activeColor: AppTheme.primaryBlue,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
  
  Widget _buildDropdownSetting<T>(
    String title,
    T value,
    List<T> options,
    Function(T) onChanged, {
    required String Function(T) itemBuilder,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          DropdownButton<T>(
            value: value,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
            underline: Container(
              height: 1,
              color: AppTheme.primaryBlue,
            ),
            items: options.map((T option) {
              return DropdownMenuItem<T>(
                value: option,
                child: Text(itemBuilder(option)),
              );
            }).toList(),
            onChanged: (T? newValue) {
              if (newValue != null) {
                if (Provider.of<SettingsProvider>(context, listen: false).hapticsEnabled) {
                  HapticFeedback.selectionClick();
                }
                onChanged(newValue);
              }
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildTextFieldSetting(
    String title,
    TextEditingController controller, {
    required Function(String) onChanged,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            onChanged: onChanged,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppTheme.primaryBlue,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionSetting(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: (isDestructive ? Colors.red : AppTheme.primaryBlue).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red : AppTheme.primaryBlue,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDestructive ? Colors.red : null,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey[600],
        ),
        onTap: () {
          if (Provider.of<SettingsProvider>(context, listen: false).hapticsEnabled) {
            HapticFeedback.lightImpact();
          }
          onTap();
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
  
  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
  
  void _showResetConfirmation(SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          '🔄 Reset Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              settings.resetAllSettings();
              Navigator.pop(context);
              _showSuccessMessage('Settings reset to default values');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
  
  void _exportSettings(SettingsProvider settings) async {
    await settings.exportSettings();
    _showSuccessMessage('Settings exported successfully');
  }
  
  void _importSettings(SettingsProvider settings) async {
    await settings.importSettings();
    _showSuccessMessage('Settings imported successfully');
  }
  
  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
