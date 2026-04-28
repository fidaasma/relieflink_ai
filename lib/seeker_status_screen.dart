import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SeekerStatusScreen extends StatelessWidget {
  const SeekerStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Request Status", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Fetches the single latest report from this user
        stream: FirebaseFirestore.instance
            .collection('reports')
            .orderBy('timestamp', descending: true)
            .limit(1)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No active requests found."));
          }

          var data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
          String status = data['status'] ?? 'pending';
          String category = data['category'] ?? 'Emergency';

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStatusCard(status, category),
                  const SizedBox(height: 30),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text("Back to Home"),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(String status, String category) {
    IconData icon;
    String title;
    String subtitle;
    Color themeColor;

    if (status == "active") {
icon = Icons.emergency;
      title = "Help is on the way";
      subtitle = "A volunteer has accepted your $category request and is heading to your location.";
      themeColor = Colors.blue;
    } else if (status == "completed") {
      icon = Icons.check_circle_rounded;
      title = "Help Completed";
      subtitle = "Your emergency request has been marked as resolved.";
      themeColor = Colors.green;
    } else {
      icon = Icons.hourglass_top_rounded;
      title = "Request Sent";
      subtitle = "We have received your report. AI is matching you with the nearest available volunteer.";
      themeColor = Colors.orange;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
        border: Border.all(color: themeColor.withOpacity(0.2), width: 2),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: themeColor.withOpacity(0.1),
            child: Icon(icon, size: 40, color: themeColor),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: status == "pending" ? 0.3 : (status == "active" ? 0.7 : 1.0),
            backgroundColor: themeColor.withOpacity(0.1),
            color: themeColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }
}