import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bmi_calculator/data/model/bmi.dart';
import 'package:bmi_calculator/utility/bmi_util.dart';
import 'package:bmi_calculator/view/dashboard/bmi_provider.dart';
import 'package:bmi_calculator/view/home/age_card_view.dart';
import 'package:bmi_calculator/view/home/calculate_button_view.dart';
import 'package:bmi_calculator/view/home/gender_card_view.dart';
import 'package:bmi_calculator/view/home/height_card_view.dart';
import 'package:bmi_calculator/view/home/weight_card_view.dart';
import 'package:bmi_calculator/view/result/result_view.dart';
import 'package:bmi_calculator/view/common/size_transition.dart';
import 'package:bmi_calculator/services/ad_banner.dart';
import 'package:bmi_calculator/services/ad_interstitial.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final InterstitialAdManager _interstitialAdManager = InterstitialAdManager();

  bool _shown20EntriesAchievement = false;
  bool _shown7DaysConsecutiveAchievement = false;

  @override
  void initState() {
    super.initState();
    _interstitialAdManager.loadAd();
    _checkAchievements();
  }

  Future<void> _checkAchievements() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('bmi_history')
          .where('uid', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .get();

      final docs = querySnapshot.docs;

      if (docs.length >= 20 && !_shown20EntriesAchievement) {
        _shown20EntriesAchievement = true;
        _showAchievementDialog(
          title: 'Achievement Unlocked!',
          message: 'You have recorded 20 BMI entries. Keep it up!',
        );
      }

      if (!_shown7DaysConsecutiveAchievement) {
        if (_has7ConsecutiveDays(docs)) {
          _shown7DaysConsecutiveAchievement = true;
          _showAchievementDialog(
            title: 'Awesome!',
            message: 'You have recorded your BMI for 7 consecutive days!',
          );
        }
      }
    } catch (e) {
      // You can log the error here if needed
    }
  }

  bool _has7ConsecutiveDays(List<QueryDocumentSnapshot> docs) {
    if (docs.isEmpty) return false;

    final Set<String> dateSet = {};
    for (var doc in docs) {
      final data = doc.data()! as Map<String, dynamic>;
      final timestamp = (data['timestamp'] as Timestamp).toDate();
      final dateStr = DateTime(timestamp.year, timestamp.month, timestamp.day)
          .toIso8601String()
          .substring(0, 10);
      dateSet.add(dateStr);
    }

    final sortedDates = dateSet.toList()
      ..sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));

    int consecutiveCount = 1;
    for (int i = 1; i < sortedDates.length; i++) {
      final prevDate = DateTime.parse(sortedDates[i - 1]);
      final currDate = DateTime.parse(sortedDates[i]);

      if (currDate.difference(prevDate).inDays == 1) {
        consecutiveCount++;
        if (consecutiveCount >= 7) return true;
      } else {
        consecutiveCount = 1;
      }
    }
    return false;
  }

  void _showAchievementDialog({required String title, required String message}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
    });
  }

  void _navigateToResult() {
    Bmi bmi = context.read<BmiProvider>().bmi;
    BmiUtil calc;

    if (bmi.height.isCm) {
      calc = BmiUtil(
        height: bmi.height.height,
        weight: bmi.weight.weight.toDouble(),
        isKg: bmi.weight.isKg,
      );
    } else {
      calc = BmiUtil(
        height: BmiUtil.feetInchToCM(bmi.height.feet, bmi.height.inch),
        weight: bmi.weight.weight.toDouble(),
        isKg: bmi.weight.isKg,
      );
    }

    Navigator.push(
      context,
      SizeRoute(
        page: ResultView(
          bmiResult: calc.calculateBMI(),
          resultText: calc.getResult(),
          resultTextStyle: calc.resultTextStyle(calc.getResult()),
          interpretation: calc.getInterpretation(),
        ),
      ),
    ).then((_) async {
      // After returning from ResultView, re-check achievements
      await _checkAchievements();
      // Reload ad for next time
      _interstitialAdManager.loadAd();
    });
  }

  void _showInterstitialAd() {
    _interstitialAdManager.showAd(
      onAdClosed: () {
        _navigateToResult();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0.0, 10.0, 0.0, 74.0),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Expanded(child: AgeCardView()),
                        const SizedBox(width: 5),
                        Expanded(child: WeightCardView()),
                      ],
                    ),
                  ),
                  HeightCardView(),
                  GenderCardView(),
                ],
              ),
            ),
          ),

          const AdBanner(),

          CalculateButtonView(
            onTab: () {
              _showInterstitialAd();
            },
          ),
        ],
      ),
    );
  }
}
