import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ReportsPage extends StatefulWidget {
  const ReportsPage({Key? key}) : super(key: key);

  @override
  _ReportsPageState createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  List<dynamic> dailySales = [];
  Map<String, dynamic> taxSummary = {};
  bool isLoading = true;

  final String baseUrl = "http://127.0.0.1:8000";

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    try {
      final salesResponse = await http.get(Uri.parse('$baseUrl/reports/daily_sales'));
      final taxResponse = await http.get(Uri.parse('$baseUrl/reports/tax_summary'));

      if (salesResponse.statusCode == 200 && taxResponse.statusCode == 200) {
        setState(() {
          dailySales = jsonDecode(salesResponse.body);
          taxSummary = jsonDecode(taxResponse.body);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load reports');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching reports: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Daily Sales",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...dailySales.map((sale) => Card(
                        child: ListTile(
                          title: Text(sale['product_name']),
                          subtitle: Text("Quantity: ${sale['quantity']}"),
                          trailing: Text("Total: \$${sale['total_price']}"),
                        ),
                      )),
                  const SizedBox(height: 20),
                  const Text(
                    "Tax Summary",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      title: const Text("Total Tax"),
                      trailing: Text("\$${taxSummary['total_tax'] ?? 0}"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
