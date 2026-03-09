import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:growpaca/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:growpaca/db/db_helper.dart'; // Sesuaikan path ini
import 'dart:math';

class GrowthTrackerScreen extends StatefulWidget {
  final String initialAlpaca;
  
  const GrowthTrackerScreen({super.key, this.initialAlpaca = ''});

  @override
  State<GrowthTrackerScreen> createState() => _GrowthTrackerScreenState();
}

class _GrowthTrackerScreenState extends State<GrowthTrackerScreen> {
  // State Dinamis
  bool _isLoading = true;
  List<Map<String, dynamic>> _userAlpacas = [];
  List<Map<String, dynamic>> _currentHistory = [];
  
  String? _selectedAlpacaName;
  int? _selectedAlpacaId;

  // Controller form input
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _monthController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  // --- BACA DATA DARI SQLITE ---
  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    
    if (userId != null) {
      // 1. Ambil daftar alpaca milik user
      final alpacas = await DatabaseHelper.instance.getAlpacasByUser(userId);
      
      setState(() {
        _userAlpacas = alpacas;
        
        if (_userAlpacas.isNotEmpty) {
          // 2. Set alpaca awal
          bool exists = _userAlpacas.any((a) => a['name'] == widget.initialAlpaca);
          final firstAlpaca = exists 
              ? _userAlpacas.firstWhere((a) => a['name'] == widget.initialAlpaca) 
              : _userAlpacas.first;
              
          _selectedAlpacaName = firstAlpaca['name'];
          _selectedAlpacaId = firstAlpaca['id'];
        }
      });

      // 3. Muat grafik untuk alpaca yang terpilih
      if (_selectedAlpacaId != null) {
        await _loadMeasurements(_selectedAlpacaId!);
      }
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _loadMeasurements(int alpacaId) async {
    final measurements = await DatabaseHelper.instance.getMeasurementsByAlpaca(alpacaId);
    setState(() {
      _currentHistory = measurements;
    });
  }

  // --- SIMPAN PENGUKURAN KE SQLITE ---
  Future<void> _saveMeasurement() async {
    if (_weightController.text.isEmpty || _heightController.text.isEmpty || _monthController.text.isEmpty || _selectedAlpacaId == null) return;

    final double weight = double.tryParse(_weightController.text) ?? 0;
    final double height = double.tryParse(_heightController.text) ?? 0;
    final int month = int.tryParse(_monthController.text) ?? 0;

    // Format tanggal elegan (Misal: 08 Mar 2026)
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    final dateString = '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}';

    final measurementData = {
      'alpaca_id': _selectedAlpacaId,
      'month': month,
      'weight': weight,
      'height': height,
      'date': dateString,
    };

    await DatabaseHelper.instance.insertMeasurement(measurementData);
    
    _weightController.clear();
    _heightController.clear();
    _monthController.clear();
    
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Data berhasil disimpan!'), backgroundColor:  AppColors.primarySage));
    
    // Refresh grafik
    _loadMeasurements(_selectedAlpacaId!);
  }

  void _showInputBottomSheet() {
    if (_selectedAlpacaId == null) return; // Mencegah error jika belum ada alpaca

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 25, right: 25, top: 30,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ukur $_selectedAlpacaName', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2A3B32))),
              const SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _monthController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Bulan Ke-',
                        prefixIcon: const Icon(Icons.calendar_month, color:  AppColors.primarySage),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                        focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color:  AppColors.primarySage, width: 2), borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              
              TextField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Berat Badan (kg)',
                  prefixIcon: const Icon(Icons.scale, color:  AppColors.primarySage),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color:  AppColors.primarySage, width: 2), borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _heightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Tinggi Bahu (cm)',
                  prefixIcon: const Icon(Icons.height, color:  AppColors.primarySage),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color:  AppColors.primarySage, width: 2), borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:  AppColors.primarySage,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: _saveMeasurement, 
                  child: const Text('SIMPAN DATA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor:  AppColors.bgOffWhite, body: Center(child: CircularProgressIndicator(color:  AppColors.primarySage)));
    }

    if (_userAlpacas.isEmpty) {
      return Scaffold(
        backgroundColor:  AppColors.bgOffWhite,
        appBar: AppBar(backgroundColor:  AppColors.bgOffWhite, elevation: 0, leading: const BackButton(color: Colors.black)),
        body: const Center(child: Text('Anda belum memiliki Alpaca.', style: TextStyle(fontSize: 16, color: Colors.grey))),
      );
    }

    double minWeight = 0, maxWeight = 50, minMonth = 0, maxMonth = 12;
    if (_currentHistory.isNotEmpty) {
      minWeight = _currentHistory.map((e) => (e['weight'] as num).toDouble()).reduce(min);
      maxWeight = _currentHistory.map((e) => (e['weight'] as num).toDouble()).reduce(max);
      minMonth = _currentHistory.map((e) => (e['month'] as num).toDouble()).reduce(min);
      maxMonth = _currentHistory.map((e) => (e['month'] as num).toDouble()).reduce(max);
    }

    return Scaffold(
      backgroundColor:  AppColors.bgOffWhite,
      appBar: AppBar(
        backgroundColor:  AppColors.bgOffWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2A3B32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedAlpacaName,
            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF2A3B32)),
            style: const TextStyle(color: Color(0xFF2A3B32), fontWeight: FontWeight.bold, fontSize: 18),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(15),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedAlpacaName = newValue;
                  _selectedAlpacaId = _userAlpacas.firstWhere((a) => a['name'] == newValue)['id'];
                  _loadMeasurements(_selectedAlpacaId!);
                });
              }
            },
            items: _userAlpacas.map<DropdownMenuItem<String>>((alpaca) {
              return DropdownMenuItem<String>(
                value: alpaca['name'],
                child: Row(
                  children: [
                    const Icon(Icons.pets, size: 16, color:  AppColors.primarySage),
                    const SizedBox(width: 8),
                    Text(alpaca['name']),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.only(top: 25, bottom: 15, left: 15, right: 25),
            height: 300,
            decoration: BoxDecoration(
              color:  AppColors.chartBgColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 8))],
            ),
            child: _currentHistory.isEmpty 
              ? const Center(child: Text('Belum ada data pengukuran', style: TextStyle(color: Colors.white54)))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 10, bottom: 20),
                      child: Text(
                        'Kurva Berat Badan',
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 5, 
                            getDrawingHorizontalLine: (value) => FlLine(color: Colors.white.withOpacity(0.1), strokeWidth: 1),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 22,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  if (value != value.toInt()) return const SizedBox();
                                  return Text('Bln ${value.toInt()}', style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold));
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 10,
                                reservedSize: 30,
                                getTitlesWidget: (value, meta) {
                                  return Text('${value.toInt()} kg', style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold));
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          minX: (minMonth - 0.5).clamp(0.0, double.infinity), 
                          maxX: maxMonth + 0.5,
                          minY: (minWeight - 5).clamp(0.0, double.infinity), 
                          maxY: maxWeight + 5,
                          lineBarsData: [
                            LineChartBarData(
                              // --- BAGIAN YANG DIPERBAIKI ---
                              spots: (List<Map<String, dynamic>>.from(_currentHistory)
                                    ..sort((a, b) => (a['month'] as int).compareTo(b['month'] as int)))
                                  .map((data) => FlSpot((data['month'] as num).toDouble(), (data['weight'] as num).toDouble()))
                                  .toList(),
                              isCurved: true,
                              color:  AppColors.accentNeonGreen,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [ AppColors.accentNeonGreen.withOpacity(0.3),  AppColors.accentNeonGreen.withOpacity(0.0)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Riwayat Pengukuran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2A3B32))),
            ),
          ),

          // TABEL RIWAYAT
          Expanded(
            child: _currentHistory.isEmpty
              ? Center(child: Text('Mulai ukur alpaca Anda bulan ini!', style: TextStyle(color: Colors.grey.shade500)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _currentHistory.length,
                  itemBuilder: (context, index) {
                    final data = _currentHistory[index];
                    return _buildHistoryCard(data);
                  },
                ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showInputBottomSheet,
        backgroundColor:  AppColors.primarySage,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Pengukuran Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color:  AppColors.bgOffWhite, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.calendar_today, color:  AppColors.primarySage, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['date'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2A3B32))),
                const SizedBox(height: 4),
                Text('Bulan ke-${data['month']}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${data['weight']} kg', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color:  AppColors.primarySage)),
              const SizedBox(height: 4),
              Text('${data['height']} cm', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}