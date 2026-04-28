import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VolunteerTaskList extends StatelessWidget {
  const VolunteerTaskList({super.key});

  // Helper for Urgency Colors
  Color _getUrgencyColor(String urgency) {
    if (urgency.toLowerCase().contains("high")) return Colors.red;
    if (urgency.toLowerCase().contains("medium")) return Colors.orange;
    return Colors.green;
  }

  // --- FIRESTORE UPDATE LOGIC ---
 Future<void> _completeTask(String docId) async {
  try {
    await FirebaseFirestore.instance.collection('reports').doc(docId).update({
      'status': 'completed',
    });
    print("Task marked as completed!");
  } catch (e) {
    print("Error completing task: $e");
  }
}
Future<void> _acceptTask(String docId) async {
  try {
    await FirebaseFirestore.instance.collection('reports').doc(docId).update({
      'status': 'active',
      'assignedTo': 'Volunteer_User_1',
    });
    print("Task Accepted!");
  } catch (e) {
    print("Error accepting task: $e");
  }
}
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('reports')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final docs = snapshot.data!.docs;

        if (docs.isEmpty) return const Center(child: Text("No tasks available."));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(), // Use this if inside a ScrollView
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var data = docs[index].data() as Map<String, dynamic>;
            String docId = docs[index].id;
            String status = data['status'] ?? 'pending';

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
              color: Colors.white,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          data['category'] ?? "General",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        // Urgency Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getUrgencyColor(data['urgency'] ?? "").withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            data['urgency'] ?? "Low",
                            style: TextStyle(
                              color: _getUrgencyColor(data['urgency'] ?? ""),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(data['description'] ?? "", style: const TextStyle(color: Colors.black87)),
                    const Divider(height: 30),
                    
                    // --- STATUS / BUTTON SECTION ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Status Label
                        Text(
                          status == "active" ? "✅ Assigned" : "⏳ Pending",
                          style: TextStyle(
                            color: status == "active" ? Colors.blue : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        
                        // Only show button if pending
                        if (status == "pending")
  ElevatedButton(
    onPressed: () => _acceptTask(docId),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
    ),
    child: const Text("ACCEPT"),
  )
else if (status == "active")
  ElevatedButton(
    onPressed: () => _completeTask(docId),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.orange,
      foregroundColor: Colors.white,
    ),
    child: const Text("MARK COMPLETE"),
  )
else
  const Text(
    "✅ Completed",
    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
  ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}