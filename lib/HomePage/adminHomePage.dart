import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../Admin_Pages/LostItemPage.dart';
import '../Admin_Pages/MatchesPage.dart';
import '../Admin_Pages/DeliveryPage.dart';

class Adminhomepage extends StatelessWidget {
  const Adminhomepage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ===================== HEADER =====================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        "assets/icons/logoorig-removebg-preview.png",
                        height: 35,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "TransitRestore",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const Row(
                    children: [
                      Icon(Icons.notifications_none),
                      SizedBox(width: 8),
                      Text("Admin"),
                      SizedBox(width: 6),
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.blue,
                        child: Icon(Icons.person, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 30),

              const Text(
                "Admin Dashboard",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // ===================== LOST + MATCH =====================
              Row(
                children: [

                  // LOST REPORT COUNT
                  Expanded(
                    child: streamBox(
                      title: "Lost Items",
                      icon: Icons.report,
                      stream: FirebaseFirestore.instance
                          .collection('lost_reports')
                          .snapshots(),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LostItemsPage()),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  // MATCH COUNT (same bus = match)
                  Expanded(
                    child: streamBox(
                      title: "Matches",
                      icon: Icons.compare_arrows,
                      stream: FirebaseFirestore.instance
                          .collection('lost_reports')
                          .snapshots(),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LostItemsPage()),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // ===================== DELIVERY =====================
              streamBox(
                title: "Delivery Requests",
                icon: Icons.local_shipping,
                stream: FirebaseFirestore.instance
                    .collection('deliveries')
                    .snapshots(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminDeliveryPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // ===================== BOTTOM NAV =====================
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: "Report"),
          BottomNavigationBarItem(icon: Icon(Icons.compare), label: "Matches"),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: "Delivery"),
          BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: "Admin"),
        ],
      ),
    );
  }

  // ===================== REAL-TIME BOX =====================
  Widget streamBox({
    required String title,
    required IconData icon,
    required Stream<QuerySnapshot> stream,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snapshot) {

          int count = snapshot.data?.docs.length ?? 0;

          return Container(
            height: 120,
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 8,
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 30, color: Colors.blue),
                const Spacer(),
                Text(
                  "$count: $title",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}