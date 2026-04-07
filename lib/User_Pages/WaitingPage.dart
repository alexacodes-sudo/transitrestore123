import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'UserDelivery.dart';

class WaitingPage extends StatelessWidget {
  const WaitingPage({super.key});

  // ================= STATUS COLOR =================
  Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'matched':
      case 'possible_match':
        return Colors.blue;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ================= STATUS ICON =================
  IconData getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'matched':
      case 'possible_match':
        return Icons.search;
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  // ================= DATE =================
  String formatDate(Timestamp? timestamp) {
    if (timestamp == null) return "Just now";
    final d = timestamp.toDate();
    return "${d.month}/${d.day}/${d.year}";
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0F2027),

      appBar: AppBar(
        backgroundColor: const Color(0xFF203A43),
        title: const Text("My Reports"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('lost_reports')
            .where('userId', isEqualTo: user?.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No reports yet",
                style: TextStyle(color: Colors.white38),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              // 🔥 FIXED STATUS (IMPORTANT)
              final rawStatus = data['status'] ?? 'pending';
              final status = rawStatus.toString().toLowerCase().trim();

              // 🔍 DEBUG (check console)
              print("STATUS DEBUG: $status");

              final color = getStatusColor(status);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                  color: const Color(0xFF1A3040),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ================= STATUS =================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        Row(
                          children: [
                            Icon(
                              getStatusIcon(status),
                              color: color,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              status.toUpperCase(),
                              style: TextStyle(color: color),
                            ),
                          ],
                        ),

                        Text(
                          formatDate(data['createdAt']),
                          style:
                          const TextStyle(color: Colors.white38),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // ================= ITEM =================
                    Text(
                      data['itemDescription'] ?? "",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      "Route: ${data['busRoute']}",
                      style: const TextStyle(color: Colors.white70),
                    ),

                    Text(
                      "Bus: ${data['busNumber']}",
                      style: const TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 15),

                    // ================= BUTTON =================
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(

                        onPressed: status == 'approved'
                            ? () {
                          print("BUTTON CLICKED ✅");

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DeliveryPage(
                                report: {
                                  'id': doc.id,
                                  ...data,
                                },
                              ),
                            ),
                          );
                        }
                            : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  "Status is: $status"),
                            ),
                          );
                        },

                        icon: const Icon(Icons.local_shipping),

                        label: Text(
                          status == 'approved'
                              ? "Request Delivery"
                              : "Not Available",
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: status == 'approved'
                              ? Colors.blue
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}