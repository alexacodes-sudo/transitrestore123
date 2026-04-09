import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDeliveryPage extends StatelessWidget {
  const AdminDeliveryPage({super.key});

  Color getColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'on_the_way':
        return Colors.blue;
      case 'delivered':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Delivery Requests")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('delivery_requests')
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No requests"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final status = data['status'] ?? 'pending';

              return Card(
                margin: const EdgeInsets.all(10),
                child: Padding(
                  padding: const EdgeInsets.all(12),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ✅ ALL FIELDS NOW WORKING
                      Text("Item: ${data['itemDescription']}"),
                      Text("Name: ${data['recipientName']}"),
                      Text("Contact: ${data['contactNumber']}"),
                      Text("Method: ${data['deliveryType']}"),
                      Text("Address: ${data['deliveryAddress']}"),

                      const SizedBox(height: 5),

                      Text(
                        "Status: ${status.toUpperCase()}",
                        style: TextStyle(
                          color: getColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [

                          ElevatedButton(
                            onPressed: status == 'pending'
                                ? () async {
                              await doc.reference.update({
                                'status': 'on_the_way',
                              });
                            }
                                : null,
                            child: const Text("Approve"),
                          ),

                          const SizedBox(width: 8),

                          ElevatedButton(
                            onPressed: status == 'pending'
                                ? () async {
                              await doc.reference.update({
                                'status': 'rejected',
                              });
                            }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text("Reject"),
                          ),

                          const SizedBox(width: 8),

                          ElevatedButton(
                            onPressed: status == 'on_the_way'
                                ? () async {
                              await doc.reference.update({
                                'status': 'delivered',
                              });
                            }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text("Delivered"),
                          ),
                        ],
                      )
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