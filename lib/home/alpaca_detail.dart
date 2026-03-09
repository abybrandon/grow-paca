import 'dart:io';
import 'package:flutter/material.dart';
import 'package:growpaca/app_colors.dart';
import 'package:growpaca/db/db_helper.dart'; 
import 'add_alpaca_screen.dart'; 

class AlpacaDetailScreen extends StatefulWidget {
  final Map<String, dynamic> alpacaData;

  const AlpacaDetailScreen({super.key, required this.alpacaData});

  @override
  State<AlpacaDetailScreen> createState() => _AlpacaDetailScreenState();
}

class _AlpacaDetailScreenState extends State<AlpacaDetailScreen> {
  bool _isLoading = false; 

  // --- FUNGSI HAPUS DENGAN DIALOG CUSTOM ---
  Future<void> _deleteAlpaca() async {
    bool? confirm = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
                child: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 40),
              ),
              const SizedBox(height: 20),
              const Text(
                'Hapus Alpaca?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2A3B32)),
              ),
              const SizedBox(height: 10),
              Text(
                'Apakah kamu yakin ingin menghapus data ${widget.alpacaData['name']}? Data yang dihapus tidak bisa dikembalikan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text('Batal', style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade400,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));
      await DatabaseHelper.instance.deleteAlpaca(widget.alpacaData['db_id']);
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pop(context, 'deleted'); 
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String age = widget.alpacaData['age'] ?? '-';
    final String color = (widget.alpacaData['color'] != null && widget.alpacaData['color'].toString().isNotEmpty) ? widget.alpacaData['color'] : 'Tidak didata';
    final String breed = widget.alpacaData['breed'] ?? '-';
    final String weight = widget.alpacaData['weight'] ?? '-';
    final String height = widget.alpacaData['height'] ?? '-';
    final String sireName = (widget.alpacaData['sire_id'] != null && widget.alpacaData['sire_id'].toString().isNotEmpty) ? widget.alpacaData['sire_id'] : 'Tidak Diketahui';
    final String damName = (widget.alpacaData['dam_id'] != null && widget.alpacaData['dam_id'].toString().isNotEmpty) ? widget.alpacaData['dam_id'] : 'Tidak Diketahui';
    final String generation = widget.alpacaData['generation'] ?? 'Keturunan';

    return Scaffold(
      backgroundColor: AppColors.bgOffWhite,
      body: Stack(
        children: [
          Positioned(top: 0, left: 0, right: 0, height: MediaQuery.of(context).size.height * 0.45, child: _buildHeaderImage()),

          // TOMBOL BACK & EDIT/DELETE
          Positioned(
            top: 50, left: 20, right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCircularButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
                Row(
                  children: [
                    _buildCircularButton(Icons.edit, () async {
                      final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddAlpacaScreen(alpacaToEdit: widget.alpacaData)));
                      if (result != null && mounted) Navigator.pop(context, 'edited');
                    }),
                    const SizedBox(width: 10),
                    _buildCircularButton(Icons.delete_outline, _deleteAlpaca, color: Colors.red.withOpacity(0.8)),
                  ],
                ),
              ],
            ),
          ),

          // KONTEN
          Positioned(
            top: MediaQuery.of(context).size.height * 0.40, 
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))]
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleSection(generation),
                    const SizedBox(height: 30),
                    const Text('Informasi Dasar & Metrik', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primarySage)),
                    const SizedBox(height: 15),
                    _buildMetricCard(age, weight, height, color),
                    const SizedBox(height: 30),
                    const Text('Silsilah Genetika', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primarySage)),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(child: _buildParentCard('Sire (Pejantan)', sireName, Icons.male, Colors.blueGrey)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildParentCard('Dam (Indukan)', damName, Icons.female, Colors.pink.shade200)),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          if (_isLoading) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildCircularButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return CircleAvatar(
      backgroundColor: color ?? Colors.black.withOpacity(0.3),
      child: IconButton(icon: Icon(icon, color: Colors.white, size: 20), onPressed: onTap),
    );
  }

  Widget _buildHeaderImage() {
    String? path = widget.alpacaData['image_path'];
    if (path != null && path.contains('assets/')) {
      return Image.asset(path, fit: BoxFit.cover);
    } else if (widget.alpacaData['imageFile'] != null) {
      return Image.file(widget.alpacaData['imageFile'], fit: BoxFit.cover);
    }
    return Image.asset('assets/alpaca.jpg', fit: BoxFit.cover);
  }

  Widget _buildTitleSection(String generation) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.alpacaData['name'], style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF2A3B32))),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.tag, size: 16, color: Colors.grey),
                Text(widget.alpacaData['id'], style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        _buildStatusBadge(),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(color: widget.alpacaData['statusColor'], borderRadius: BorderRadius.circular(12)),
      child: Text(widget.alpacaData['status'], style: TextStyle(color: widget.alpacaData['textColor'], fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMetricCard(String age, String weight, String height, String color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.bgOffWhite, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          _buildInfoRow('Jenis Kelamin', widget.alpacaData['gender'], Icons.pets),
          const Divider(height: 25),
          _buildInfoRow('Umur', age, Icons.cake_outlined),
          const Divider(height: 25),
          _buildInfoRow('Berat Badan', weight, Icons.scale_outlined, highlight: true),
          const Divider(height: 25),
          _buildInfoRow('Tinggi Bahu', height, Icons.height, highlight: true),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {bool highlight = false}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: highlight ? AppColors.primarySage : Colors.grey),
        const SizedBox(width: 15),
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
        const Spacer(),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: highlight ? AppColors.primarySage : Colors.black87)),
      ],
    );
  }

  Widget _buildParentCard(String title, String name, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, size: 14, color: color), const SizedBox(width: 5), Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey))]),
          const SizedBox(height: 5),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.white70,
      child: const Center(child: CircularProgressIndicator(color: Colors.red)),
    );
  }
}