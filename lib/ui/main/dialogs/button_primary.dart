import 'package:face_punch/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ButtonPrimary extends StatelessWidget{
  final String text;
  final bool isEnabled;
  final VoidCallback buttonAction;
  IconData? iconData;
  Color? buttonColor;

  ButtonPrimary(this.isEnabled, this.text, this.buttonAction, {this.iconData, this.buttonColor});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: buttonAction,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        decoration: BoxDecoration(
          color: isEnabled ? buttonColor ?? primaryAppColor : Colors.grey.shade400,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
          if(iconData!=null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Icon(iconData, color: Colors.white),
            ),
          Text(text, style: GoogleFonts.quicksand(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 18),)],),
      ),
    );
  }

}