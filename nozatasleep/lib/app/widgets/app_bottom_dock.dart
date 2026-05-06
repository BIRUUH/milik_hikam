import 'package:flutter/material.dart';

class AppBottomDock extends StatelessWidget {
  const AppBottomDock({
    super.key,
    required this.selectedIndex,
    required this.onDashboardTap,
    required this.onJournalTap,
    required this.onSleepTap,
    required this.onSettingsTap,
  });

  final int selectedIndex;
  final VoidCallback onDashboardTap;
  final VoidCallback onJournalTap;
  final VoidCallback onSleepTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final buttons = <_DockItem>[
      _DockItem(icon: Icons.dashboard_customize_rounded, onTap: onDashboardTap),
      _DockItem(icon: Icons.sticky_note_2_rounded, onTap: onJournalTap),
      _DockItem(icon: Icons.graphic_eq_rounded, onTap: onSleepTap),
      _DockItem(icon: Icons.settings_rounded, onTap: onSettingsTap),
    ];

    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF313131),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: List<Widget>.generate(buttons.length, (index) {
          final active = index == selectedIndex;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == buttons.length - 1 ? 0 : 10,
              ),
              child: Material(
                color: const Color(0xFFFD6827),
                borderRadius: BorderRadius.circular(30),
                child: InkWell(
                  onTap: buttons[index].onTap,
                  borderRadius: BorderRadius.circular(30),
                  child: SizedBox(
                    height: 65,
                    child: Icon(
                      buttons[index].icon,
                      color: active ? Colors.black : const Color(0xFF231A18),
                      size: 34,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DockItem {
  const _DockItem({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;
}
