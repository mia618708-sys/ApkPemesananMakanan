import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/soft_states.dart';

class StatusPesananScreen extends StatefulWidget {
  const StatusPesananScreen({super.key});

  @override
  State<StatusPesananScreen> createState() => _StatusPesananScreenState();
}

class _StatusPesananScreenState extends State<StatusPesananScreen> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _latestOrder;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLatestOrder();
  }

  Future<void> _fetchLatestOrder() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        if (mounted) {
          setState(() => _isLoading = false);
        }
        return;
      }

      final data = await _supabase
          .from('pesanan')
          .select()
          .eq('user_id', user.id)
          .order('tanggal', ascending: false)
          .limit(1)
          .maybeSingle();

      if (mounted) {
        setState(() {
          _latestOrder = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat status pesanan: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatDate(String value) {
    final tanggal = DateTime.parse(value).toLocal();
    return '${tanggal.day}-${tanggal.month}-${tanggal.year} ${tanggal.hour}:${tanggal.minute.toString().padLeft(2, '0')}';
  }

  int _statusLevel(String status) {
    switch (status.toLowerCase()) {
      case 'diproses':
        return 1;
      case 'diantar':
        return 2;
      case 'selesai':
        return 3;
      default:
        return 0;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'diproses':
        return Colors.orange;
      case 'diantar':
        return Colors.blue;
      case 'selesai':
        return Colors.green;
      default:
        return AppColors.accentSoftPink;
    }
  }

  Widget _buildStatusStep({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool isActive,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? AppColors.accentSoftPink.withOpacity(0.45)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? AppColors.accentSoftPink.withOpacity(0.10)
                : Colors.black.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.accentSoftPink
                  : AppColors.accentPinkSmooth.withOpacity(0.55),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.white : AppColors.primaryNavy,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isActive
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            const Icon(Icons.check_circle, color: AppColors.accentSoftPink)
          else
            Icon(Icons.radio_button_unchecked, color: Colors.grey.shade300),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latestOrder = _latestOrder;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        title: const Text('Status Pesanan'),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.accentSoftPink, Color(0xFFFFEEF4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const SoftLoadingState(
              title: 'Menyiapkan status pesanan...',
              message: 'Sedang mengecek pesanan terbaru kamu.',
            )
          : RefreshIndicator(
              onRefresh: _fetchLatestOrder,
              color: AppColors.accentSoftPink,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: latestOrder == null
                    ? const SoftEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'Belum ada pesanan terbaru',
                        message:
                            'Kalau kamu sudah checkout, status pesanan terakhir akan muncul di sini.',
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Colors.white, Color(0xFFFFF3F7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.accentSoftPink.withOpacity(
                                  0.25,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentSoftPink.withOpacity(
                                    0.10,
                                  ),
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
                                    const CircleAvatar(
                                      radius: 24,
                                      backgroundColor: AppColors.accentSoftPink,
                                      child: Icon(
                                        Icons.local_shipping_outlined,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Order #${latestOrder['order_id']}',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatDate(latestOrder['tanggal']),
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _statusColor(
                                          latestOrder['status'],
                                        ).withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color: _statusColor(
                                            latestOrder['status'],
                                          ).withOpacity(0.35),
                                        ),
                                      ),
                                      child: Text(
                                        latestOrder['status'],
                                        style: TextStyle(
                                          color: _statusColor(
                                            latestOrder['status'],
                                          ),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _InfoChip(
                                        icon: Icons.payment_outlined,
                                        label: 'Pembayaran',
                                        value: latestOrder['metode_pembayaran'],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _InfoChip(
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        label: 'Total',
                                        value:
                                            'Rp ${latestOrder['total_harga']}',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Alur Status',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildStatusStep(
                            icon: Icons.receipt_long_outlined,
                            label: 'Pesanan diterima',
                            subtitle: 'Pesanan kamu sudah masuk ke sistem.',
                            isActive: true,
                          ),
                          _buildStatusStep(
                            icon: Icons.inventory_2_outlined,
                            label: 'Sedang diproses',
                            subtitle: 'Tim dapur sedang menyiapkan pesanan.',
                            isActive: _statusLevel(latestOrder['status']) >= 1,
                          ),
                          _buildStatusStep(
                            icon: Icons.motorcycle_outlined,
                            label: 'Dalam pengantaran',
                            subtitle: 'Pesanan sedang diantar ke lokasi kamu.',
                            isActive: _statusLevel(latestOrder['status']) >= 2,
                          ),
                          _buildStatusStep(
                            icon: Icons.check_circle_outline,
                            label: 'Selesai',
                            subtitle: 'Pesanan selesai dan siap dinikmati.',
                            isActive: _statusLevel(latestOrder['status']) >= 3,
                          ),
                        ],
                      ),
              ),
            ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accentSoftPink.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentPinkSmooth.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryNavy),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
