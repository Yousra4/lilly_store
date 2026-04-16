
import 'package:flutter/material.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final Color? color;
  final VoidCallback? onPressed;

  CustomButton({required this.text, this.color, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: GestureDetector(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(2.0),
          child: Container(
            height: MediaQuery.of(context).size.width/8,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(vertical: 12),
            width: MediaQuery.of(context).size.width*0.9,
            decoration: color!=null?BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: color,
                border: Border.all(color: CustomColors.white)
                // gradient: LinearGradient(colors: [color==true?Color(0xFF30B5F2):Color(0xFF1AD6A1), color==true?Colors.blueGrey:Colors.cyan]),
            ):BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: CustomColors.MainColor,
                border: Border.all(color: CustomColors.white)
            // gradient: LinearGradient(colors: [Color(0xFF9A1F19),Color(0xFF30B5F2),]),
            ),
            child: Text(
              text,
              style: TextStyle(
                  color: color!=null&&color != CustomColors.black?CustomColors.white:Colors.white , fontWeight: FontWeight.w400,fontSize: 16
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomBack extends StatelessWidget {
  const CustomBack({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Container(
        alignment: Alignment.center,
        height: 50 ,
        width: 50 ,
        decoration: BoxDecoration(
          // image: DecorationImage(
          //   image: AssetImage('assets/icon_images/back_button.png',),
          //   fit: BoxFit.fill
          // ),
        ),
        child: Image.asset('assets/icons/back_lili.png'),
      )
    );
  }
}
