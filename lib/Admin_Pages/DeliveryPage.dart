import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDeliveryPage extends StatelessWidget {
  const AdminDeliveryPage({super.key});

  // ===================== APPROVE =====================
  void approve(String id, BuildContext context) async {
    await FirebaseFirestore.instance
        .collection('deliveries')
        .doc(id)
        .update({'status': 'approved'});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Delivery approved")),
    );
  }

  // ===================== CANCEL =====================
  void cancel(String id, BuildContext context) async {
    await FirebaseFirestore.instance
        .collection('deliveries')
        .doc(id)
        .update({'status': 'cancelled'});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Delivery canceled")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text("Delivery Requests"),
      ),

      // ===================== REAL-TIME LIST =====================
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('deliveries')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {

          // LOADING
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data!.docs;

          // EMPTY
          if (requests.isEmpty) {
            return const Center(child: Text("No delivery requests."));
          }

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {

              final doc = requests[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(

                  // NAME
                  title: Text(data['recipientName'] ?? "No Name"),

                  // DETAILS
                  subtitle: Text(
                    "Item: ${data['itemDescription'] ?? "-"}\n"
                        "Status: ${data['status'] ?? "pending"}",
                  ),

                  // ACTIONS
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // APPROVE
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => approve(doc.id, context),
                      ),

                      // CANCEL
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => cancel(doc.id, context),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}