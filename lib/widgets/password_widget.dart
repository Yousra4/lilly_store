import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/models/profile_model.dart';
import 'package:lili_store/providers/model_hud.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/bottom_navigation_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/constants.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/DimensionDialog.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/custom_text_field.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:lili_store/widgets/text_field_nohint.dart';
import 'package:lili_store/widgets/tutorials_popup.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:panara_dialogs/panara_dialogs.dart';
import 'package:provider/provider.dart';

class PasswordUpdate extends StatefulWidget {
  const PasswordUpdate({Key? key,}) : super(key: key);
  @override
  _PasswordUpdateState createState() => _PasswordUpdateState();
}

class _PasswordUpdateState extends State<PasswordUpdate> {
  ServiceController serviceController = ServiceController();
  GlobalKey<FormState> _globalKey = GlobalKey<FormState>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  String key='';
  String name='';
  String email='';
  String phone='';
  String? passwordValue;
  String oldPassword='';
  String password='';
  String passwordConfirmation='';
  double dShoulder = 0.0;
  double dBust = 0.0;
  double dWaist = 0.0;
  double dHips = 0.0;
  String? size;
  String? shape;
  bool _loading = true;
  String dimension='';

  bool dimensionChoice= false;
  bool shapeChoice= false;

  List<String> dimensionList = ["Bust","Waist","Hips","High Hips"];
  List<String> shapeList = ["Rectangle","Pear","Inverted Triangle","Hourglass","Apple"];

  TextEditingController controller1 = TextEditingController();
  TextEditingController controller2 = TextEditingController();
  TextEditingController controller3 = TextEditingController();
  TextEditingController controller4 = TextEditingController();


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
  }

  loadData()async{
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    key = userProvider.user!.key!;
    name = userProvider.user!.name!;
    email = userProvider.user!.email!;
    phone = userProvider.user!.phone!;
    passwordValue = userProvider.user!.password;
    dShoulder = userProvider.user!.d_shoulder!;
    dBust = userProvider.user!.d_bust!;
    dWaist = userProvider.user!.d_waist!;
    dHips = userProvider.user!.d_hips!;

    shape = userProvider.user!.shape;
    size = userProvider.user!.size;

    if(dShoulder!=0){
      controller1.text = dShoulder.toString();
    }
    if(dBust!=0){
      controller1.text = dBust.toString();
    }
    if(dWaist!=0){
      controller1.text = dWaist.toString();
    }
    if(dHips!=0){
      controller1.text = dHips.toString();
    }
    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: CustomColors.black.withOpacity(0.2),
      body: Container(
        color: CustomColors.black.withOpacity(0.2),

        child: Column(
          children: [
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.1),))),
            Container(
              color: CustomColors.black.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Form(
                  key: _globalKey,
                  child: Container(
                    padding: const EdgeInsets.all(8.0),

                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: CustomColors.MainColor,
                        // image: DecorationImage(
                        //     image: AssetImage('assets/images/patern_lili.png'),
                        //     fit: BoxFit.cover
                        // ),
                        boxShadow: [
                          BoxShadow(
                              blurRadius: 2,
                              offset: Offset(0,1),
                              color: CustomColors.black.withOpacity(0.2)
                          ),
                        ]
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: (){
                                Navigator.pop(context);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Icons.close,color: CustomColors.white,),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                                height: 50,
                                width: 50,
                                child: Image.asset('assets/profile_icons/password_icon_lili.png')),
                            SizedBox(width: 20,),
                            Text('Change password',style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
                          ],
                        ),
                        SizedBox(
                          height: 16,
                        ),
                        if(passwordValue!=null)
                        CustomTextField(
                          padding: 4,
                          noColor:true,
                          password: passwordValue,
                          textInputType: TextInputType.visiblePassword,
                          hint: 'Password',
                          onClick: (String? val) {
                            oldPassword = val!;
                          },
                        ),
                        if(passwordValue!=null)
                          SizedBox(
                          height: 12,
                        ),
                        CustomTextField(
                          padding: 4,
                          noColor:true,
                          textInputType: TextInputType.visiblePassword,
                          hint: 'New password',
                          onClick: (String? val) {
                            password = val!;
                          },
                        ),
                        SizedBox(
                          height: 12,
                        ),
                        CustomTextField(
                          noColor:true,
                          padding: 4,
                          textInputType: TextInputType.visiblePassword,
                          hint: 'New password confirmation',
                          password: password,
                          onClick: (String? val) {
                            passwordConfirmation = val!;
                          },
                        ),
                        SizedBox(
                          height: 12,
                        ),
                        Center(child: Container(
                          width: MediaQuery.of(context).size.width/2,
                          padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 16),
                          child: CustomButton(
                            // color: '$fName $lName'!=widget.name?null:CustomColors.offWhite,
                            color: CustomColors.SecondColor,
                            onPressed: (){
                              _validate(context);
                            },
                            text: 'Save',
                          ),
                        ),
                        ),
                        SizedBox(
                          height: 16,
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.1),))),          ],
        ),
      ),
    );
  }

  void _validate(BuildContext context) async {
    final modelHud = Provider.of<ModelHud>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (_globalKey.currentState!.validate()) {
      _globalKey.currentState!.save();

      User user = User(
        key:key,
        name: name,
        email: email,
        phone: phone,
        password: password,
        shape: shape,
        d_shoulder: dShoulder,
        d_bust: dBust,
        d_waist: dWaist,
        d_hips: dHips,
        size: size,
      );
      serviceController.updateUserToSharedPref(userToJson(user),user);
      userProvider.saveProfile(user);
      modelHud.changingIsLoading(false);
      Navigator.push(context,PageRouteBuilder(
        pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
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
