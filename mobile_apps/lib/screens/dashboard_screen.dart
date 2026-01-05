import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/item_service.dart';
import '../models/item.dart';
import '../widgets/item_card.dart';
import 'login_screen.dart';
import 'add_item_screen.dart';
import 'detail_item_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ItemService _itemService = ItemService();

  List<Item> _allItems = [];      
  List<Item> _filteredItems = []; 
  bool _isLoading = true;         
  String _userName = "User";

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchItems(); 
  }

  void _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? "Teman";
      if (_userName.isNotEmpty) {
        _userName = _userName[0].toUpperCase() + _userName.substring(1);
      }
    });
  }

  Future<void> _fetchItems() async {
    setState(() => _isLoading = true);
    try {
      final items = await _itemService.getItems();
      setState(() {
        _allItems = items;
        _filteredItems = items; 
        _isLoading = false;
      });
    } catch (e) {
      print("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  void _runFilter(String keyword) {
    List<Item> results = [];
    if (keyword.isEmpty) {
      results = _allItems; 
    } else {
      results = _allItems.where((item) =>
        item.title.toLowerCase().contains(keyword.toLowerCase()) || 
        item.description.toLowerCase().contains(keyword.toLowerCase())
      ).toList();
    }

    setState(() {
      _filteredItems = results;
    });
  }

  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: Stack(
        children: [
          Container(
            height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2962FF), Color(0xFF448AFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Selamat Datang, 👋", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
                          SizedBox(height: 4),
                          Text(_userName, style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                        child: IconButton(icon: Icon(Icons.logout, color: Colors.white), onPressed: _logout),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                    ),
                    child: TextField(
                      onChanged: (value) => _runFilter(value), 
                      decoration: InputDecoration(
                        hintText: "Cari barang hilang...",
                        hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                        border: InputBorder.none,
                        icon: Icon(Icons.search, color: Colors.blueAccent),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Laporan Terbaru", style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                      Icon(Icons.filter_list, color: Colors.white70, size: 20),
                    ],
                  ),
                ),

                SizedBox(height: 10),

                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: _isLoading 
                      ? Center(child: CircularProgressIndicator(color: Colors.white))
                      : _filteredItems.isEmpty
                        ? _buildEmptyState() 
                        : RefreshIndicator(
                            onRefresh: _fetchItems,
                            child: ListView.builder(
                              padding: EdgeInsets.only(top: 10, bottom: 80),
                              itemCount: _filteredItems.length,
                              itemBuilder: (context, index) {
                                Item item = _filteredItems[index];
                                return ItemCard(
                                  item: item,
                                  onTap: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => DetailItemScreen(item: item)),
                                    );
                                    if (result == true) _fetchItems();
                                  },
                                );
                              },
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddItemScreen()));
          if (result == true) {
            _fetchItems();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.blueAccent, content: Text("Laporan berhasil dikirim!")));
          }
        },
        backgroundColor: Color(0xFF2962FF),
        icon: Icon(Icons.add_circle_outline),
        label: Text("Lapor Barang", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        elevation: 4,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
            child: Icon(Icons.search_off, size: 50, color: Colors.grey),
          ),
          SizedBox(height: 16),
          Text("Barang tidak ditemukan", style: GoogleFonts.poppins(fontSize: 16, color: Colors.white)),
        ],
      ),
    );
  }
}