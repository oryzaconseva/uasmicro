import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/item.dart';

class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;

  const ItemCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLost = item.type == 'LOST';
    final isClaimed = item.status == 'CLAIMED';

    final primaryColor = isLost ? Color(0xFFFF6D00) : Color(0xFF00BFA5); 
    final bgColor = isLost ? Color(0xFFFFF3E0) : Color(0xFFE0F2F1);
    
    String statusText = isLost ? "KEHILANGAN" : "DITEMUKAN";
    if (isClaimed) statusText = "SELESAI";
    Color statusBadgeColor = isClaimed ? Colors.green : primaryColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 100,
              height: 110,
              decoration: BoxDecoration(
                color: isClaimed ? Colors.grey[300] : bgColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: Center(
                child: Icon(
                  isClaimed 
                    ? Icons.check_circle_outline 
                    : (isLost ? Icons.search : Icons.volunteer_activism),
                  size: 40,
                  color: isClaimed ? Colors.grey : primaryColor,
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBadgeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusText,
                        style: GoogleFonts.poppins(
                          color: statusBadgeColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      item.title,
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                        SizedBox(width: 4),
                        Expanded(child: Text("Lokasi ID: ${item.location}", style: TextStyle(color: Colors.grey, fontSize: 12))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
             Padding(
               padding: const EdgeInsets.only(right: 12.0),
               child: Icon(Icons.chevron_right, color: Colors.grey[300]),
             ),
          ],
        ),
      ),
    );
  }
}