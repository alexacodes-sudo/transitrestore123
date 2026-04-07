import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDeliveryPage extends StatelessWidget {
  const AdminDeliveryPage({super.key});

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

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text("Item: ${data['itemDescription']}"),
                      Text("Name: ${data['fullName']}"),
                      Text("Contact: ${data['contact']}"),
                      Text("Method: ${data['method']}"),
                      Text("Address: ${data['address']}"),
                      Text("ID: ${data['idNumber']}"),
                      Text("Status: ${data['status']}"),

                      const SizedBox(height: 10),

                      Row(
                        children: [

                          // ✅ APPROVE
                          ElevatedButton(
                            onPressed: () async {
                              await doc.reference.update({
                                'status': 'on_the_way',
                              });
                            },
                            child: const Text("Approve"),
                          ),

                          const SizedBox(width: 10),

                          // ❌ REJECT
                          ElevatedButton(
                            onPressed: () async {
                              await doc.reference.update({
                                'status': 'rejected',
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text("Reject"),
                          ),

                          const SizedBox(width: 10),

                          // ✅ DELIVERED
                          ElevatedButton(
                            onPressed: () async {
                              await doc.reference.update({
                                'status': 'delivered',
                              });
                            },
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