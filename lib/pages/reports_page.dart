import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  Map<String, dynamic>? dailySales;
  Map<String, dynamic>? taxSummary;

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    try {
      final salesResponse = await http.get(Uri.parse("http://127.0.0.1:8000/reports/daily_sales"));
      final taxResponse = await http.get(Uri.parse("http://127.0.0.1:8000/reports/tax_summary"));

      if (salesResponse.statusCode == 200 && taxResponse.statusCode == 200) {
        setState(() {
          dailySales = jsonDecode(salesResponse.body);
          taxSummary = jsonDecode(taxResponse.body);
        });
      }
    } catch (e) {
      debugPrint("Error fetching reports: $e");
    }
  }

  Widget _buildReportCard(String title, String value, IconData icon, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              radius: 28,
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("?? Sales & Tax Reports", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade600,
      ),
      body: RefreshIndicator(
        onRefresh: fetchReports,
        child: dailySales == null || taxSummary == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildReportCard("Total Sales", "K${dailySales!['total_sales']}", Icons.shopping_cart, Colors.blue),
                  _buildReportCard("Transactions", "${dailySales!['transaction_count']}", Icons.receipt_long, Colors.orange),
                  _buildReportCard("Tax Collected", "K${taxSummary!['total_tax']}", Icons.attach_money, Colors.green),
                  const SizedBox(height: 20),
                  Text("Reports generated on ${DateTime.now().toLocal().toString().split(' ')[0]}",
                      style: TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
                ],
              ),
      ),
    );
  }
}
