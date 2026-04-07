import 'package:flutter/material.dart';
import '../AppService.dart';


// ===================== SCREEN =====================
class AdminDeliveryPage extends StatefulWidget {
  const AdminDeliveryPage({super.key});

  @override
  State<AdminDeliveryPage> createState() => _AdminDeliveryPageState();
}

// ===================== STATE =====================
class _AdminDeliveryPageState extends State<AdminDeliveryPage> {

  // ===================== DATA STORAGE =====================
  List<Map<String, dynamic>> requests = [];

  // ===================== LOADING STATE =====================
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // ===================== LOAD INITIAL DATA =====================
    loadRequests();
  }

  // ===================== LOAD DELIVERY REQUESTS =====================
  void loadRequests() async {

    // SET LOADING TRUE
    setState(() => isLoading = true);

    // FETCH DATA FROM DATABASE
    requests = await DataService.getAllDeliveries();

    // SET LOADING FALSE
    setState(() => isLoading = false);
  }

  // ===================== APPROVE DELIVERY =====================
  void approve(int id) async {

    // UPDATE STATUS IN DATABASE
    await DataService.approveDelivery(id);

    // RELOAD DATA
    loadRequests();

    // SHOW SUCCESS MESSAGE
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Delivery approved")));
  }

  // ===================== CANCEL DELIVERY =====================
  void cancel(int id) async {

    // UPDATE STATUS IN DATABASE
    await DataService.cancelDelivery(id);

    // RELOAD DATA
    loadRequests();

    // SHOW MESSAGE
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Delivery canceled")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== APP BAR =====================
      appBar: AppBar(
        title: const Text("Delivery Requests"),
      ),

      // ===================== MAIN BODY =====================
      body: isLoading

      // ===================== LOADING STATE =====================
          ? const Center(child: CircularProgressIndicator())

      // ===================== EMPTY STATE =====================
          : requests.isEmpty
          ? const Center(child: Text("No delivery requests."))

      // ===================== LIST VIEW =====================
          : ListView.builder(
        itemCount: requests.length,

        itemBuilder: (context, index) {

          // GET CURRENT REQUEST
          final r = requests[index];

          return Card(

            // ===================== REQUEST CARD =====================
            child: ListTile(

              // RECIPIENT NAME
              title: Text(r['recipientName'] ?? "No Name"),

              // ITEM + STATUS INFO
              subtitle: Text(
                  "Item: ${r['itemDescription'] ?? "-"}\n"
                      "Status: ${r['status'] ?? "Pending"}"),

              // ===================== ACTION BUTTONS =====================
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // APPROVE BUTTON
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    onPressed: () => approve(r['id']),
                  ),

                  // CANCEL BUTTON
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => cancel(r['id']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}