import 'package:flutter/material.dart';
import '../shared/theme.dart';

class ControlCard extends StatelessWidget {
  final bool isOn;
  final int brightness;
  final ValueChanged<bool> onToggle;

  const ControlCard({
    super.key,
    required this.isOn,
    required this.brightness,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final Color accentColor = isOn ? AppColors.warning : Colors.grey;
    final Color bgColor = isOn ? const Color(0xFFFFFBEB) : Colors.white;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: accentColor, width: 8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isOn
                  ? AppColors.warning.withValues(alpha: 0.15)
                  : Colors.grey.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isOn ? Icons.lightbulb : Icons.lightbulb_outline,
              size: 32,
              color: isOn ? AppColors.warning : Colors.grey,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KENDALI LAMPU',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOn ? 'Lampu Menyala (ON)' : 'Lampu Mati (OFF)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Intensitas: $brightness%',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isOn,
            activeThumbColor: AppColors.warning,
            onChanged: onToggle,
          ),
        ],
      ),
    );
  }
}
