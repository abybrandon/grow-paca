import 'dart:io';
import 'package:flutter/material.dart';
import 'package:growpaca/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:growpaca/db/db_helper.dart'; 
import 'package:growpaca/home/alpaca_detail.dart';
import 'add_alpaca_screen.dart'; 

class HerdListScreen extends StatefulWidget {
  const HerdListScreen({super.key});

  @override
  State<HerdListScreen> createState() => _HerdListScreenState();
}

class _HerdListScreenState extends State<HerdListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  String _selectedFilter = 'Semua';
  final List<String> _filters = [
    'Semua',
    'Jantan',
    'Betina',
    'Butuh Cukur',
    'Hamil',
  ];

  List<Map<String, dynamic>> _allAlpacas = [];

  @override
  void initState() {
    super.initState();
    _fetchAlpacas();
  }

  // --- LOGIKA BACA DATABASE ---
  Future<void> _fetchAlpacas() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) return;

    final dbRows = await DatabaseHelper.instance.getAlpacasByUser(userId);

    final List<Map<String, dynamic>> loadedData = dbRows.map((row) {
      String? rawImagePath = row['image_path'] as String?;
      File? parsedImageFile;

      if (rawImagePath != null && rawImagePath.isNotEmpty) {
        if (rawImagePath.contains('assets/')) {
          parsedImageFile = null;
        } else {
          parsedImageFile = File(rawImagePath);
        }
      }

      return {
        'db_id': row['id'], 
        'name': row['name'],
        'id': row['microchip_id'], 
        'gender': row['gender'],
        'breed': row['breed'],
        'color': row['color'],
        'sire_id': row['sire_id'],
        'dam_id': row['dam_id'],
        'generation': row['generation'],
        'age': row['age'],
        'weight': row['weight'],
        'height': row['height'],
        'status': row['status'],
        'tag': row['status'] == 'Hamil' ? 'Hamil' : (row['status'] == 'Butuh Cukur' ? 'Butuh Cukur' : row['gender']),
        'statusColor': Color(row['status_color'] as int),
        'textColor': Color(row['text_color'] as int),
        'imageFile': parsedImageFile,
        'image_path': rawImagePath,
      };
    }).toList();

    setState(() {
      _allAlpacas = loadedData;
    });
  }

  List<Map<String, dynamic>> get _filteredAlpacas {
    return _allAlpacas.where((alpaca) {
      final matchesSearch =
          alpaca['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          alpaca['id'].toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesFilter =
          _selectedFilter == 'Semua' ||
          alpaca['gender'] == _selectedFilter ||
          alpaca['tag'] == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedAlpacas = _filteredAlpacas;

    return Scaffold(
      backgroundColor: AppColors.bgOffWhite,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        backgroundColor: AppColors.bgOffWhite,
        elevation: 0,
        title: const Text(
          'Daftar Alpaca',
          style: TextStyle(color: Color(0xFF2A3B32), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. SEARCH BAR
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5)),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau Microchip...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primarySage),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),

          // 2. FILTER CHIPS
          SizedBox(
            height: 55,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;

                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primarySage : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: isSelected ? AppColors.primarySage : Colors.grey.shade300, width: 1.5),
                      boxShadow: isSelected ? [BoxShadow(color: AppColors.primarySage.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))] : [],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade700,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // 3. ALPACA LIST VIEW
          Expanded(
            child: displayedAlpacas.isEmpty
                ? _buildEmptyState() 
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: displayedAlpacas.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AlpacaDetailScreen(alpacaData: displayedAlpacas[index]),
                            ),
                          );
                          _fetchAlpacas();
                        },
                        child: _buildPremiumAlpacaCard(displayedAlpacas[index]),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final resultName = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddAlpacaScreen()),
          );

          if (resultName != null && resultName is String) {
            _fetchAlpacas();
          }
        },
        backgroundColor: AppColors.primarySage,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(color: AppColors.primarySage.withOpacity(0.05), shape: BoxShape.circle),
            child: Icon(Icons.pets_outlined, size: 80, color: AppColors.primarySage.withOpacity(0.5)),
          ),
          const SizedBox(height: 25),
          const Text(
            'Belum Ada Alpaca',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2A3B32)),
          ),
        ],
      ),
    );
  }

  // --- BAGIAN CARD PREMIUM DENGAN LOGO KAKI ---
  Widget _buildPremiumAlpacaCard(Map<String, dynamic> alpaca) {
    String? path = alpaca['image_path'];
    
    Widget imageWidget;
    if (path != null && path.contains('assets/')) {
      imageWidget = Image.asset(path, width: 85, height: 100, fit: BoxFit.cover);
    } else if (alpaca['imageFile'] != null) {
      imageWidget = Image.file(alpaca['imageFile'], width: 85, height: 100, fit: BoxFit.cover);
    } else {
      imageWidget = Image.asset('assets/alpaca.jpg', width: 85, height: 100, fit: BoxFit.cover);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      // Kita pakai ClipRRect agar hiasan logo kaki nggak keluar dari batas lengkungan card
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // 1. KOTAK UTAMA
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primarySage.withOpacity(0.05), 
                    blurRadius: 20, 
                    offset: const Offset(0, 10)
                  ),
                ],
              ),
              child: Row(
                children: [
                  // GAMBAR
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))
                      ]
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: imageWidget,
                    ),
                  ),
                  const SizedBox(width: 18),
                  
                  // INFO
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alpaca['name'],
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2A3B32)),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.tag, size: 14, color: Colors.grey.shade400),
                            const SizedBox(width: 4),
                            Text(alpaca['id'], style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // ROW METRIK (Gender & Umur)
                        Row(
                          children: [
                            _buildMiniMetric(Icons.pets, alpaca['gender']),
                            const SizedBox(width: 8),
                            _buildMiniMetric(Icons.cake_outlined, alpaca['age']),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. HIASAN LOGO KAKI (Paw Print) - Transparan di pojok kanan bawah
            Positioned(
              bottom: -15,
              right: -10,
              child: Icon(
                Icons.pets_rounded,
                size: 90,
                color: AppColors.primarySage.withOpacity(0.04), // Sangat tipis
              ),
            ),

            // 3. BADGE STATUS (Melayang di pojok kanan atas)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: alpaca['statusColor'],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      alpaca['status'] == 'Sehat' ? Icons.check_circle : Icons.error_outline,
                      size: 10,
                      color: alpaca['textColor'],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      alpaca['status'].toUpperCase(),
                      style: TextStyle(color: alpaca['textColor'], fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniMetric(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySage.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primarySage),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primarySage),
          ),
        ],
      ),
    );
  }
}