import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/soft_states.dart';
import '../../core/widgets/layout_toggle.dart';
import '../cart/keranjang_screen.dart';
import '../menu/detail_makanan_screen.dart';
import 'widgets/menu_grid_card.dart';
import 'widgets/menu_list_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;
  List<dynamic> _menuList = [];
  bool _isLoading = true;
  bool _isGridLayout = true;

  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  final List<String> _kategoriList = [
    'Semua',
    'Makanan Utama',
    'Snack',
    'Minuman',
  ];

  @override
  void initState() {
    super.initState();
    _fetchMenu();
  }

  Future<void> _fetchMenu() async {
    try {
      final data = await _supabase.from('menu_makanan').select();
      if (mounted) {
        setState(() {
          _menuList = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat data: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedCategory = 'Semua';
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredMenu = _menuList.where((menu) {
      final matchCategory =
          _selectedCategory == 'Semua' || menu['kategori'] == _selectedCategory;
      final matchSearch = menu['nama_makanan']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
      return matchCategory && matchSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        title: const Text(
          'Menu Makanan',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.accentSoftPink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.35),
              borderRadius: BorderRadius.circular(14),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.textPrimary,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const KeranjangScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const SoftLoadingState(
              title: 'Menyiapkan menu...',
              message: 'Sedang mengambil data makanan terbaik untuk kamu.',
            )
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.accentSoftPink, Color(0xFFFFEEF4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari makanan atau minuman...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                          color: AppColors.accentSoftPink.withOpacity(0.35),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(
                          color: AppColors.accentSoftPink,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tampilan Menu',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      LayoutToggle(
                        isGridLayout: _isGridLayout,
                        onChanged: (value) {
                          setState(() {
                            _isGridLayout = value;
                          });
                        },
                        activeColor: AppColors.accentSoftPink,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _kategoriList.length,
                    itemBuilder: (context, index) {
                      final kategori = _kategoriList[index];
                      final isSelected = kategori == _selectedCategory;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            kategori,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.accentSoftPink,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.accentSoftPink
                                  : Colors.grey.shade300,
                            ),
                          ),
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = kategori;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: filteredMenu.isEmpty
                      ? SoftEmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'Menu tidak ditemukan',
                          message:
                              'Coba ubah kata kunci pencarian atau reset filter kategori.',
                          actionLabel: 'Reset Filter',
                          onAction: _clearFilters,
                        )
                      : AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            final fade = CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOut,
                            );
                            final offsetTween = Tween<Offset>(
                              begin: const Offset(0.04, 0.02),
                              end: Offset.zero,
                            );

                            return FadeTransition(
                              opacity: fade,
                              child: SlideTransition(
                                position: offsetTween.animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: _isGridLayout
                              ? GridView.builder(
                                  key: const ValueKey('grid-layout'),
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                        childAspectRatio: 0.75,
                                      ),
                                  itemCount: filteredMenu.length,
                                  itemBuilder: (context, index) {
                                    final menu = filteredMenu[index];
                                    return MenuGridCard(
                                      menu: menu,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DetailMakananScreen(menu: menu),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                )
                              : ListView.builder(
                                  key: const ValueKey('list-layout'),
                                  padding: const EdgeInsets.all(16),
                                  itemCount: filteredMenu.length,
                                  itemBuilder: (context, index) {
                                    final menu = filteredMenu[index];
                                    return MenuListCard(
                                      menu: menu,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DetailMakananScreen(menu: menu),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            ),
    );
  }
}
