//BMI result screen
import 'package:bmi_calculator/core/color_scheme.dart';
import 'package:bmi_calculator/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResultView extends StatelessWidget {
  final String bmiResult;
  final String resultText;
  final String interpretation;
  final TextStyle resultTextStyle;

  ResultView({
    required this.bmiResult,
    required this.resultText,
    required this.resultTextStyle,
    required this.interpretation,
  });

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveResultToFirebase() async {
    try {
      final user = _auth.currentUser;
      final uid = user?.uid ?? 'anonymous';

      await FirebaseFirestore.instance.collection('bmi_history').add({
        'uid': uid,
        'bmi': double.parse(bmiResult),
        'resultText': resultText,
        'interpretation': interpretation,
        'timestamp': Timestamp.now(),
      });
    } catch (e) {
      print('Error saving result to Firebase: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    saveResultToFirebase(); // Automatically save when screen builds

    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        title: Text('YOUR HEALTH STATUS'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              flex: 2,
              child: Card(
                color: Theme.of(context).cardTheme.color!,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 15.0,
                margin: EdgeInsets.all(15.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Flex(
                      direction: Axis.vertical,
                      children: <Widget>[
                        RichText(
                          text: TextSpan(
                            text: '',
                            style: TextStyle(fontSize: 24, color: Colors.black),
                            children: <TextSpan>[
                              TextSpan(
                                text: bmiResult.split(".")[0],
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.secondary,
                                  fontSize: 100.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: '.' + bmiResult.split(".")[1],
                                style: TextStyle(
                                  fontSize: 36.0,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Your BMI index',
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Color.fromRGBO(218, 218, 222, 1),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      resultText,
                      textAlign: TextAlign.center,
                      style: resultTextStyle,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        interpretation,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      verticalDirection: VerticalDirection.up,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: MaterialButton(
                            height: 50,
                            minWidth: 150,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            color: Color(0xFF075009),
                            child: Text(
                              "Re-Calculate".toUpperCase(),
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        MaterialButton(
                          height: 50,
                          minWidth: 150,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          color: Color(0xFF075009),
                          child: Text(
                            "BMI Chart".toUpperCase(),
                            style: TextStyle(color: Colors.white),
                          ),
                          onPressed: () {
                            bmiChartBottomSheet(context);
                          },
                        ),
                      ],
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

  void bmiChartBottomSheet(context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return Container(
          height: 350.0,
          margin: EdgeInsets.all(10),
          color: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: ListView(
              children: <Widget>[
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Colors.transparent),
                  title: Text('Weight Categories', style: listTrailing),
                  trailing: Text("Index", style: listTrailing),
                ),
                Divider(color: Colors.grey),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFFF1C6E7)),
                  title: Text('Very severely underweight', style: listTitle),
                  trailing: Text("<= 16", style: listTrailing),
                ),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFFE5B0EA)),
                  title: Text('Severely underweight', style: listTitle),
                  trailing: Text("16 - 16.9", style: listTrailing),
                ),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFFBD83CE)),
                  title: Text('Underweight', style: listTitle),
                  trailing: Text("17 - 18.4", style: listTrailing),
                ),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFF52DE97)),
                  title: Text('Healthy weight', style: listTitle),
                  trailing: Text("18.5 - 24.9", style: listTrailing),
                ),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFFF1BC31)),
                  title: Text('Overweight', style: listTitle),
                  trailing: Text("25 - 29.9", style: listTrailing),
                ),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFFE25822)),
                  title: Text('Obese class I', style: listTitle),
                  trailing: Text("30 - 34.9", style: listTrailing),
                ),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFFB22222)),
                  title: Text('Obese class II', style: listTitle),
                  trailing: Text("35 - 39.9", style: listTrailing),
                ),
                ListTile(
                  leading: Icon(FontAwesomeIcons.solidCircle, color: Color(0xFF7C0A02)),
                  title: Text('Obese class III', style: listTitle),
                  trailing: Text(">= 40", style: listTrailing),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
