//Top part of the drawer
import 'package:flutter/material.dart';

class DrawerHeaderView extends StatelessWidget {
  const DrawerHeaderView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(20.0, 0.0, 0.0, 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(height: 20),
          Image(
            image: AssetImage("Assets/Images/icon.png"),
            filterQuality: FilterQuality.high,
            width: 90.0,
            height: 90.0,
          ),
          Text(
            "Body Mass Index Calculator",
            style: TextStyle(
              color: Colors.white,
              fontSize: 32.0,
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}
