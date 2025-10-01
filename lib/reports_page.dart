import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReportsPage extends StatefulWidget {
  @override
  _ReportsPageState createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  List<dynamic> sales = [];
  double totalTax = 0.0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSales();
  }

  Future<void> fetchSales() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await http.get(Uri.parse('http://127.0.0.1:8000/reports/daily_sales'));
      final taxResponse = await http.get(Uri.parse('http://127.0.0.1:8000/reports/tax_summary'));
      if (response.statusCode == 200 && taxResponse.statusCode == 200) {
        setState(() {
          sales = jsonDecode(response.body);
          totalTax = jsonDecode(taxResponse.body)['total_tax'];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch data'))
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'))
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Reports"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchSales, // Refresh button
          )
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : sales.isEmpty
              ? Center(child: Text("No sales data found"))
              : ListView(
                  children: [
                    ...sales.map((s) => ListTile(
                          title: Text(s['product_name']),
                          subtitle: Text(
                              "Quantity: ${s['quantity']} | Total: \$${s['total_price']} | Tax: \$${s['tax_amount']}"),
                        )),
                    Divider(),
                    ListTile(
                      title: Text("Total Tax"),
                      subtitle: Text("\$${totalTax}"),
                    )
                  ],
                ),
    );
  }
}
