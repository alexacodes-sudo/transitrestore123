import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Signin&Resgisters/sign_in.dart';

import '../Admin_Pages/LostItemPage.dart';
import '../Admin_Pages/DeliveryPage.dart';
import '../Admin_Pages/AdminProfile.dart';

class Adminhomepage extends StatelessWidget {
  const Adminhomepage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),

      appBar: AppBar(
        backgroundColor: const Color(0xFF203A43),
        elevation: 0,
        title: const Text("Admin Dashboard"),
        actions: [

          // ✅ LOGOUT BUTTON
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => const SignInPage()),
                    (route) => false,
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 10),

            const Text(
              "Welcome Admin 👋",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ===================== CARDS =====================
            Row(
              children: [

                Expanded(
                  child: streamBox(
                    title: "Lost Items",
                    icon: Icons.report,
                    color: Colors.orange,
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

                Expanded(
                  child: streamBox(
                    title: "Matches",
                    icon: Icons.compare_arrows,
                    color: Colors.blue,
                    stream: FirebaseFirestore.instance
                        .collection('lost_reports')
                        .where('status', isEqualTo: 'matched')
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

            streamBox(
              title: "Delivery Requests",
              icon: Icons.local_shipping,
              color: Colors.green,
              stream: FirebaseFirestore.instance
                  .collection('delivery_requests')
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

      // ===================== NAV =====================
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1A3040),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          if (index == 1) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const LostItemsPage()));
          }

          if (index == 4) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const Adminprofile()));
          }
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: "Report"),
          BottomNavigationBarItem(icon: Icon(Icons.compare), label: "Matches"),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: "Delivery"),
          BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: "Profile"),
        ],
      ),
    );
  }

  // ===================== CARD =====================
  Widget streamBox({
    required String title,
    required IconData icon,
    required Color color,
    required Stream stream,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: StreamBuilder(
        stream: stream,
        builder: (context, snapshot) {

          int count = 0;
          if (snapshot.hasData) {
            count = (snapshot.data as QuerySnapshot).docs.length;
          }

          return Container(
            height: 120,
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: const Color(0xFF1A3040),
              borderRadius: BorderRadius.circular(15),

              // ✅ NO OPACITY USED
              border: Border.all(color: color),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 30, color: color),
                const Spacer(),

                Text(
                  count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  title,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}