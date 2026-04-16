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

class ProfileUpdate extends StatefulWidget {
  const ProfileUpdate({Key? key,}) : super(key: key);
  @override
  _ProfileUpdateState createState() => _ProfileUpdateState();
}

class _ProfileUpdateState extends State<ProfileUpdate> {
  ServiceController serviceController = ServiceController();
  GlobalKey<FormState> _globalKey = GlobalKey<FormState>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  String key='';
  String name='';
  String email='';
  String phone='';
  String? password;
  String passwordConfirmation='';
  double dShoulder = 0.0;
  double dBust = 0.0;
  double dWaist = 0.0;
  double dHips = 0.0;
  String? shape;
  bool _loading = true;
  String dimension='';
  String? firstInput;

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
    password = userProvider.user!.password;
    dShoulder = userProvider.user!.d_shoulder!;
    dBust = userProvider.user!.d_bust!;
    dWaist = userProvider.user!.d_waist!;
    dHips = userProvider.user!.d_hips!;

    shape = userProvider.user!.shape;

    if(dShoulder!=0){
      controller1.text = dShoulder.toString();
    }
    if(dBust!=0){
      controller2.text = dBust.toString();
    }
    if(dWaist!=0){
      controller3.text = dWaist.toString();
    }
    if(dHips!=0){
      controller4.text = dHips.toString();
    }
    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.SecondColor,
      body: Container(
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(8),
        decoration: decorationBackground,
        child: _loading?const Center(child:  SpinKitPulse(
          color: CustomColors.MainColor,
        )):ModalProgressHUD(
          inAsyncCall: Provider.of<ModelHud>(context).isLoading,
          progressIndicator: const SpinKitDoubleBounce(
            color: CustomColors.MainColor,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _globalKey,
              child: Container(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 24,),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical:8.0,horizontal: 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                              onTap: (){
                                Navigator.pop(context);
                              },
                              child: CustomBack()),
                          Center(child: Text('Edit profile',style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14,color: CustomColors.white),)),

                          SizedBox(width: 50,)
                        ],
                      ),
                    ),
                    SizedBox(height: 32,),
                    //name
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Container(
                              height: 50,
                              width: 50,
                              child: Image.asset('assets/profile_icons/name_icon_lili.png')),
                        ),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextField(
                                initialValue: name,
                                padding: 24,
                                hint: "Name",
                                noColor:true,
                                textInputType: TextInputType.name,
                                onClick: (String? val) {
                                  setState(() {
                                    name = val!;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12,),
                    //emial
                    Row(
                      children: [
                        Expanded(
                        flex: 1,
                        child:
                        Container(
                            height: 50,
                            width: 50,
                            child: Image.asset('assets/profile_icons/email_icon_lili.png')),
                        ),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              CustomTextField(
                                initialValue: email,
                                padding: 24,
                                hint: 'Email',
                                noColor:true,
                                enabled: false,
                                textInputType: TextInputType.emailAddress,
                                onClick: (String? val) {
                                  email = val!;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12,),
                    //phone
                    Row(
                      children: [
                        Expanded(
                            flex: 1,
                            child:
                            Container(
                                height: 50,
                                width: 50,
                                child: Image.asset('assets/profile_icons/phone_icon_lili.png')),
                        ),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              CustomTextField(
                                initialValue: phone,
                                padding: 24,
                                textInputType: TextInputType.phone,
                                noColor:true,
                                hint: 'Mobile number',
                                onClick: (String? val) {
                                  phone = val!;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12,),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            flex: 1,
                            child: Container(
                                height: 50,
                                width: 50,
                                child: Image.asset('assets/profile_icons/dimension_icon_lili.png')),
                        ),
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 17),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                    onTap: (){
                                      FocusManager.instance.primaryFocus?.unfocus();
                                      setState(() {
                                        dimensionChoice = !dimensionChoice;
                                        shapeChoice = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical:6.0),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal:8,vertical: 10),
                                        decoration: BoxDecoration(
                                            color: CustomColors.white,
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(25),
                                              topRight: Radius.circular(25),
                                              bottomRight: Radius.circular(25),
                                              bottomLeft: Radius.circular(25),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                  blurRadius: 2,
                                                  offset: Offset(0,1),
                                                  color: CustomColors.black.withOpacity(0.2)
                                              ),
                                            ]
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Body Dimension',style: listTextStyle,),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(dimension,style: TextStyle(fontSize: 12),),
                                                SizedBox(width: 6,),
                                                // Container(
                                                //     width: 12,
                                                //     child: Icon(Icons.keyboard_arrow_down,color: CustomColors.MainColor,)),
                                                SizedBox(width: 6,),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                    )),


                                Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                      color: CustomColors.white,
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(25),
                                        topRight: Radius.circular(25),
                                        bottomRight: Radius.circular(25),
                                        bottomLeft: Radius.circular(25),
                                      ),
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
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal:8.0,vertical: 0),
                                        child: SizedBox(
                                          height: 60,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: TextFormField(
                                                  validator:(value){
                                                    if(value!.isEmpty){
                                                    if(dBust != 0||dWaist!=0||dHips!=0){
                                                      return 'Value is required';
                                                    }
                                                    }
                                                  },
                                                  decoration: InputDecoration(
                                                      hintText: 'Shoulder',
                                                      border: InputBorder.none,
                                                  ),
                                                  keyboardType: TextInputType.number,
                                                  controller: controller1,
                                                  onChanged: (value){
                                                    if(value!=''){
                                                      dShoulder = double.parse(value);
                                                    }else{
                                                      dShoulder = 0;
                                                    }
                                                    checkShape();

                                                  },
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.black
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                  height: 50,
                                                  width: 50,
                                                  padding: EdgeInsets.all(8),
                                                  child: Image.asset('assets/icons/shoulder_icon.png',fit: BoxFit.fitWidth,)),
                                              GestureDetector(
                                                  onTap: (){
                                                    showTutorialsDialog(context,"Shoulder","assets/Tutorials/Shoulder.mp4");
                                                  },
                                                  child: Icon(Icons.play_circle_outline,color: Colors.red,))
                                            ],
                                          ),
                                        ),
                                      ),
                                      Divider(height: 1,color: CustomColors.MainColor,),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal:8.0,vertical: 0),
                                        child: SizedBox(
                                          height: 58,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: SizedBox(
                                                  height: 42,
                                                  child: TextFormField(
                                                    validator:(value){
                                                      if(value!.isEmpty){
                                                        if(dShoulder != 0||dWaist!=0||dHips!=0){
                                                          return 'Value is required';
                                                        }
                                                      }else if(double.parse(value)<75||double.parse(value)>104){
                                                        return 'Value is invalid [75-104]';
                                                      }else if(firstInput != 'Bust'){
                                                        return validateBust();
                                                      }
                                                    },
                                                    decoration: InputDecoration(
                                                        hintText: 'Bust',
                                                        border: InputBorder.none,

                                                    ),
                                                    controller: controller2,
                                                    keyboardType: TextInputType.number,
                                                    onChanged: (value){
                                                      if(value!='') {
                                                        dBust = double.parse(value);
                                                      }else{
                                                        dBust = 0;
                                                      }
                                                      checkShape();
                                                      firstInput ??= 'Bust';

                                                    },
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.black
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                  height: 50,
                                                  width: 50,
                                                  padding: EdgeInsets.all(10),
                                                  child: Image.asset('assets/icons/bust_icon.png',fit: BoxFit.fitWidth,)),
                                              GestureDetector(
                                                  onTap: (){
                                                    showTutorialsDialog(context,"Bust","assets/Tutorials/Bust.m4v");
                                                  },
                                                  child: Icon(Icons.play_circle_outline,color: Colors.red,))
                                            ],
                                          ),
                                        ),
                                      ),
                                      Divider(height: 1,color: CustomColors.MainColor,),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal:8.0,vertical: 0),
                                        child: SizedBox(
                                          height: 58,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: SizedBox(
                                                  height: 42,
                                                  child: TextFormField(
                                                    validator:(value){
                                                      if(value!.isEmpty){
                                                        if(dBust != 0||dShoulder!=0||dHips!=0){
                                                          return 'Value is required';
                                                        }
                                                      }else if(double.parse(value)<59.5||double.parse(value)>104){
                                                        return 'Value is invalid [59.5-104]';
                                                      }else if(firstInput != 'Waist'){
                                                        return validateWaist();
                                                      }
                                                    },
                                                    decoration: InputDecoration(
                                                        hintText: 'Waist',
                                                        border: InputBorder.none,
                                                    ),
                                                    keyboardType: TextInputType.number,
                                                    controller: controller3,
                                                    onChanged: (value){
                                                      if(value!=''){
                                                        dWaist = double.parse(value);
                                                      }else{
                                                        dWaist = 0;
                                                      }
                                                      checkShape();
                                                      firstInput ??= 'Waist';
                                                    },
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.black
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                  height: 50,
                                                  width: 50,
                                                  padding: EdgeInsets.all(10),
                                                  child: Image.asset('assets/icons/waist_icon.png',fit: BoxFit.fitWidth,)),
                                              GestureDetector(
                                                  onTap: (){
                                                    showTutorialsDialog(context,"Waist","assets/Tutorials/Waist.m4v");
                                                  },
                                                  child: Icon(Icons.play_circle_outline,color: Colors.red,))
                                            ],
                                          ),
                                        ),
                                      ),
                                      Divider(height: 1,color: CustomColors.MainColor,),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal:8.0,vertical: 0),
                                        child: SizedBox(
                                          height: 58,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: SizedBox(
                                                  height: 42,
                                                  child: TextFormField(
                                                    validator:(value){
                                                      if(value!.isEmpty){
                                                        if(dBust != 0||dWaist!=0||dShoulder!=0){
                                                          return 'Value is required';
                                                        }
                                                      }else if(double.parse(value)<83.5||double.parse(value)>111.5){
                                                        return 'Value is invalid [83.5-111.5]';
                                                      }else if(firstInput != 'Hips'){
                                                        return validateHips();
                                                      }
                                                    },
                                                    decoration: InputDecoration(
                                                        hintText: 'Hips',
                                                        border: InputBorder.none,

                                                    ),
                                                    keyboardType: TextInputType.number,
                                                    controller: controller4,
                                                    onChanged: (value){
                                                      if(value!=''){
                                                        dHips = double.parse(value);
                                                      }else{
                                                        dHips = 0;
                                                      }
                                                      checkShape();
                                                      firstInput ??= 'Hips';
                                                    },
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.black
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                  height: 50,
                                                  width: 50,
                                                  padding: EdgeInsets.all(8),
                                                  child: Image.asset('assets/icons/hips_icon.png',fit: BoxFit.fitWidth,)),
                                              GestureDetector(
                                                  onTap: (){
                                                    showTutorialsDialog(context,"Hips","assets/Tutorials/Hips.m4v");
                                                  },
                                                  child: Icon(Icons.play_circle_outline,color: Colors.red,))

                                            ],
                                          ),
                                        ),
                                      ),

                                    ],
                                  ),
                                ),

                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12,),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            flex: 1,
                            child:Container(
                                height: 50,
                                width: 50,
                                child: Image.asset('assets/profile_icons/shape_icon_lili.png')),
                        ),
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 17),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                    onTap: (){
                                      FocusManager.instance.primaryFocus?.unfocus();
                                      setState(() {
                                        shapeChoice = !shapeChoice;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical:6.0),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal:8,vertical: 10),
                                        decoration: BoxDecoration(
                                            color: CustomColors.white,
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(25),
                                              topRight: Radius.circular(25),
                                              bottomRight: Radius.circular(25),
                                              bottomLeft: Radius.circular(25),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                  blurRadius: 2,
                                                  offset: Offset(0,1),
                                                  color: CustomColors.black.withOpacity(0.2)
                                              ),
                                            ]
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Body Shape',style: listTextStyle,),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(shape!=null?shape!:'',style: TextStyle(fontSize: 12),),
                                                SizedBox(width: 6,),
                                                // Container(
                                                //     width: 12,
                                                //     child: Icon(Icons.keyboard_arrow_down,color: CustomColors.MainColor,)),
                                                SizedBox(width: 6,),
                                              ],

                                            )
                                          ],
                                        ),
                                      ),
                                    )),
                                if(shapeChoice==true || shapeChoice ==false)
                                  Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                        color: CustomColors.white,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(25),
                                          topRight: Radius.circular(25),
                                          bottomRight: Radius.circular(25),
                                          bottomLeft: Radius.circular(25),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                              blurRadius: 2,
                                              offset: Offset(0,1),
                                              color: CustomColors.black.withOpacity(0.2)
                                          ),
                                        ]
                                    ),
                                    child: ListView.separated(
                                      itemCount: shapeList.length,
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      padding: EdgeInsets.symmetric(horizontal:2,vertical: 6),

                                      itemBuilder: (context,index){
                                        return GestureDetector(
                                            onTap: (){
                                              FocusManager.instance.primaryFocus?.unfocus();
                                              setState(() {

                                                if(shape!=shapeList[index]){
                                                  if(dShoulder != 0 || dBust != 0 || dWaist != 0 || dHips != 0){
                                                    showDimensionDialog(context,(){
                                                      shape = shapeList[index];
                                                      setState(() {

                                                      });
                                                    });
                                                  }else{
                                                    shape = shapeList[index];
                                                    setState(() {

                                                    });
                                                  }

                                                  // PanaraInfoDialog.show(
                                                  //   context,
                                                  //   title: "Alert",
                                                  //   message: "The body shape doesn't match your body dimensions",
                                                  //   color: CustomColors.MainColor,
                                                  //
                                                  //   panaraDialogType: PanaraDialogType.custom,
                                                  //   barrierDismissible: false,
                                                  //   buttonText: 'Continue any way', onTapDismiss: () {
                                                  //   Navigator.pop(context);
                                                  // }, // optional parameter (default is true)
                                                  // );

                                                }else{

                                                }
                                                // shape = shapeList[index];
                                                // shapeChoice = false;
                                                // controller1.text = '';
                                                // controller2.text = '';
                                                // controller3.text = '';
                                                // controller4.text = '';
                                                // dShoulder = 0;
                                                // dBust = 0;
                                                // dWaist = 0;
                                                // dHips = 0;
                                              });


                                            },
                                            child:
                                            // ListItem(
                                            //   title: shapeList[index],
                                            //   image: 'bust_icon.png',
                                            //
                                            // ),
                                            Container(
                                              decoration: BoxDecoration(
                                                  color: CustomColors.white
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal:8.0,vertical: 8),
                                                    child: Text(shapeList[index],style: TextStyle(),),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Icon(Icons.check_circle,color:shape == shapeList[index]?CustomColors.MainColor:CustomColors.white),
                                                  )
                                                ],
                                              ),
                                            ));
                                      },
                                      separatorBuilder: (BuildContext context, int index) {
                                        return Divider(color: CustomColors.MainColor,height: 1,);
                                      },),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16,),
                    //save bottom
                    Center(child: Container(
                      width: MediaQuery.of(context).size.width/2,
                      padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 16),
                      child: CustomButton(
                        // color: '$fName $lName'!=widget.name?null:CustomColors.offWhite,
                          onPressed: (){
                            _validate(context);
                          },
                        text: 'Save',
                      ),
                    ),
                    ),
                    SizedBox(height: 42,),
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
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (_globalKey.currentState!.validate()) {
      _globalKey.currentState!.save();
      String? size = getSize(dBust);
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
        size:size,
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

  String? getSize(double dBust){
    if(dBust>=75&&dBust<82.5){
      return 'XS';
    }else if(dBust>=82.5&&dBust<90){
      return 'S';
    }else if(dBust>=90&&dBust<96.5){
      return 'M';
    }else if(dBust>=96.5&&dBust<=104){
      return 'L';
    }else{
      return null;
    }
  }

  void checkShape() {

    if (dBust != 0 && dHips != 0) {
      if (dHips / dBust >= 1.05) {
        setState(() {
          shape = 'Pear';
        });
      } else if (dBust / dHips >= 1.05) {
        setState(() {
          shape = 'Inverted Triangle';
        });
      }
    }
    if (dShoulder != 0 && dHips != 0) {
      if (dHips / dShoulder >= 1.05) {
        setState(() {
          shape = 'Pear';
        });
      } else if ( dShoulder / dHips >= 1.05) {
        setState(() {
          shape = 'Inverted Triangle';
        });
      }
    }

    if (dWaist != 0 && dShoulder != 0) {
      if (dWaist / dShoulder >= 0.75989&&dWaist / dShoulder <= 1.0499) {
        setState(() {
          shape = 'Rectangle';
        });
      } else if (dWaist / dShoulder >= 1.05) {
        setState(() {
          shape = 'Apple';
        });
      }else if (dWaist / dShoulder <= 0.75) {
        setState(() {
          shape = 'Hourglass';
        });
      }
    }
    if (dBust != 0 && dWaist != 0) {
      if (dWaist / dBust >= 0.75989&&dWaist / dBust <= 1.0499) {
        setState(() {
          shape = 'Rectangle';
        });
      } else if (dWaist / dBust >= 1.05) {
        setState(() {
          shape = 'Apple';
        });
      } else if (dWaist / dBust <= 0.75) {
        setState(() {
          shape = 'Hourglass';
        });
      }
    }



    if (dWaist != 0 && dHips != 0) {
      if (dWaist / dHips <= 0.75) {
        setState(() {
          shape = 'Hourglass';
        });
      }
    }


    if (dBust != 0 && dWaist != 0 && dShoulder != 0) {
      if ((dWaist / dShoulder >= 0.75989&&dWaist / dShoulder <= 1.0499) || (dWaist / dBust >= 0.75989&&dWaist / dBust <= 1.0499)) {
        setState(() {
          shape = 'Rectangle';
        });
      } else if (dWaist / dShoulder >= 1.05 || dWaist / dBust >= 1.05) {
        setState(() {
          shape = 'Apple';
        });
      }
    }
    if (dBust != 0 && dShoulder != 0 && dHips != 0) {
      if (dHips / dShoulder >= 1.05 || dHips / dBust >= 1.05) {
        setState(() {
          shape = 'Pear';
        });
      } else if (dBust / dHips >= 1.05 || dShoulder / dHips >= 1.05) {
        setState(() {
          shape = 'Inverted Triangle';
        });
      }
    }
    if (dBust != 0 && dWaist != 0 && dShoulder != 0) {
      if ((dWaist / dShoulder >= 0.75989&&dWaist / dShoulder <= 1.0499) || (dWaist / dBust >= 0.75989&&dWaist / dBust <= 1.0499)) {
        setState(() {
          shape = 'Rectangle';
        });
      } else if (dWaist / dShoulder >= 1.05 || dWaist / dBust >= 1.05) {
        setState(() {
          shape = 'Apple';
        });
      } else if (dWaist / dShoulder <= 0.75 || dWaist / dBust <= 0.75) {
        setState(() {
          shape = 'Hourglass';
        });
      }
    }

    if (dBust != 0 && dWaist != 0 && dShoulder != 0 && dHips != 0) {
      if (dWaist / dShoulder <= 0.75 || dWaist / dBust <= 0.75) {
        setState(() {
          shape = 'Hourglass';
        });
      } else if (dWaist / dHips <= 0.75) {
        setState(() {
          shape = 'Hourglass';
        });
      } else if (dWaist / dShoulder >= 1.05 || dWaist / dBust >= 1.05) {
        setState(() {
          shape = 'Apple';
        });
      }
    }

  }

  String? validateBust(){
    if(firstInput == 'Waist'){
      if(dWaist>=59.5&&dWaist<66){
        if(dBust>=75&&dBust<82.5){
        }else{
          return 'Value is not compatible [75-82.5]';
        }
      }else if(dWaist>=66&&dWaist<73.5){
        if(dBust>=82.5&&dBust<90){
        }else{
          return 'Value is not compatible [82.5-90]';
        }
      }else if(dWaist>=73.5&&dWaist<80){
        if(dBust>=90&&dBust>96.5){
        }else{
          return 'Value is not compatible [90-96.5]';
        }
      }else if(dWaist>=80&&dWaist<=87.6){
        if(dBust>=96.5&&dBust<=104){
        }else{
          return 'Value is not compatible [96.5-104]';
        }
      }
    }else if(firstInput == 'Hips'){
      if(dHips>=83.5&&dHips<90){
        if(dBust>=75&&dBust<82.5){
        }else{
          return 'Value is not compatible[75-82.5]';
        }
      }else if(dHips>=90&&dHips<97.5){
        if(dBust>=82.5&&dBust<90){
        }else{
          return 'Value is not compatible [82.5-90]';
        }
      }else if(dHips>=97.5&&dHips<104){
        if(dBust>=90&&dBust>96.5){
        }else{
          return 'Value is not compatible [90-96.5]';
        }
      }else if(dHips>=104&&dHips<=111.5){
        if(dBust>=96.5&&dBust<=104){
        }else{
          return 'Value is not compatible [96.5-104]';
        }
      }
    }
  }

  String? validateWaist(){
    if(firstInput == 'Bust'){
      if(dBust>=75&&dBust<82.5){
        if(dWaist>=59.5&&dWaist<66){
        }else{
          return 'Value is not compatible [59.5-66]';
        }
      }else if(dBust>=82.5&&dBust<90){
        if(dWaist>=66&&dWaist<73.5){
        }else{
          return 'Value is not compatible [66-73.5]';
        }
      }else if(dBust>=90&&dBust<96.5){
        if(dWaist>=73.5&&dWaist<80){
        }else{
          return 'Value is not compatible [73.5-80]';
        }
      }else if(dBust>=96.5&&dBust<=104){
        if(dWaist>=80&&dWaist<=87.6){
        }else{
          return 'Value is not compatible [80-87.6]';
        }
      }

    }else if(firstInput == 'Hips'){
      if(dHips>=83.5&&dHips<90){
        if(dWaist>=59.5&&dWaist<66){
        }else{
          return 'Value is not compatible [59.5-66]';
        }
      }else if(dHips>=90&&dHips<97.5){
        if(dWaist>=66&&dWaist<73.5){
        }else{
          return 'Value is not compatible [66-73.5]';
        }
      }else if(dHips>=97.5&&dHips<104){
        if(dWaist>=73.5&&dWaist>80){
        }else{
          return 'Value is not compatible [73.5-80]';
        }
      }else if(dHips>=104&&dHips<=111.5){
        if(dWaist>=80&&dWaist<=87.6){
        }else{
          return 'Value is not compatible [80-87.6]';
        }
      }
    }
  }

  String? validateHips(){
    if(firstInput == 'Bust'){
      if(dBust>=75&&dBust<82.5){
        if(dHips>=83.5&&dHips<90){
        }else{
          return 'Value is not compatible [83.5-90]';
        }
      }else if(dBust>=82.5&&dBust<90){
        if(dHips>=90&&dHips<97.5){
        }else{
          return 'Value is not compatible [90-97.5]';
        }
      }else if(dBust>=90&&dBust<96.5){
        if(dHips>=97.5&&dHips<104){
        }else{
          return 'Value is not compatible [97.5-104]';
        }
      }else if(dBust>=96.5&&dBust<=104){
        if(dHips>=104&&dHips<=111.5){
        }else{
          return 'Value is not compatible [104-111.5]';
        }
      }
    }
    else if(firstInput == 'Waist'){
      if(dWaist>=59.5&&dWaist<66){
        if(dHips>=83.5&&dHips<90){
        }else{
          return 'Value is not compatible [83.5-90]';
        }
      }else if(dWaist>=66&&dWaist<73.5){
        if(dHips>=90&&dHips<97.5){
        }else{
          return 'Value is not compatible [90-97.5]';
        }
      }else if(dWaist>=73.5&&dWaist<80){
        if(dHips>=97.5&&dHips<104){
        }else{
          return 'Value is not compatible [97.5-104]';
        }
      }else if(dWaist>=80&&dWaist<=87.6){
        if(dHips>=104&&dHips<=111.5){
        }else{
          return 'Value is not compatible [104-111.5]';
        }
      }
    }
  }


  void showTutorialsDialog(BuildContext context,String type,String link) {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return TutorialsVideoScreen(type: type,link: link,);
      },
    ).then((data){
      if(data==true){
      }
      // then will return value when the loginScreen's pop is called.
      // _displaySnackBar(context,data);
    });
  }

  void showDimensionDialog(BuildContext context,VoidCallback onTap) {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return DimensionDialog();
      },
    ).then((data){
      if(data==true){
        onTap();
        controller1.text = '';
        controller2.text = '';
        controller3.text = '';
        controller4.text = '';
        dShoulder=0;
        dBust=0;
        dWaist=0;
        dHips=0;
        setState(() {

        });
      }
      // then will return value when the loginScreen's pop is called.
      // _displaySnackBar(context,data);
    });
  }

}
