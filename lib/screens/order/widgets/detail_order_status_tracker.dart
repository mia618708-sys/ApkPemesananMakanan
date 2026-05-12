import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class DetailOrderStatusTracker extends StatelessWidget {
  final String currentStatus;

  const DetailOrderStatusTracker({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    var statusLevel = 0;
    if (currentStatus.toLowerCase() == 'diproses') statusLevel = 1;
    if (currentStatus.toLowerCase() == 'diantar') statusLevel = 2;
    if (currentStatus.toLowerCase() == 'selesai') statusLevel = 3;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFFFF0F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentSoftPink.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentSoftPink.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Pesanan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatusStep(
                icon: Icons.inventory_2_outlined,
                label: 'Diproses',
                isActive: statusLevel >= 1,
              ),
              _StatusLine(isActive: statusLevel >= 2),
              _StatusStep(
                icon: Icons.motorcycle_outlined,
                label: 'Diantar',
                isActive: statusLevel >= 2,
              ),
              _StatusLine(isActive: statusLevel >= 3),
              _StatusStep(
                icon: Icons.check_circle_outline,
                label: 'Selesai',
                isActive: statusLevel >= 3,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;

  const _StatusStep({
    required this.icon,
    required this.label,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.accentSoftPink : Colors.white,
            border: Border.all(
              color: isActive ? AppColors.accentSoftPink : Colors.grey.shade300,
            ),
          ),
          child: Icon(
            icon,
            color: isActive ? Colors.white : Colors.grey,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? AppColors.accentSoftPink : Colors.grey,
          ),
        ),
      ],
    );
  }
}

class _StatusLine extends StatelessWidget {
  final bool isActive;

  const _StatusLine({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.accentSoftPink : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}
