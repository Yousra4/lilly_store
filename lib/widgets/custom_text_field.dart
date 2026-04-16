import 'package:flutter/material.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';

class CustomTextField extends StatefulWidget {

  final String? hint;
  final String? password;
  final String? initialValue;
  final IconData? icon;
  final Function(String?)? onClick;
  final TextInputType? textInputType;
  final bool enabled ;
  final bool noColor ;
  final double padding ;

  CustomTextField({required this.onClick, this.hint, this.password, this.icon, this.initialValue, this.textInputType, this.enabled = true, this.noColor = false, this.padding = 32.0});

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _passwordVisible =false;

  String? _errorMessage() {
    switch (widget.hint) {
      case 'Email':
        return 'Enter your email';
      case 'email_phone':
        return 'Enter your email or phone';
      case 'address':
        return 'address_empty';
      // case 'Mobile number':
      //   return 'Enter your mobile number';
      case 'Name':
        return 'Enter your name';
      case 'fname':
        return 'Enter first name';
      case 'lname':
        return 'Enter second name';
      case 'area':
        return 'area_empty';
      case 'Password':
        return 'Enter your password';
      case 'New password confirmation':
        return 'Enter your password confirmation';
      case 'New password':
        return 'Enter your new password';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.padding),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            // boxShadow: [
            //   BoxShadow(
            //     color: CustomColors.grey.withOpacity(0.4),
            //     offset: Offset(0,1),
            //     blurRadius: 2,
            //   )
            // ]
        ),
        child: TextFormField(
          validator: (value) {
            /// ignore: missing_return
            if (value!.isEmpty) return _errorMessage();
            if(widget.hint == 'email_phone'){
              String? pattern =
                  r'^01[0125]\d+$';
              RegExp regex = RegExp(pattern);
              String? pattern2 =
                  r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
              RegExp regex2 = new RegExp(pattern2);
              if (!regex.hasMatch(value) && !regex2.hasMatch(value)){
                return 'The value is not valid';
              } else if(regex.hasMatch(value)) {
                if(value.length != 11) return "The phone size must be 11 digits";
              }else {
                return null;
              }

            }
            if(widget.textInputType== TextInputType.phone){
              if(value.length != 11) return "The phone size must be 11 digits";

              String? pattern =
                  r'^01[0125]\d+$';
              RegExp regex = RegExp(pattern);
              if (!regex.hasMatch(value)){
                return 'The value is not valid';
              }

            }
            if(widget.textInputType== TextInputType.visiblePassword){
              if(widget.hint == 'New password confirmation'){
                if(value != widget.password){
                  return "Password confirmation is wrong";
                }
              }else if(widget.hint == 'Password'){
                if(widget.password !=null){
                if(value != widget.password){
                  return "Password is wrong";
                }}
              }
              if(value.length < 6)
                return "Password must be at least 6 characters";


            }
            if(widget.textInputType== TextInputType.name){
              if (isNumeric(value)) return 'Name is not valid';
              if(value.length < 3) return "Name size is short";
              // RegExp regex = RegExp(r"^\s*([\u0600-\u065F\u066A-\u06EF\u06FA-\u06FFa-zA-Z]{1,}([\.,] |[-']| ))+[\u0600-\u065F\u066A-\u06EF\u06FA-\u06FFa-zA-Z-_]+\.?\s*$");
              RegExp regex = RegExp(r'[!@#<>?":_`~;[\]\\|=+)(*&^%0-9-]');

              if (regex.hasMatch(value)) {
                return 'Name is not valid';
              } else {
                return null;
              }
            }
            if(widget.textInputType==TextInputType.emailAddress){
              String? pattern =
                  r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
              RegExp regex = new RegExp(pattern);
              if (!regex.hasMatch(value))
                return 'Email is not valid';
              else
                return null;
            }
            // if(widget.textInputType==TextInputType.number){
            //
            //   if(!isNumeric(value))
            //     return 'number_error';
            //   else if (int.parse(value)<50)
            //     return 'number_error';
            //   else
            //     return null;
            // }


          },
          style: TextStyle(color: widget.noColor?CustomColors.white:HexColor("#414141")),
          // textAlign: TextAlign.center,
          enabled: widget.enabled,
          onChanged: widget.onClick,
          obscureText: widget.hint == 'Password' ||widget.hint == 'password' || widget.hint == 'New password confirmation' || widget.hint == 'New password'
              ? true
              : false,

          // cursorColor: kMainColor,
          keyboardType: widget.textInputType != null? widget.textInputType:TextInputType.text,
          initialValue: widget.initialValue!=null?widget.initialValue:null,
          decoration: InputDecoration(
            hintText: widget.hint!=null?'${widget.hint!}':'',
            hintStyle: TextStyle(fontSize: 10,color: widget.noColor?CustomColors.white:CustomColors.offWhite),
            prefixIcon: widget.icon==null?null:Icon(widget.icon,color: HexColor("#23305e"),),
            prefixIconColor: HexColor("#23305e"),
            fillColor: widget.noColor?null:HexColor("#ffffff"),
            contentPadding: EdgeInsets.all(12),
            errorStyle: TextStyle(color: CustomColors.white,fontWeight: FontWeight.w300),
            filled: true,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: HexColor('#f7f7f7')),
              borderRadius: BorderRadius.circular(25),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: widget.noColor?CustomColors.white:CustomColors.offWhite),
              borderRadius: BorderRadius.circular(25),
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: HexColor('#f7f7f7')),
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
      ),
    );
  }
  bool isNumeric(String s) {
    if (s == null) {
      return false;
    }
    return double.tryParse(s) != null;
  }
}
