import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("COMMAND CENTER", 
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No reports yet"));
          }

          final docs = snapshot.data!.docs;
          
          // Logic for Summary Section
          int highCount = docs.where((d) => d['urgency'] == 'High').length;
          int mediumCount = docs.where((d) => d['urgency'] == 'Medium').length;
          int lowCount = docs.where((d) => d['urgency'] == 'Low').length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. SUMMARY SECTION
                _buildSummaryHeader(highCount, mediumCount, lowCount, docs.length),
                
                const SizedBox(height: 24),

                // 2. HIGH PRIORITY SECTION
                if (highCount > 0) ...[
                  _buildSectionTitle("🚨 High Priority", Colors.redAccent),
                  ...docs.where((d) => d['urgency'] == 'High').map((d) => _buildReportCard(d)),
                  const SizedBox(height: 20),
                ],

                // 3. MEDIUM PRIORITY SECTION
                if (mediumCount > 0) ...[
                  _buildSectionTitle("⚠️ Medium Priority", Colors.orange),
                  ...docs.where((d) => d['urgency'] == 'Medium').map((d) => _buildReportCard(d)),
                  const SizedBox(height: 20),
                ],

                // 4. LOW PRIORITY SECTION
                if (lowCount > 0) ...[
                  _buildSectionTitle("✅ Low Priority", Colors.green),
                  ...docs.where((d) => d['urgency'] == 'Low').map((d) => _buildReportCard(d)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryHeader(int high, int med, int low, int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Text("SYSTEM OVERVIEW", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600])),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem("HIGH", high, Colors.redAccent),
              _buildStatItem("MED", med, Colors.orange),
              _buildStatItem("LOW", low, Colors.green),
              _buildStatItem("TOTAL", total, Colors.blueGrey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int val, Color color) {
    return Column(
      children: [
        Text(val.toString(), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _buildReportCard(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String urgency = data['urgency'] ?? 'Low';
    
    Color borderCol = urgency == 'High' ? Colors.redAccent : (urgency == 'Medium' ? Colors.orange : Colors.green);
    
    String time = "Just now";
    if (data['timestamp'] != null) {
      DateTime dt = (data['timestamp'] as Timestamp).toDate();
      time = DateFormat('h:mm a, MMM d').format(dt);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left urgency border
            Container(width: 6, decoration: BoxDecoration(color: borderCol, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(data['category']?.toUpperCase() ?? "UNKNOWN", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.blueGrey)),
                        Text(time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(data['description'] ?? "No description provided", style: const TextStyle(fontSize: 15, height: 1.3, color: Color(0xFF1A1C1E))),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
                      child: Row(
                        children: [
                          Icon(Icons.bolt, size: 16, color: borderCol),
                          const SizedBox(width: 8),
                          Expanded(child: Text("ACTION: ${data['action'] ?? 'N/A'}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}