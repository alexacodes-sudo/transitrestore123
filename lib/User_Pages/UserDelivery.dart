import 'package:flutter/material.dart';
import '../AppService.dart';


// ===================== SCREEN =====================
class DeliveryPage extends StatefulWidget {
  final Map<String, dynamic> userReport;
  final Map<String, dynamic> adminReport;

  const DeliveryPage({
    super.key,
    required this.userReport,
    required this.adminReport,
  });

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

// ===================== STATE =====================
class _DeliveryPageState extends State<DeliveryPage> {

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  bool _isSubmitting = false;

  // ===================== SUBMIT DELIVERY REQUEST =====================
  void submitRequest() async {
    if (_nameController.text.trim().isEmpty ||
        _contactController.text.trim().isEmpty ||
        _addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all required fields.")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    await DataService.submitDeliveryRequest({
      'userReportId': widget.userReport['id'],
      'userId': widget.userReport['userName'] ?? '',
      'recipientName': _nameController.text.trim(),
      'contactNumber': _contactController.text.trim(),
      'deliveryAddress': _addressController.text.trim(),
      'itemDescription': widget.adminReport['kind'] ?? '',
      'preferredTime': _timeController.text.trim(),
      'idPicture': '',
      'notes': _notesController.text.trim(),
      'status': 'pending',
    });

    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Delivery request submitted!")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== APP BAR =====================
      appBar: AppBar(
        title: const Text("Request Delivery"),
        backgroundColor: const Color(0xFF203A43),
        foregroundColor: Colors.white,
      ),

      // ===================== BODY =====================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ===================== MATCHED ITEM SUMMARY =====================
            Card(
              color: const Color(0xFF203A43),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Matched Item",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.adminReport['kind'] ?? "Item",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Color: ${widget.adminReport['color'] ?? '-'}  |  "
                          "Brand: ${widget.adminReport['brand'] ?? '-'}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ===================== FORM FIELDS =====================
            const Text("Recipient Name *",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: _inputDecoration("Enter full name"),
            ),

            const SizedBox(height: 16),

            const Text("Contact Number *",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration("Enter contact number"),
            ),

            const SizedBox(height: 16),

            const Text("Delivery Address *",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _addressController,
              decoration: _inputDecoration("Enter delivery address"),
            ),

            const SizedBox(height: 16),

            const Text("Preferred Time",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _timeController,
              decoration: _inputDecoration("e.g. 2:00 PM - 4:00 PM"),
            ),

            const SizedBox(height: 16),

            const Text("Notes", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: _inputDecoration("Any additional notes..."),
            ),

            const SizedBox(height: 30),

            // ===================== SUBMIT BUTTON =====================
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : submitRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF203A43),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Submit Delivery Request",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== INPUT DECORATION =====================
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }
}