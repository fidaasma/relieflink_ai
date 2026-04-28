import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen>
    with TickerProviderStateMixin {
  final TextEditingController _descriptionController = TextEditingController();
  bool _isAnalyzing = false;
  Map<String, dynamic>? _aiResult;
  String selectedCategory = "Medical Emergency";
  late AnimationController _fadeController;
  late AnimationController _slideController;

  final List<String> categories = [
    "Medical Emergency",
    "Food Need",
    "Elderly Help",
    "Women/Child Safety",
    "Disaster"
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // ============ FALLBACK RESPONSE ============
  Map<String, dynamic> _getFallbackResponse() {
    return {
      "category": "Medical Emergency",
      "urgency": "Medium",
      "action": "Please verify situation manually and provide additional details if available.",
    };
  }

  // ============ AI ANALYSIS WITH RETRY LOGIC ============
  Future<void> _analyzeWithAI() async {
    final String userInput = _descriptionController.text.trim();

    if (userInput.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please describe the situation first"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _aiResult = null;
    });

    const apiKey = "AIzaSyBG9_CjOVaRUbI_y6CdUGl1XrJLJ8SYBow";
    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$apiKey",
    );

    final prompt = """You are an emergency classification AI.

STRICT RULES:
- Choose ONLY ONE category from the list
- Determine urgency level
- Provide brief, actionable response

CATEGORIES:
- Medical Emergency
- Food Need
- Elderly Help
- Women/Child Safety
- Disaster

URGENCY LEVELS:
- High (life-threatening, immediate danger)
- Medium (needs help soon, situation is urgent)
- Low (minor issue, not critical)

Return ONLY valid JSON with NO additional text:

{
  "category": "One of the categories above",
  "urgency": "High|Medium|Low",
  "action": "Brief recommended action (1-2 sentences)"
}

Analyze this emergency report:
$userInput""";

    http.Response? response;
    int maxRetries = 3;
    int attemptNumber = 0;

    // ============ RETRY LOOP ============
    while (attemptNumber < maxRetries) {
      attemptNumber++;
      print("🔄 API Attempt $attemptNumber/$maxRetries");

      try {
        response = await http
            .post(
              url,
              headers: {"Content-Type": "application/json"},
              body: jsonEncode({
                "contents": [
                  {
                    "parts": [
                      {"text": prompt}
                    ]
                  }
                ]
              }),
            )
            .timeout(const Duration(seconds: 15));

        // ============ SUCCESS ============
        if (response.statusCode == 200) {
          print("✅ API Response Successful (Attempt $attemptNumber)");
          break;
        }

        // ============ SERVER ERROR - RETRY ============
        if (response.statusCode == 503 || response.statusCode == 500) {
          print("⚠️ Server Error ${response.statusCode} - Retrying...");
          if (attemptNumber < maxRetries) {
            await Future.delayed(const Duration(seconds: 2));
          }
          continue;
        }

        // ============ OTHER ERRORS - DON'T RETRY ============
        print("❌ API Error: ${response.statusCode}");
        print("Response: ${response.body}");
        break;
      } catch (e) {
        print("⚠️ Network Error (Attempt $attemptNumber): $e");
        if (attemptNumber < maxRetries) {
          await Future.delayed(const Duration(seconds: 2));
        }
        continue;
      }
    }

    // ============ PARSE RESPONSE ============
    if (!mounted) return;

    if (response == null || response!.statusCode != 200) {
      print("❌ API Failed After $maxRetries Attempts - Using Fallback");
      setState(() {
        _aiResult = _getFallbackResponse();
        _isAnalyzing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("AI temporarily unavailable, using fallback analysis"),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );

      _fadeController.forward(from: 0.0);
      return;
    }

    try {
      final data = jsonDecode(response!.body);
      final rawText =
          data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"] ?? "";

      print("📝 Raw AI Response: $rawText");

      // ============ EXTRACT JSON FROM RESPONSE ============
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(rawText);

      Map<String, dynamic> parsed;

      if (jsonMatch != null) {
        try {
          parsed = jsonDecode(jsonMatch.group(0)!);
          print("✅ JSON Parsed Successfully");
        } catch (e) {
          print("❌ JSON Parse Error: $e");
          parsed = _getFallbackResponse();
        }
      } else {
        print("❌ No JSON Found in Response - Using Fallback");
        parsed = _getFallbackResponse();
      }

      // ============ VALIDATE AND SET RESULT ============
      final category = parsed["category"] ?? _getFallbackResponse()["category"];
      final urgency = parsed["urgency"] ?? _getFallbackResponse()["urgency"];
      final action = parsed["action"] ?? _getFallbackResponse()["action"];

      setState(() {
        _aiResult = {
          "category": category,
          "urgency": urgency,
          "action": action,
        };

        if (categories.contains(category)) {
          selectedCategory = category;
        }

        print("✅ Final Result: $_aiResult");
      });

      _fadeController.forward(from: 0.0);
    } catch (e) {
      print("❌ Exception During Parsing: $e");
      setState(() {
        _aiResult = _getFallbackResponse();
      });
      _fadeController.forward(from: 0.0);
    }

    setState(() {
      _isAnalyzing = false;
    });
  }

  // ============ FIREBASE SUBMIT ============
  Future<void> _submitReport() async {
    if (_aiResult == null) return;

    try {
      await FirebaseFirestore.instance.collection('reports').add({
        'description': _descriptionController.text.trim(),
        'category': _aiResult!['category'],
        'urgency': _aiResult!['urgency'],
        'action': _aiResult!['action'],
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Report Submitted Successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============ GET URGENCY COLOR ============
  Color _getUrgencyColor(String urgency) {
    final lower = urgency.toLowerCase();
    if (lower.contains("high")) return Colors.red;
    if (lower.contains("medium")) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFBFC),
      body: Stack(
        children: [
          // ============ GRADIENT BACKGROUND ============
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFAFBFC),
                  Color(0xFFF5F7FA),
                  Color(0xFFEFF2F7),
                ],
              ),
            ),
          ),

          // ============ SUBTLE ACCENT ============
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.redAccent.withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ============ MAIN CONTENT ============
          CustomScrollView(
            slivers: [
              // ============ APP BAR ============
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                floating: true,
                snap: true,
                leading: ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _slideController,
                      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.black, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                title: ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _slideController,
                      curve: const Interval(0.1, 0.6, curve: Curves.easeOut),
                    ),
                  ),
                  child: const Text(
                    "Emergency Report",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                ),
                centerTitle: true,
              ),

              // ============ BODY ============
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // ============ DESCRIPTION SECTION ============
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.2),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _slideController,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Describe Your Situation",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1A1C1E),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _descriptionController,
                                maxLines: 5,
                                style: const TextStyle(fontSize: 15),
                                decoration: InputDecoration(
                                  hintText:
                                      "E.g., Person collapsed near the gate, not responding...",
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 14,
                                  ),
                                  contentPadding: const EdgeInsets.all(20),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // ============ CATEGORY DROPDOWN ============
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.2),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _slideController,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Incident Category",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Colors.blueGrey,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 15,
                                  ),
                                ],
                              ),
                              child: DropdownButtonFormField<String>(
                                value: selectedCategory,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.crisis_alert,
                                      color: Colors.redAccent),
                                  border: InputBorder.none,
                                  contentPadding:
                                      const EdgeInsets.symmetric(horizontal: 16),
                                ),
                                items: categories
                                    .map((c) =>
                                        DropdownMenuItem(value: c, child: Text(c)))
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => selectedCategory = val!),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      // ============ AI ANALYZE BUTTON ============
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _slideController,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: InkWell(
                          onTap: _isAnalyzing ? null : _analyzeWithAI,
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1A1C1E), Color(0xFF2D2E30)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (!_isAnalyzing)
                                  const Icon(Icons.auto_awesome,
                                      color: Colors.amber, size: 20)
                                else
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  ),
                                const SizedBox(width: 12),
                                Text(
                                  _isAnalyzing
                                      ? "Analyzing with AI..."
                                      : "Analyze with AI Intelligence",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // ============ RESULT CARD ============
                      if (_aiResult != null) ...[
                        const SizedBox(height: 40),
                        FadeTransition(
                          opacity: _fadeController,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.2),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: _fadeController,
                                curve: Curves.easeOut,
                              ),
                            ),
                            child: _buildResultCard(),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ============ SUBMIT BUTTON ============
                        InkWell(
                          onTap: _submitReport,
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFEF5350),
                                  Color(0xFFC62828)
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.redAccent.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Text(
                              "CONFIRM & SUBMIT ALERT",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ]
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============ RESULT CARD WIDGET ============
  Widget _buildResultCard() {
    final urgency = _aiResult!['urgency'];
    final urgencyColor = _getUrgencyColor(urgency);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: urgencyColor.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: urgencyColor.withOpacity(0.1),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ============ HEADER ============
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "AI ANALYSIS",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.grey.shade600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _aiResult!['category'],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1A1C1E),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: urgencyColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: urgencyColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  urgency.toUpperCase(),
                  style: TextStyle(
                    color: urgencyColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ============ ACTION ============
          Text(
            "RECOMMENDED ACTION",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Colors.grey.shade600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _aiResult!['action'],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1C1E),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}