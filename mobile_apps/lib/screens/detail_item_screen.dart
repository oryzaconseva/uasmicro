import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/item.dart';
import '../services/item_service.dart';

class DetailItemScreen extends StatelessWidget {
  final Item item;
  DetailItemScreen({required this.item});

  final ItemService _itemService = ItemService();

  void _handleClaim(BuildContext context) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Konfirmasi Selesai", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text("Apakah barang ini benar sudah ditemukan/dikembalikan ke pemiliknya?", style: GoogleFonts.poppins()),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Belum", style: GoogleFonts.poppins(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: StadiumBorder()),
            child: Text("Ya, Selesai", style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm) {
      bool success = await _itemService.claimItem(item.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("Status berhasil diupdate!")));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text("Gagal update status!")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLost = item.type == 'LOST';
    final isClaimed = item.status == 'CLAIMED';
    final primaryColor = isLost ? Color(0xFFFF6D00) : Color(0xFF00BFA5);
    final statusText = isClaimed ? "SELESAI DITANGANI" : (isLost ? "BARANG HILANG" : "BARANG DITEMUKAN");
    final statusBgColor = isClaimed ? Colors.green : primaryColor;

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: Stack(
        children: [
          Container(
            height: 320,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2962FF), Color(0xFF448AFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: Icon(
                  isClaimed ? Icons.check_circle_outline : (isLost ? Icons.search_off_rounded : Icons.volunteer_activism_rounded),
                  size: 120,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 240),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
                  ),
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: statusBgColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: statusBgColor.withOpacity(0.5)),
                          ),
                          child: Text(
                            statusText,
                            style: GoogleFonts.poppins(color: statusBgColor, fontWeight: FontWeight.w700, letterSpacing: 1),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),

                      Text(
                        item.title,
                        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(child: _buildInfoTile(Icons.location_on_rounded, "Lokasi ID", item.location, Colors.blueAccent)),
                          SizedBox(width: 16),
                          Expanded(child: _buildInfoTile(Icons.calendar_month_rounded, "Tanggal Dilaporkan", _formatDate(item.date), Colors.orangeAccent)),
                        ],
                      ),
                      SizedBox(height: 24),

                      Divider(color: Colors.grey[200]),
                      SizedBox(height: 16),

                      // Deskripsi
                      Text("Keterangan / Ciri-ciri:", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Color(0xFFF5F7FA), borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          item.description.isNotEmpty ? item.description : "Tidak ada keterangan tambahan.",
                          style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54, height: 1.6),
                        ),
                      ),
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildCircularIconButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                  ],
                ),
              ),
            ),
          ),

          if (!isClaimed)
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 12, offset: Offset(0, 6))],
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _handleClaim(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  icon: Icon(Icons.check_circle_rounded, color: Colors.white),
                  label: Text("TANDAI SELESAI / DITEMUKAN", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
          SizedBox(height: 4),
          Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildCircularIconButton(IconData icon, VoidCallback onPressed, {Color color = Colors.white}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: color),
        onPressed: onPressed,
      ),
    );
  }

  String _formatDate(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (e) {
      return rawDate;
    }
  }
}