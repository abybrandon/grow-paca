import 'package:flutter/material.dart';
import 'package:growpaca/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:growpaca/db/db_helper.dart'; // Pastikan path ini sesuai

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  // --- STATE VARIABEL UNTUK DATABASE ---
  String _userName = 'Peternak';
  int _totalAlpaca = 0;
  int _totalJantan = 0;
  int _totalBetina = 0;
  int _totalHuacaya = 0;
  int _totalSuri = 0;
  
  List<Map<String, dynamic>> _alerts = [];
  List<Map<String, dynamic>> _chartData = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  // --- FUNGSI MENGAMBIL DATA DARI SQLITE ---
  Future<void> _loadDashboardData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) return;

    // Ambil data alpaca milik user ini
    final alpacas = await DatabaseHelper.instance.getAlpacasByUser(userId);

    int jantan = 0;
    int betina = 0;
    int huacaya = 0;
    int suri = 0;
    List<Map<String, dynamic>> activeAlerts = [];
    Map<int, List<double>> weightPerMonth = {}; // Untuk kalkulasi rata-rata grafik

    for (var a in alpacas) {
      // 1. Hitung Statistik
      if (a['gender'] == 'Jantan') jantan++;
      if (a['gender'] == 'Betina') betina++;
      if (a['breed'] == 'Huacaya') huacaya++;
      if (a['breed'] == 'Suri') suri++;

      // 2. Cek Alert / Perhatian Khusus
      if (a['status'] == 'Sakit' || a['status'] == 'Butuh Cukur' || a['status'] == 'Hamil') {
        activeAlerts.add(a);
      }

      // 3. Ambil Measurement untuk Grafik
      final measurements = await DatabaseHelper.instance.getMeasurementsByAlpaca(a['id']);
      for (var m in measurements) {
        int month = m['month'] as int;
        double weight = (m['weight'] as num).toDouble();
        
        if (!weightPerMonth.containsKey(month)) {
          weightPerMonth[month] = [];
        }
        weightPerMonth[month]!.add(weight);
      }
    }

    // Olah data grafik (Ambil 5 bulan terakhir)
    List<Map<String, dynamic>> newChartData = [];
    if (weightPerMonth.isNotEmpty) {
      var sortedMonths = weightPerMonth.keys.toList()..sort();
      var last5Months = sortedMonths.reversed.take(5).toList()..sort();
      
      for (var m in last5Months) {
        double avg = weightPerMonth[m]!.reduce((a, b) => a + b) / weightPerMonth[m]!.length;
        newChartData.add({'label': 'Bln $m', 'value': avg});
      }
    }

    // Perbarui Tampilan
    if (mounted) {
      setState(() {
        _totalAlpaca = alpacas.length;
        _totalJantan = jantan;
        _totalBetina = betina;
        _totalHuacaya = huacaya;
        _totalSuri = suri;
        _alerts = activeAlerts;
        _chartData = newChartData;
        // Boleh ditambah logika ambil nama dari DB nanti, smentara pakai default
        _userName = 'Bro'; 
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. HEADER HIJAU
            Container(
              height: 250, // Dipertinggi sedikit karena cards di bawahnya jadi 2 baris
              width: double.infinity,
              decoration: const BoxDecoration(
                color:  AppColors.primarySage,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              padding: const EdgeInsets.only(left: 25, right: 25, top: 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Dashboard',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      Stack(
                        children: [
                          const Icon(Icons.notifications_none, color: Colors.white, size: 28),
                          Positioned(
                            right: 3,
                            top: 3,
                            child: Container(
                              height: 10,
                              width: 10,
                              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Halo, $_userName!', 
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const CircleAvatar(
                        radius: 30,
                        backgroundImage: AssetImage('assets/alpaca.jpg'), 
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. STATISTIC CARDS (Transform agar melayang di atas hijau)
            Transform.translate(
              offset: const Offset(0, -60), // Geser ke atas agar overlap dengan header
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Baris 1: 3 Komponen (Total, Jantan, Betina)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatCard('Total', _totalAlpaca.toString(), const Color(0xFFF2F1EC), width: 100),
                        _buildStatCard('Jantan', _totalJantan.toString(), const Color(0xFFE8F0EC), width: 100),
                        _buildStatCard('Betina', _totalBetina.toString(), const Color(0xFFE5D5BC), width: 100),
                      ],
                    ),
                    const SizedBox(height: 15),
                    // Baris 2: 2 Komponen (Huacaya, Suri)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatCard('Huacaya', _totalHuacaya.toString(), Color.fromARGB(255, 229, 236, 244), width: 140),
                        _buildStatCard('Suri', _totalSuri.toString(), Color.fromARGB(255, 244, 231, 232), width: 140),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 3. CONTENT AREA
            Transform.translate(
              offset: const Offset(0, -30), // Merapatkan jarak yang kosong
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Bagian Agenda (Info/Pengingat Statis) ---
                    const Text(
                      'Pengingat Perawatan Rutin',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2A3B32)),
                    ),
                    const SizedBox(height: 15),
                    _buildTaskItem('Jangan Lupa Vaksin', 'Disarankan setiap 6 bulan sekali', Icons.vaccines, Colors.red[700]!),
                    _buildTaskItem('Potong Kuku Rutin', 'Pemeriksaan setiap 2-3 bulan', Icons.content_cut, Colors.orange[700]!),
                    _buildTaskItem('Cukur Bulu (Shearing)', 'Lakukan 1 tahun sekali (Musim Panas)', Icons.dry_cleaning, Colors.blue[600]!),

                    const SizedBox(height: 35),

                    // --- Bagian Perlu Perhatian (Alert Dinamis dari DB) ---
                    const Text(
                      'Perlu Perhatian',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2A3B32)),
                    ),
                    const SizedBox(height: 15),
                    
                    if (_alerts.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.green.shade200)),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle_outline, color: Colors.green),
                            SizedBox(width: 10),
                            Text('Semua alpaca dalam kondisi baik!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )
                    else
                      ..._alerts.map((alert) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildAlertCard(
                            '${alert['name']} (${alert['microchip_id']})',
                            'Status saat ini: ${alert['status']}',
                            Icons.warning_amber_rounded,
                            alert['status'] == 'Sakit' ? Colors.red : Colors.orange,
                          ),
                        );
                      }),

                    const SizedBox(height: 35),

                    // --- Bagian Preview Grafik (Dinamis dari DB) ---
                    const Text(
                      'Rata-rata Pertumbuhan',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2A3B32)),
                    ),
                    const SizedBox(height: 15),
                    _buildMiniChartCard(),
                    
                    const SizedBox(height: 40), 
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Card Statistik (Dinamis ukurannya)
  Widget _buildStatCard(String label, String value, Color topColor, {required double width}) {
    return Container(
      width: width,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 35,
            width: double.infinity,
            decoration: BoxDecoration(
              color: topColor,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
            ),
            child: Center(
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color:  AppColors.primarySage)),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Item Agenda
  Widget _buildTaskItem(String title, String subtitle, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color:  AppColors.bgOffWhite,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper Alert Card Dinamis
  Widget _buildAlertCard(String title, String subtitle, IconData icon, Color mainColor) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: mainColor.withOpacity(0.05), 
        border: Border.all(color: mainColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: mainColor, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: mainColor)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: mainColor.withOpacity(0.8), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper Preview Grafik Dinamis
  Widget _buildMiniChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:  AppColors.bgOffWhite,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          if (_chartData.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('Belum ada data pertumbuhan', style: TextStyle(color: Colors.grey)),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _chartData.map((data) {
                // Skala tinggi grafis agar proporsional
                double visualHeight = data['value'] * 1.5; 
                // Tentukan warna aksen jika nilai paling tinggi (opsional)
                Color barColor =  AppColors.primarySage; 
                
                return _buildBarChartItem(data['label'], visualHeight.clamp(10.0, 100.0), barColor, '${data['value'].toStringAsFixed(1)}kg');
              }).toList(),
            ),
        ],
      ),
    );
  }

  // Bar penyusun grafik mini
  Widget _buildBarChartItem(String label, double height, Color color, String valueLabel) {
    return Column(
      children: [
        Text(valueLabel, style: const TextStyle(fontSize: 10, color:  AppColors.primarySage, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Container(
          width: 30,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
      ],
    );
  }
}