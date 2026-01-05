import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/master_service.dart';
import '../services/item_service.dart';
import '../models/location.dart';
import '../models/category.dart';

class AddItemScreen extends StatefulWidget {
  @override
  _AddItemScreenState createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  
  String _selectedType = "LOST"; 
  int? _selectedLocationId;
  int? _selectedCategoryId;

  List<Location> _locations = [];
  List<Category> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMasterData();
  }

  void _loadMasterData() async {
    final masterService = MasterService();
    final locs = await masterService.getLocations();
    final cats = await masterService.getCategories();
    setState(() {
      _locations = locs;
      _categories = cats;
    });
  }

  void _submitData() async {
    if (_titleController.text.isEmpty || _selectedLocationId == null || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.redAccent, content: Text("Mohon lengkapi semua data!")));
      return;
    }

    setState(() { _isLoading = true; });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userIdStr = prefs.getString('user_id') ?? "0";
    int userId = int.parse(userIdStr);

    final itemService = ItemService();
    bool success = await itemService.addItem(
      userId, 
      _titleController.text, 
      _descController.text, 
      _selectedType, 
      _selectedLocationId!, 
      _selectedCategoryId!,
      ""
    );

    setState(() { _isLoading = false; });

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal kirim data!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA), 
      body: Stack(
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2962FF), Color(0xFF448AFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                          child: IconButton(
                            icon: Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        SizedBox(width: 16),
                        Text(
                          "Buat Laporan",
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    margin: EdgeInsets.only(bottom: 30),
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [
                            Icon(Icons.edit_note, color: Colors.blueAccent, size: 28),
                            SizedBox(width: 10),
                            Text("Detail Barang", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ],
                        ),
                        Divider(height: 30, color: Colors.grey[200]),

                        _buildLabel("Nama Barang"),
                        _buildTextField(_titleController, "Contoh: iPhone 11 Pro", Icons.shopping_bag),

                        SizedBox(height: 20),

                        _buildLabel("Ciri-ciri / Keterangan"),
                        _buildTextField(_descController, "Warna, kondisi, dll...", Icons.description, maxLines: 3),

                        SizedBox(height: 20),

                        _buildLabel("Jenis Laporan"),
                        _buildDropdown<String>(
                          value: _selectedType,
                          items: [
                            DropdownMenuItem(value: "LOST", child: Text("Barang Hilang (LOST)")),
                            DropdownMenuItem(value: "FOUND", child: Text("Barang Temuan (FOUND)")),
                          ],
                          onChanged: (val) => setState(() => _selectedType = val!),
                          icon: Icons.swap_horiz,
                        ),

                        SizedBox(height: 20),

                        _buildLabel("Lokasi Kejadian"),
                        _buildDropdown<int>(
                          value: _selectedLocationId,
                          items: _locations.map((loc) => DropdownMenuItem(value: loc.id, child: Text(loc.name))).toList(),
                          onChanged: (val) => setState(() => _selectedLocationId = val),
                          hint: "Pilih Lokasi",
                          icon: Icons.location_on,
                        ),

                        SizedBox(height: 20),

                        
                        _buildLabel("Kategori Barang"),
                        _buildDropdown<int>(
                          value: _selectedCategoryId,
                          items: _categories.map((cat) => DropdownMenuItem(value: cat.id, child: Text(cat.name))).toList(),
                          onChanged: (val) => setState(() => _selectedCategoryId = val),
                          hint: "Pilih Kategori",
                          icon: Icons.category,
                        ),

                        SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: _isLoading
                            ? Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _submitData,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF2962FF),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 8,
                                  shadowColor: Color(0xFF2962FF).withOpacity(0.4),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.send_rounded, color: Colors.white),
                                    SizedBox(width: 10),
                                    Text("KIRIM LAPORAN", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                  ],
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(text, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey[700])),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF4F6F8), 
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({required T? value, required List<DropdownMenuItem<T>> items, required Function(T?) onChanged, String? hint, required IconData icon}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          hint: hint != null ? Text(hint, style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14)) : null,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey),
          isExpanded: true,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
          style: GoogleFonts.poppins(color: Colors.black87, fontSize: 14),
          underline: SizedBox(), 
        ),
      ),
    );
  }
}