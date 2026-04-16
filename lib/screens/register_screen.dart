import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/providers/model_hud.dart';
import 'package:lili_store/screens/dimention_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/constants.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:lili_store/widgets/text_field_nohint.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  ServiceController serviceController = ServiceController();
  final GlobalKey<FormState> _globalKey = GlobalKey<FormState>();
  String name='';
  String email='';
  String phone='';
  String password='';
  String passwordConfirmation='';
  String dimension='Bust';
  String shape='Rectangle';
  final List<String> values_social = [
    "social",
    "social@gmail.com",
    "mobile",
    "password",
  ];
  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: CustomColors.MainColor,
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          image:  new DecorationImage(
            image: new AssetImage('assets/images/basic_perple.png'),
                       fit: BoxFit.cover
          ),
        ),
        child: ModalProgressHUD(
          inAsyncCall: Provider.of<ModelHud>(context).isLoading,
          progressIndicator:  SpinKitDoubleBounce(
            color: CustomColors.MainColor,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _globalKey,
              child: Container(
                padding: EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical:50.0,horizontal: 0),
                      child: GestureDetector(
                          onTap: (){
                            Navigator.pop(context);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomBack(),
                              Center(child: Text('WELCOME',style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600,color: CustomColors.white),)),
                              SizedBox(width: 90,),
                            ],
                          ) ),
                    ),
                    SizedBox(height: height*.01,),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical:2.0,horizontal: 24),
                                child: Text('Name',style: lableStyle,),
                              ),
                              TextFieldNohint(
                                hint: "Name",
                                textInputType: TextInputType.name,
                                onClick: (String? val) {
                                  name = val!;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12,),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 24),
                      child: Text('Email',style: lableStyle,),
                    ),
                    TextFieldNohint(
                      hint: "Email",
                      textInputType: TextInputType.emailAddress,
                      onClick: (String? val) {
                        email = val!;
                      },
                    ),
                    SizedBox(height: 12,),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 24),
                      child: Text('Mobile number',style: lableStyle,),
                    ),
                    TextFieldNohint(
                      hint: "Mobile number",
                      textInputType: TextInputType.phone,
                      onClick: (String? val) {
                        phone = val!;
                      },
                    ),
                    SizedBox(height: 12,),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 24),
                      child: Text('Password',style: lableStyle,),
                    ),
                    TextFieldNohint(
                      hint: "password",
                      textInputType: TextInputType.visiblePassword,
                      onClick: (String? val) {
                        setState(() {
                          password = val!;
                        });
                      },
                    ),
                    SizedBox(height: 12,),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 24),
                      child: Text('Password Confirmation',style: lableStyle,),
                    ),
                    TextFieldNohint(
                      hint: "password_confirmation",
                      password: password,
                      textInputType: TextInputType.visiblePassword,
                      onClick: (String? val) {
                        passwordConfirmation = val!;
                      },
                    ),
                    SizedBox(height: 32,),

                    Center(child: CustomButton(
                      color: CustomColors.SecondColor,
                        onPressed: (){
                          _validate(context);
                          // Navigator.push(context, MaterialPageRoute(builder: (context)=>dimention_screen()));
                        },
                        text: 'REGISTER')),
                    SizedBox(height: 50,),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _validate(BuildContext context) async {
    final modelHud = Provider.of<ModelHud>(context, listen: false);
    if (_globalKey.currentState!.validate()) {
      _globalKey.currentState!.save();

      modelHud.changingIsLoading(false);
      Navigator.push(context,PageRouteBuilder(

        pageBuilder: (c, a1, a2) => DimensionScreen(name: name,email: email,phone: phone,password: password,),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
            child: child,
          );
        },
        transitionDuration: Duration(milliseconds: 300),
      ));
    }
  }
}
