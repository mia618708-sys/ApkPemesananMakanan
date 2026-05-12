import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LayoutToggle extends StatelessWidget {
  final bool isGridLayout;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  const LayoutToggle({
    super.key,
    required this.isGridLayout,
    required this.onChanged,
    this.activeColor = AppColors.accentSoftPink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentSoftPink.withOpacity(0.55)),
      ),
      child: ToggleButtons(
        isSelected: [!isGridLayout, isGridLayout],
        onPressed: (index) => onChanged(index == 1),
        borderRadius: BorderRadius.circular(10),
        selectedColor: Colors.white,
        fillColor: activeColor,
        color: AppColors.textSecondary,
        constraints: const BoxConstraints(minHeight: 40, minWidth: 86),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.view_list_rounded, size: 18),
                SizedBox(width: 6),
                Text('List'),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.grid_view_rounded, size: 18),
                SizedBox(width: 6),
                Text('Grid'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
