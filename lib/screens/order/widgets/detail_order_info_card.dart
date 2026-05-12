import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class DetailOrderInfoCard extends StatelessWidget {
  final String address;
  final String formattedDate;

  const DetailOrderInfoCard({
    super.key,
    required this.address,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFFFF3F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentSoftPink.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentSoftPink.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.accentSoftPink,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(address, style: const TextStyle(height: 1.5)),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(
                Icons.access_time_outlined,
                color: AppColors.accentSoftPink,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(formattedDate),
            ],
          ),
        ],
      ),
    );
  }
}
