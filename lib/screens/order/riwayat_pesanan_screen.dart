import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/soft_states.dart';
import '../order/detail_order.dart';

class RiwayatPesananScreen extends StatefulWidget {
  const RiwayatPesananScreen({super.key});

  @override
  State<RiwayatPesananScreen> createState() => _RiwayatPesananScreenState();
}

class _RiwayatPesananScreenState extends State<RiwayatPesananScreen> {
  final _supabase = Supabase.instance.client;
  List<dynamic> _riwayatPesanan = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRiwayatPesanan();
  }

  Future<void> _fetchRiwayatPesanan() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Ambil data pesanan, urutkan dari yang terbaru (tanggal descending)
      final data = await _supabase
          .from('pesanan')
          .select()
          .eq('user_id', user.id)
          .order('tanggal', ascending: false);

      if (mounted) {
        setState(() {
          _riwayatPesanan = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat riwayat: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  // Fungsi untuk menentukan warna badge status
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'diproses':
        return Colors.orange;
      case 'diantar':
        return Colors.blue;
      case 'selesai':
        return Colors.green;
      default:
        return AppColors.primaryNavy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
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
              title: 'Menyiapkan riwayat pesanan...',
              message: 'Sedang memuat pesanan terakhir kamu.',
            )
          : _riwayatPesanan.isEmpty
          ? const SoftEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada riwayat pesanan',
              message:
                  'Setelah kamu checkout, daftar pesanan yang pernah dibuat akan muncul di sini.',
            )
          : RefreshIndicator(
              onRefresh: _fetchRiwayatPesanan,
              color: AppColors.primaryNavy,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _riwayatPesanan.length,
                itemBuilder: (context, index) {
                  final pesanan = _riwayatPesanan[index];
                  // Format tanggal sederhana
                  final tanggal = DateTime.parse(pesanan['tanggal']).toLocal();
                  final formattedDate =
                      "${tanggal.day}-${tanggal.month}-${tanggal.year} ${tanggal.hour}:${tanggal.minute.toString().padLeft(2, '0')}";

                  // BUNGKUS CARD DENGAN GESTURE DETECTOR DI SINI
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailOrderScreen(pesanan: pesanan),
                        ),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Order #${pesanan['order_id']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                                // Badge Status
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                      pesanan['status'],
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _getStatusColor(pesanan['status']),
                                    ),
                                  ),
                                  child: Text(
                                    pesanan['status'],
                                    style: TextStyle(
                                      color: _getStatusColor(pesanan['status']),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.payment_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  pesanan['metode_pembayaran'],
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Belanja:',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  'Rp ${pesanan['total_harga']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ); // Akhir dari GestureDetector
                },
              ),
            ),
    );
  }
}
