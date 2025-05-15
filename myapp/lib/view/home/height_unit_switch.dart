import 'package:bmi_calculator/view/dashboard/bmi_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HeightUnitSwitch extends StatelessWidget {
  const HeightUnitSwitch({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return Selector<BmiProvider, bool>(
        selector: (p0, p1) => p1.bmi.height.isCm,
        shouldRebuild: (p, c) => p != c,
        builder: (context, data, _) {
          return Switch(
            value: !data,
            onChanged: (value) {
              context.read<BmiProvider>().changeHeightUnit(!value);
            },
            // inactiveTrackColor: Color.fromRGBO(209, 196, 233, 1),
            // inactiveThumbColor: Color(0xFF075009),
            // activeTrackColor: Color.fromRGBO(209, 196, 233, 1),
            // activeColor: Color(0xFF075009),
            inactiveTrackColor: Colors.grey.shade300,
            inactiveThumbColor: Color(0xFF075009),
            activeTrackColor: Colors.grey.shade300,
            activeColor: Color(0xFF075009),
            materialTapTargetSize: MaterialTapTargetSize.padded,
          );
        });
  }
}
