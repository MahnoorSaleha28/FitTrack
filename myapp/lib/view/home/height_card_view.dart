import 'package:bmi_calculator/core/color_scheme.dart';
import 'package:bmi_calculator/core/constants.dart';
import 'package:bmi_calculator/view/dashboard/bmi_provider.dart';
import 'package:bmi_calculator/view/home/height_unit_switch.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HeightCardView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(6.0, 5.0, 6.0, 0.0),
      child: Card(
        elevation: 2.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                margin: EdgeInsets.fromLTRB(200.0, 10.0, 0.0, 0.0),
                height: 30.0,
                padding: EdgeInsets.symmetric(horizontal: 10.0),
                decoration: BoxDecoration(
                  color: Color.fromRGBO(237, 231, 246, 1),
                  borderRadius: BorderRadius.circular(40.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    Text(
                      'cm',
                      style: TextStyle(
                          fontSize: 12.0,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w900,
                          color: Colors.grey.shade700),
                    ),
                    HeightUnitSwitch(),
                    Text(
                      'ft',
                      style: TextStyle(
                          fontSize: 12.0,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w900,
                          color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              HeightView(),
            ],
          ),
        ),
      ),
    );
  }
}

class HeightView extends StatelessWidget {
  const HeightView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isCm = context.select((BmiProvider p) => p.bmi.height.isCm);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 600),
      child: isCm
          ? Padding(
        key: ValueKey('cm'),
        padding: EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0),
        child: Column(
          children: <Widget>[
            Text(
              'Height',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.accentColor,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Selector<BmiProvider, int>(
                  selector: (_, provider) => provider.bmi.height.height,
                  shouldRebuild: (prev, next) => prev != next,
                  builder: (context, value, _) {
                    return Text(
                      value.toString(),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall!
                          .copyWith(fontSize: 50),
                    );
                  },
                ),
                Text('cm', style: kLabelTextStyle),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.grey.shade300,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: Color(0xFF075009),
                overlayColor: Color(0x29EB1555),
                thumbShape:
                RoundSliderThumbShape(enabledThumbRadius: 15.0),
                overlayShape:
                RoundSliderOverlayShape(overlayRadius: 30.0),
              ),
              child: Selector<BmiProvider, int>(
                selector: (_, provider) => provider.bmi.height.height,
                shouldRebuild: (prev, next) => prev != next,
                builder: (context, value, _) {
                  return Slider(
                    value: value.toDouble(),
                    min: 120,
                    max: 220,
                    onChanged: (double newValue) {
                      context
                          .read<BmiProvider>()
                          .changeHeightValue(newValue.toInt());
                    },
                  );
                },
              ),
            ),
          ],
        ),
      )
          : Padding(
        key: ValueKey('ft_in'),
        padding: EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 10.0),
        child: Column(
          children: <Widget>[
            Text(
              'Height\n',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.accentColor,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _buildDropdownBox<int>(
                  context: context,
                  selector: (_, p) => p.bmi.height.feet,
                  onChanged: (value) =>
                      context.read<BmiProvider>().changeHeightFeet(value),
                  values: List.generate(10, (index) => index + 1),
                  unit: '',
                ),
                _buildDropdownBox<int>(
                  context: context,
                  selector: (_, p) => p.bmi.height.inch,
                  onChanged: (value) =>
                      context.read<BmiProvider>().changeHeightInch(value),
                  values: List.generate(13, (index) => index),
                  unit: '"',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownBox<T>({
    required BuildContext context,
    required T Function(BuildContext, BmiProvider) selector,
    required void Function(T?) onChanged,
    required List<T> values,
    required String unit,
  }) {
    return Container(
      height: 90.0,
      padding: EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.buttonColor,
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Selector<BmiProvider, T>(
        selector: selector,
        shouldRebuild: (prev, next) => prev != next,
        builder: (context, value, _) {
          return DropdownButton<T>(
            isDense: true,
            value: value,
            icon: Icon(Icons.arrow_downward, color: Colors.grey),
            iconSize: 24,
            elevation: 16,
            style: TextStyle(
              fontSize: 40.0,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.accentColor,
            ),
            underline: Container(color: Colors.transparent),
            onChanged: onChanged,
            items: values.map<DropdownMenuItem<T>>((T val) {
              return DropdownMenuItem<T>(
                value: val,
                child: Text('$val$unit', style: TextStyle(fontSize: 40.0)),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
