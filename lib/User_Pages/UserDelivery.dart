import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryPage extends StatefulWidget {
  final Map<String, dynamic> report;

  const DeliveryPage({super.key, required this.report});

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {

  final name = TextEditingController();
  final contact = TextEditingController();
  final address = TextEditingController();

  bool isLoading = false;
  String deliveryType = "delivery"; // delivery or pickup

  Future<void> submit() async {

    if (name.text.isEmpty || contact.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill required fields")),
      );
      return;
    }

    if (deliveryType == "delivery" && address.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Address required")),
      );
      return;
    }

    setState(() => isLoading = true);

    await FirebaseFirestore.instance
        .collection('delivery_requests')
        .add({
      'reportId': widget.report['id'],
      'userId': widget.report['userId'],
      'recipientName': name.text,
      'contactNumber': contact.text,
      'deliveryAddress': deliveryType == "delivery"
          ? address.text
          : "PICKUP",
      'itemDescription': widget.report['itemDescription'],
      'deliveryType': deliveryType,
      'idImageUrl': "", // 🔥 for now empty (can upgrade later)
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Request Sent ✅")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Delivery Request")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ITEM INFO
            Card(
              child: ListTile(
                title: Text(widget.report['itemDescription']),
                subtitle: Text("Status: Approved"),
              ),
            ),

            const SizedBox(height: 20),

            // DELIVERY TYPE
            Row(
              children: [
                Expanded(
                  child: RadioListTile(
                    title: const Text("Delivery"),
                    value: "delivery",
                    groupValue: deliveryType,
                    onChanged: (v) => setState(() => deliveryType = v!),
                  ),
                ),
                Expanded(
                  child: RadioListTile(
                    title: const Text("Pick-up"),
                    value: "pickup",
                    groupValue: deliveryType,
                    onChanged: (v) => setState(() => deliveryType = v!),
                  ),
                ),
              ],
            ),

            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: "Full Name"),
            ),

            TextField(
              controller: contact,
              decoration: const InputDecoration(labelText: "Contact Number"),
            ),

            if (deliveryType == "delivery")
              TextField(
                controller: address,
                decoration: const InputDecoration(labelText: "Address"),
              ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isLoading ? null : submit,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Submit Request"),
            )
          ],
        ),
      ),
    );
  }
}