import 'dart:io';
import 'package:flutter/material.dart';
import 'package:growpaca/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:growpaca/db/db_helper.dart';

class AddAlpacaScreen extends StatefulWidget {
  final Map<String, dynamic>? alpacaToEdit;

  const AddAlpacaScreen({super.key, this.alpacaToEdit});

  @override
  State<AddAlpacaScreen> createState() => _AddAlpacaScreenState();
}

class _AddAlpacaScreenState extends State<AddAlpacaScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _sireController = TextEditingController(); 
  final TextEditingController _damController = TextEditingController();  
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController(); 

  String _selectedGender = 'Jantan';
  String _selectedStatus = 'Sehat';
  String _selectedBreed = 'Huacaya'; 
  File? _selectedImage; 
  String? _existingAssetPath; 

  bool _isLoading = false;

  final List<String> _genderOptions = ['Jantan', 'Betina'];
  final List<String> _statusOptions = ['Sehat', 'Butuh Cukur', 'Hamil', 'Sakit'];
  final List<String> _breedOptions = ['Huacaya', 'Suri'];

  @override
  void initState() {
    super.initState();
    if (widget.alpacaToEdit != null) {
      final data = widget.alpacaToEdit!;
      _nameController.text = data['name'] ?? '';
      _idController.text = data['id'] ?? ''; 
      _colorController.text = data['color'] ?? '';
      _sireController.text = (data['sire_id'] == 'Tidak Diketahui' || data['sire_id'] == 'Sire Gen') ? '' : (data['sire_id'] ?? '');
      _damController.text = (data['dam_id'] == 'Tidak Diketahui' || data['dam_id'] == 'Dam Gen') ? '' : (data['dam_id'] ?? '');
      _ageController.text = data['age'] ?? '';
      
      _weightController.text = data['weight'].toString().replaceAll(' kg', '');
      _heightController.text = data['height'].toString().replaceAll(' cm', '');

      _selectedGender = _genderOptions.contains(data['gender']) ? data['gender'] : 'Jantan';
      _selectedStatus = _statusOptions.contains(data['status']) ? data['status'] : 'Sehat';
      _selectedBreed = _breedOptions.contains(data['breed']) ? data['breed'] : 'Huacaya';
      
      if (data['imageFile'] != null && data['imageFile'] is File) {
        _selectedImage = data['imageFile'];
      } else if (data['image_path'] != null && data['image_path'].toString().contains('assets/')) {
        _existingAssetPath = data['image_path'];
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _colorController.dispose();
    _sireController.dispose();
    _damController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

bool _isPickingImage = false; // Guard buat mencegah double-tap galeri

  Future<void> _pickImage() async {
    // 1. Cek apakah proses ambil gambar lagi jalan
    if (_isPickingImage) return; 

    setState(() {
      _isPickingImage = true; // Lock fungsinya
    });

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _existingAssetPath = null;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    } finally {
      // 2. Buka kuncinya setelah selesai (entah pilih foto atau cancel)
      setState(() {
        _isPickingImage = false; 
      });
    }
  }

  Future<void> _saveAlpaca() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImage == null && _existingAssetPath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Harap tambahkan foto alpaca!'), backgroundColor: Colors.red),
        );
        return; 
      }

      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 3));

      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt('userId');
      if (userId == null) {
        setState(() => _isLoading = false);
        return;
      }

      Color statusColor = Colors.green.shade100;
      Color textColor = Colors.green.shade800;
      
      if (_selectedStatus == 'Butuh Cukur') {
        statusColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
      } else if (_selectedStatus == 'Hamil') {
        statusColor = Colors.pink.shade100;
        textColor = Colors.pink.shade800;
      } else if (_selectedStatus == 'Sakit') {
        statusColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
      }

      String sireId = _sireController.text.trim();
      String damId = _damController.text.trim();
      String generationTag = (sireId.isEmpty && damId.isEmpty) ? 'Indukan Pertama (F0)' : 'Keturunan';

      String finalImagePath = _selectedImage != null 
          ? _selectedImage!.path 
          : (_existingAssetPath ?? '');

      final dbRow = {
        'user_id': userId,
        'name': _nameController.text.trim(),
        'microchip_id': _idController.text.trim().toUpperCase(),
        'gender': _selectedGender,
        'breed': _selectedBreed,
        'color': _colorController.text.trim(),
        'sire_id': sireId.isEmpty ? 'Tidak Diketahui' : sireId,
        'dam_id': damId.isEmpty ? 'Tidak Diketahui' : damId,
        'generation': generationTag, 
        'age': _ageController.text.trim(),
        'weight': '${_weightController.text.trim()} kg',
        'height': '${_heightController.text.trim()} cm',
        'status': _selectedStatus,
        'status_color': statusColor.value, 
        'text_color': textColor.value,
        'image_path': finalImagePath, 
      };

      if (widget.alpacaToEdit != null) {
        dbRow['id'] = widget.alpacaToEdit!['db_id']; 
        await DatabaseHelper.instance.updateAlpaca(dbRow);
      } else {
        await DatabaseHelper.instance.insertAlpaca(dbRow);
      }

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pop(context, _nameController.text.trim());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditMode = widget.alpacaToEdit != null;
    final String titleText = isEditMode ? 'Edit Alpaca' : 'Registrasi Alpaca';
    final String buttonText = isEditMode ? 'SIMPAN PERUBAHAN' : 'SIMPAN DATA ALPACA';

    return Scaffold(
      backgroundColor: AppColors.bgOffWhite,
      appBar: AppBar(
        surfaceTintColor: AppColors.bgOffWhite,
        backgroundColor: AppColors.bgOffWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2A3B32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(titleText, style: const TextStyle(color: Color(0xFF2A3B32), fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 130, height: 130,
                        decoration: BoxDecoration(
                          color: AppColors.primarySage.withOpacity(0.05),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primarySage, width: 2),
                          image: _selectedImage != null 
                              ? DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover)
                              : (_existingAssetPath != null 
                                  ? DecorationImage(image: AssetImage(_existingAssetPath!), fit: BoxFit.cover)
                                  : null),
                        ),
                        child: (_selectedImage == null && _existingAssetPath == null)
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo_outlined, color: AppColors.primarySage, size: 35),
                                    SizedBox(height: 5),
                                    Text('Tambah Foto', style: TextStyle(color: AppColors.primarySage, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),

                  _buildSectionTitle('Informasi Dasar'),
                  const SizedBox(height: 15),
                  _buildTextField('Nama Alpaca', Icons.pets, _nameController),
                  const SizedBox(height: 15),
                  
                  // FIX OVERFLOW DI SINI DENGAN FLEXIBLE
                  Row(
                    children: [
                      Flexible(
                        flex: 3, 
                        child: _buildTextField('Microchip ID', Icons.tag, _idController)
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        flex: 2, 
                        child: _buildDropdown('Status', _statusOptions, _selectedStatus, (val) => setState(() => _selectedStatus = val!))
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(child: _buildDropdown('Jenis Kelamin', _genderOptions, _selectedGender, (val) => setState(() => _selectedGender = val!))),
                      const SizedBox(width: 15),
                      Expanded(child: _buildDropdown('Ras / Breed', _breedOptions, _selectedBreed, (val) => setState(() => _selectedBreed = val!))),
                    ],
                  ),
                  const SizedBox(height: 15),
                  _buildTextField('Warna Bulu (Misal: Putih Polos)', Icons.palette_outlined, _colorController, isRequired: false),
                  const SizedBox(height: 30),

                  _buildSectionTitle('Silsilah & Genetika'),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(child: _buildTextField('ID Bapak (Sire)', Icons.male, _sireController, isRequired: false)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildTextField('ID Ibu (Dam)', Icons.female, _damController, isRequired: false)),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 8, left: 5),
                    child: Text('*Kosongkan jika bukan hasil ternak sendiri (Indukan Pertama/F0)', style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
                  ),
                  const SizedBox(height: 30),

                  _buildSectionTitle('Metrik Fisik Awal'),
                  const SizedBox(height: 15),
                  _buildTextField('Umur (Misal: 2 Thn 1 Bln)', Icons.cake_outlined, _ageController),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(child: _buildTextField('Berat (kg)', Icons.scale, _weightController, isNumber: true)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildTextField('Tinggi (cm)', Icons.height, _heightController, isNumber: true)),
                    ],
                  ),
                  
                  const SizedBox(height: 50),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveAlpaca,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primarySage,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: Text(buttonText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          if (_isLoading)
            Container(
              color: Colors.white.withOpacity(0.8),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.primarySage),
                    SizedBox(height: 20),
                    Text('Memproses Data...', style: TextStyle(color: AppColors.primarySage, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2A3B32))),
        const SizedBox(height: 5),
        Container(width: 40, height: 3, decoration: BoxDecoration(color: AppColors.primarySage, borderRadius: BorderRadius.circular(10))),
      ],
    );
  }

  Widget _buildTextField(String label, IconData icon, TextEditingController controller, {bool isNumber = false, bool isRequired = true}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primarySage, size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: AppColors.primarySage, width: 2)),
      ),
      validator: isRequired ? (value) => value!.isEmpty ? 'Wajib diisi' : null : null,
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: Colors.white, 
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 14)))).toList(),
      onChanged: onChanged,
    );
  }
}