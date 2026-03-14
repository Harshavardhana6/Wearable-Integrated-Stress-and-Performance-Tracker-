import 'dart:math';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class StressScreen extends StatefulWidget {
  const StressScreen({super.key});

  @override
  State<StressScreen> createState() => _StressScreenState();
}

class _HistoryPoint {
  final String label;
  final double value;

  _HistoryPoint({required this.label, required this.value});
}

class _StressScreenState extends State<StressScreen> {

  List<double> _last10Minutes = [];

  double _currentAvg = 0.0;
  String _currentLevel = "Low";
  String _currentTip = "Waiting for sensor data...";

  double _heartRate = 0;
  double _temperature = 0;
  int _activity = 0;

  List<_HistoryPoint> _daily = [];
  List<_HistoryPoint> _weekly = [];
  List<_HistoryPoint> _monthly = [];

  String _historyRange = "Day";

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _generateFakeHistory();

    _timer = Timer.periodic(
      const Duration(seconds: 2),
          (_) => _fetchStressData(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ===============================
  // FETCH DATA FROM SERVER
  // ===============================

  Future<void> _fetchStressData() async {
    try {

      final url = Uri.parse("http://10.0.2.2:8000/stress");

      final response = await http.get(url);

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        final hr = (data["heart_rate"] as num).toDouble();
        final temp = (data["temperature"] as num).toDouble();
        final activity = (data["activity"] as num).toInt();
        final prob = (data["stress_prob"] as num).toDouble();

        if (_last10Minutes.length >= 10) {
          _last10Minutes.removeAt(0);
        }

        _last10Minutes.add(prob);

        setState(() {

          _heartRate = hr;
          _temperature = temp;
          _activity = activity;

          if (_currentLevel == "LOW") {
            _currentAvg = prob * 0.33;
          }
          else if (_currentLevel == "MEDIUM") {
            _currentAvg = 0.33 + (prob * 0.33);
          }
          else {
            _currentAvg = 0.66 + (prob * 0.34);
          }
          _currentLevel = data["stress_level"];   // <-- USE MODEL RESULT

          if (_currentLevel == "LOW") {
            _currentTip = "You seem relaxed. Keep following your routine.";
          } else if (_currentLevel == "MEDIUM") {
            _currentTip = "Take a short break or stretch.";
          } else {
            _currentTip = "High stress detected. Try deep breathing.";
          }

        });

      }

    } catch (e) {
      print("API ERROR: $e");
    }
  }

  // ===============================
  // STRESS LEVEL
  // ===============================

  (String, String) _levelAndTip(double avgStress) {

    if (avgStress < 0.3) {
      return (
      "Low",
      "You seem relaxed. Keep following your routine."
      );
    }

    if (avgStress < 0.7) {
      return (
      "Moderate",
      "Take a short break or stretch."
      );
    }

    return (
    "High",
    "High stress detected. Try deep breathing."
    );
  }

  Color _colorFromLevel(String level) {
    if (level == "LOW") return Colors.green;
    if (level == "MEDIUM") return Colors.orange;
    if (level == "HIGH") return Colors.red;
    return Colors.grey;
  }

  // ===============================
  // FAKE HISTORY FOR UI
  // ===============================

  void _generateFakeHistory() {

    _daily = List.generate(
      7,
          (i) => _HistoryPoint(
        label: "${i + 1}",
        value: Random().nextDouble(),
      ),
    );

    _weekly = List.generate(
      4,
          (i) => _HistoryPoint(
        label: "W${i + 1}",
        value: Random().nextDouble(),
      ),
    );

    _monthly = [
      _HistoryPoint(label: "Jan", value: Random().nextDouble()),
      _HistoryPoint(label: "Feb", value: Random().nextDouble()),
      _HistoryPoint(label: "Mar", value: Random().nextDouble()),
    ];
  }

  // ===============================
  // UI
  // ===============================

  @override
  Widget build(BuildContext context) {


    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        // STRESS CARD

        Container(
          padding: const EdgeInsets.all(16),
          //padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _colorFromLevel(_currentLevel).withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [

              const Icon(Icons.self_improvement, size: 32),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      _currentLevel,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _colorFromLevel(_currentLevel),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      _currentTip,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // SENSOR DATA

        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Live Sensor Data",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Text("Heart Rate : ${_heartRate.toStringAsFixed(1)} BPM"),
                Text("Temperature : ${_temperature.toStringAsFixed(1)} °C"),
                Text("Activity Level : $_activity"),

              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // LAST 10 READINGS GRAPH

        const Text(
          "Last 10 readings",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        SizedBox(
          height: 120,
          child: _last10Minutes.isEmpty
              ? const Center(child: Text("Waiting for data..."))
              : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(
              _last10Minutes.length,
                  (index) {

                final v = _last10Minutes[index];
                final h = v * 100;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      height: max(4, h),
                      decoration: BoxDecoration(
                        color: _colorFromLevel(_currentLevel),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

      ],
    );
  }
}