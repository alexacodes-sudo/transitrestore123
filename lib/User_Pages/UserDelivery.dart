import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DeliveryPage extends StatefulWidget {
  final Map<String, dynamic> report;

  const DeliveryPage({super.key, required this.report});

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {

  final itemController = TextEditingController();
  final name = TextEditingController();
  final contact = TextEditingController();
  final address = TextEditingController();

  String method = "delivery";
  bool isLoading = false;

  String? existingStatus;
  bool loadingStatus = true;

  @override
  void initState() {
    super.initState();
    itemController.text = widget.report['itemDescription'] ?? "";
    loadExistingRequest();
  }

  // 🔥 LOAD EXISTING REQUEST ONCE
  Future<void> loadExistingRequest() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    final query = await FirebaseFirestore.instance
        .collection('delivery_requests')
        .where('reportId', isEqualTo: widget.report['id'])
        .where('userId', isEqualTo: userId)
        .get();

    if (query.docs.isNotEmpty) {
      existingStatus = query.docs.first['status'];
    }

    setState(() {
      loadingStatus = false;
    });
  }

  // 🔥 SUBMIT REQUEST
  Future<void> submit() async {

    // ❌ BLOCK DUPLICATE
    if (existingStatus != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Already requested: $existingStatus")),
      );
      return;
    }

    // VALIDATION
    if (itemController.text.isEmpty ||
        name.text.isEmpty ||
        contact.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete all fields")),
      );
      return;
    }

    if (method == "delivery" && address.text.isEmpty) {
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
      'userId': FirebaseAuth.instance.currentUser!.uid,

      'itemDescription': itemController.text,
      'recipientName': name.text,
      'contactNumber': contact.text,
      'deliveryType': method,
      'deliveryAddress': method == "delivery" ? address.text : "PICKUP",

      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    setState(() {
      isLoading = false;
      existingStatus = 'pending'; // update UI instantly
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Request Sent ✅")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Delivery Request")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // 📦 ITEM
            TextField(
              controller: itemController,
              decoration: const InputDecoration(
                labelText: "Item Description",
              ),
            ),

            const SizedBox(height: 15),

            // 🚚 METHOD
            Column(
              children: [
                RadioListTile<String>(
                  value: "delivery",
                  groupValue: method,
                  onChanged: (value) {
                    setState(() {
                      method = value!;
                    });
                  },
                  title: const Text("Delivery"),
                ),
                RadioListTile<String>(
                  value: "pickup",
                  groupValue: method,
                  onChanged: (value) {
                    setState(() {
                      method = value!;
                    });
                  },
                  title: const Text("Pick-up"),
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

            if (method == "delivery")
              TextField(
                controller: address,
                decoration: const InputDecoration(labelText: "Address"),
              ),

            const SizedBox(height: 25),

            // 🔥 BUTTON LOGIC (FIXED)
            if (loadingStatus)
              const CircularProgressIndicator()
            else if (existingStatus != null)
              ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                ),
                child: Text(
                  existingStatus == 'pending'
                      ? "Request Pending"
                      : existingStatus == 'on_the_way'
                      ? "On The Way 🚚"
                      : existingStatus == 'delivered'
                      ? "Delivered ✅"
                      : existingStatus!,
                ),
              )
            else
              ElevatedButton(
                onPressed: isLoading ? null : submit,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Submit Request"),
              ),
          ],
        ),
      ),
    );
  }
}