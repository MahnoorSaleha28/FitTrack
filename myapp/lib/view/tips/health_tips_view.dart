import 'package:flutter/material.dart';

class HealthTipsView extends StatefulWidget {
  @override
  _HealthTipsViewState createState() => _HealthTipsViewState();
}

class _HealthTipsViewState extends State<HealthTipsView> {
  final Map<String, List<String>> categorizedTips = {
    'Nutrition': [
      "Stay hydrated by drinking 8 glasses of water daily.",
      "Avoid sugary drinks and junk food.",
      "Eat more vegetables and fruits.",
      "Include fiber-rich foods in your diet.",
    ],
    'Exercise': [
      "Exercise at least 30 minutes a day.",
      "Take short breaks during work to stretch.",
      "Maintain good posture when sitting.",
    ],
    'Sleep': [
      "Get 7-8 hours of sleep each night.",
      "Limit screen time before bedtime.",
    ],
    'Mental Health': [
      "Practice deep breathing or meditation.",
      "Take time for hobbies and relaxation.",
    ],
  };

  final Set<String> favoriteTips = {};

  String _makeTipKey(String category, int index) => '$category-$index';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Health Tips'),
        backgroundColor: Color(0xFF075009),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 80), // Added bottom padding here
        children: categorizedTips.entries.expand((entry) {
          final category = entry.key;
          final tips = entry.value;
          return [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ),
            ...tips.asMap().entries.map((tipEntry) {
              final index = tipEntry.key;
              final tip = tipEntry.value;
              final key = _makeTipKey(category, index);
              final isChecked = favoriteTips.contains(key);

              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: CheckboxListTile(
                  value: isChecked,
                  title: Text(tip),
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        favoriteTips.add(key);
                      } else {
                        favoriteTips.remove(key);
                      }
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              );
            }).toList(),
          ];
        }).toList(),
      ),
    );
  }
}