import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import 'widgets/detail_order_info_card.dart';
import 'widgets/detail_order_item_card.dart';
import 'widgets/detail_order_payment_summary_card.dart';
import 'widgets/detail_order_qr_card.dart';
import 'widgets/detail_order_status_tracker.dart';

class DetailOrderScreen extends StatefulWidget {
  final Map<String, dynamic> pesanan;

  const DetailOrderScreen({super.key, required this.pesanan});

  @override
  State<DetailOrderScreen> createState() => _DetailOrderScreenState();
}

class _DetailOrderScreenState extends State<DetailOrderScreen> {
  final _supabase = Supabase.instance.client;
  List<dynamic> _detailItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetailPesanan();
  }

  Future<void> _fetchDetailPesanan() async {
    try {
      final data = await _supabase
          .from('detail_pesanan')
          .select('*, menu_makanan(*)')
          .eq('order_id', widget.pesanan['order_id']);

      if (mounted) {
        setState(() {
          _detailItems = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat detail pesanan: $e'),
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

  @override
  Widget build(BuildContext context) {
    final pesanan = widget.pesanan;
    final formattedDate = _formatDate(pesanan['tanggal']);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        title: Text('Order #${pesanan['order_id']}'),
        backgroundColor: AppColors.accentSoftPink,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentSoftPink),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DetailOrderStatusTracker(currentStatus: pesanan['status']),
                  const SizedBox(height: 24),
                  const Text(
                    'Informasi Pengiriman',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DetailOrderInfoCard(
                    address: pesanan['alamat'],
                    formattedDate: formattedDate,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Daftar Pesanan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _detailItems.isEmpty
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.accentSoftPink.withOpacity(0.25),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentSoftPink.withOpacity(
                                  0.08,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'Belum ada item pesanan.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _detailItems.length,
                          itemBuilder: (context, index) {
                            return DetailOrderItemCard(
                              detail: _detailItems[index],
                              isGrid: false,
                            );
                          },
                        ),
                  const SizedBox(height: 24),
                  DetailOrderPaymentSummaryCard(
                    paymentMethod: pesanan['metode_pembayaran'],
                    totalPrice: pesanan['total_harga'],
                  ),
                  const SizedBox(height: 24),
                  DetailOrderQrCard(
                    orderId: pesanan['order_id'],
                    totalPrice: pesanan['total_harga'],
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
    );
  }
}
