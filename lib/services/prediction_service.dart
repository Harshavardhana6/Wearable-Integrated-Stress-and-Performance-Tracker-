import 'dart:convert';
import 'package:http/http.dart' as http;

class PredictionService {

  static Future<String> predictStress(
      double heartRate,
      double temperature,
      int activity,
      ) async {

    final url = Uri.parse("http://10.0.2.2:5000/predict");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "heart_rate": heartRate,
        "skin_temperature": temperature,
        "physical_activity": activity
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["stress_level"];
    } else {
      throw Exception("Failed to predict stress");
    }
  }
}