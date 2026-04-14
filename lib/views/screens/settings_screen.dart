import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SettingsController>();
    final settings = controller.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cấu hình game'),
      ),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Cấu hình game rắn săn mồi',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              _SettingTile(
                                icon: Icons.volume_up_rounded,
                                title: 'Âm thanh',
                                subtitle: settings.soundEnabled ? 'Đang bật' : 'Đang tắt',
                                trailing: Switch.adaptive(
                                  value: settings.soundEnabled,
                                  onChanged: controller.setSoundEnabled,
                                ),
                              ),
                              const Divider(height: 18),
                              _SettingTile(
                                icon: Icons.save_rounded,
                                title: 'Tự động lưu game',
                                subtitle: settings.autoSaveEnabled ? 'Đang bật' : 'Đang tắt',
                                trailing: Switch.adaptive(
                                  value: settings.autoSaveEnabled,
                                  onChanged: controller.setAutoSaveEnabled,
                                ),
                              ),
                              const Divider(height: 18),
                              _SettingTile(
                                icon: Icons.emoji_events_rounded,
                                title: 'Điểm cao nhất',
                                subtitle: 'Kỷ lục của bạn',
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F766E).withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${settings.highScore}',
                                    style: const TextStyle(
                                      color: Color(0xFF0F766E),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(Icons.tune_rounded, size: 20, color: Color(0xFF0F766E)),
                                  SizedBox(width: 8),
                                  Text(
                                    'Volume',
                                    style: TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Slider(
                                      value: settings.volume,
                                      onChanged: controller.setVolume,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0B1220).withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${(settings.volume * 100).round()}%',
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Gợi ý: Volume càng cao thì game chạy càng nhanh.',
                                style: TextStyle(color: Color(0xFF52607A), fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Lưu & quay lại'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFF0F766E).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF0F766E)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF52607A), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}

