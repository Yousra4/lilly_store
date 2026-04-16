import 'package:flutter/material.dart';
import 'package:lili_store/models/address_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/track_order_screen.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/custom_text_field.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:lili_store/widgets/writing_address.dart';
import 'package:panara_dialogs/panara_dialogs.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<String> payments = ["cash","Credit Card","Credit Card Online","NFC"];
  String? payment = "cash";
  String? notes;
  String? checkoutResult;
  bool _internetError = false;
  bool _loading = true;
  ServiceController serviceController = ServiceController();

  bool checkStatus = false;


  List<Address> addressList = [];
  int? selectedAddress;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    load();

  }

  load()async{
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    bool? status = await serviceController.loadAddressFromSharedPref(userProvider.user!.key!);
    if(status!=null){
    if(status){
      addressList = serviceController.addressModel!.addresses;
      if(selectedAddress==null){
      if(addressList.isNotEmpty){
        selectedAddress = addressList[0].id;
      }
      }

    }
    }
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: decorationBackground,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 36,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                      onTap: (){
                        //
                        if(checkStatus){
                          setState(() {
                            checkStatus = false;

                          });
                        }else{
                          Navigator.pop(context);
                        }
                      },
                      child: CustomBack()),
                  Container(
                    child: Text('Checkout',style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: Colors.white),),
                  ),
                  SizedBox(
                    width: 60,
                  ),
                ],
              ),

              SizedBox(
                height: 16,
              ),
              !checkStatus?Column(children:[
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal:48.0),

                    child: Image.asset('assets/checkout_icons/checkout_bar1.png'),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal:36.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            Text('Address',style: TextStyle(color: CustomColors.white,fontSize: 12),),
                            Container(
                                height: 24,
                                width: 24,
                                child: Image.asset('assets/checkout_icons/checkout_address_icon.png')),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Payment',style: TextStyle(color: CustomColors.white,fontSize: 12),),
                            Container(
                                height: 24,
                                width: 24,
                                child: Image.asset('assets/checkout_icons/checkout_payment_icon.png')),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),


              //address
                for(int i=0;i<addressList.length;i++)
                  Padding(
                padding: const EdgeInsets.all(24.0),
                child: GestureDetector(
                  onTap: (){
                    setState(() {
                      selectedAddress = addressList[i].id;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: CustomColors.white
                      ),

                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(addressList[i].address,style: TextStyle(color: CustomColors.white),),
                           selectedAddress == addressList[i].id?
                            Container(
                                height: 48,
                                width: 48,
                                child: Image.asset('assets/checkout_icons/checkout_check_icon.png')):Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Container(
                             height: 24,
                             width: 24,
                             decoration: BoxDecoration(
                               border: Border.all(color: CustomColors.white),
                               borderRadius: BorderRadius.circular(24),
                             ),

                           ),
                                ),

                            // Expanded(
                            //   flex: 8,
                            //   child: Container(
                            //     child: TextField(
                            //       decoration: InputDecoration(
                            //           hintText: 'Giza, Dokki',
                            //           border: InputBorder.none
                            //       ),
                            //       style: TextStyle(
                            //           fontSize: 14,
                            //           color: Colors.black
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //   children: [
                        //     Text('addressList[i].address',style: TextStyle(color: CustomColors.white),),
                        //
                        //   ],
                        // ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTap:(){
                                setState(() {
                                  if(selectedAddress == addressList[i].id){
                                    selectedAddress = null;
                                  }
                                  addressList.removeAt(i);
                                });
                                final userProvider = Provider.of<UserProvider>(context, listen: false);
                                serviceController.saveAddressToSharedPref(userProvider.user!.key!,addressModelToJson(AddressModel(addresses: addressList)));

                              },
                              child: Container(
                                  height: 48,
                                  width: 48,
                                  child: Image.asset('assets/checkout_icons/checkout_delete_icon.png')),
                            ),

                            GestureDetector(
                              onTap: (){
                                showAddressDialog(context,addressList[i].address,i);
                              },
                              child: Container(
                                  height: 48,
                                  width: 48,
                                  child: Image.asset('assets/checkout_icons/checkout_edit_icon.png')),
                            ),

                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: GestureDetector(
                  onTap: (){
                    showAddressDialog(context,null,null);
                  },
                  child: Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        child: Image.asset('assets/checkout_icons/add_address_icon.png'),
                      ),
                      Text('Add new address',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white),),
                      ],
                  ),
                ),
              ),

              SizedBox(
                height: 24,
              ),


              CustomButton(
                  text: 'Continue',
                  onPressed: ()async{
                    if(selectedAddress == null){
                      PanaraInfoDialog.show(
                        context,
                        title: "Alert",
                        message: "Please choose an address",
                        color: CustomColors.MainColor,
                        panaraDialogType: PanaraDialogType.custom,
                        barrierDismissible: false,
                        buttonText: 'Ok', onTapDismiss: () {
                        Navigator.pop(context);
                      }, // optional parameter (default is true)
                      );
                    }else{
                      setState(() {
                        checkStatus = true;
                      });
                    }
                  },
              ),
              ]):Column(children:[
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal:48.0),

                    child: Image.asset('assets/checkout_icons/checkout_bar2.png'),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal:36.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            Text('Address',style: TextStyle(color: CustomColors.white,fontSize: 12),),
                            Container(
                                height: 24,
                                width: 24,
                                child: Image.asset('assets/checkout_icons/checkout_address_icon.png')),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Payment',style: TextStyle(color: CustomColors.white,fontSize: 12),),
                            Container(
                                height: 24,
                                width: 24,
                                child: Image.asset('assets/checkout_icons/checkout_payment_icon.png')),
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),


              SizedBox(
                height: 32,
              ),

              //Payment method
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal:24.0,vertical: 8),
                  child: GestureDetector(
                    onTap: (){
                      setState(() {
                        payment = "cash";
                      });
                    },
                    child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: CustomColors.white
                      ),

                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal:8.0),
                                child: Container(
                                    height: 24,
                                    width: 24,
                                    child: Image.asset('assets/checkout_icons/checkout_cash_icon.png')),
                              ),
                              Text('Cash on Delivery',style: TextStyle(color: CustomColors.white),),
                            ],
                          ),
                        ),
                        if(payment == "cash")
                        Container(
                            height: 42,
                            width: 42,
                            child: Image.asset('assets/checkout_icons/checkout_check_icon.png')),
                        Container(
                          height: 42,
                        )
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:24.0,vertical: 8),
                child: GestureDetector(
                  onTap: (){
                    setState(() {
                      payment = "Credit";
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: CustomColors.white
                      ),

                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal:8.0),
                                child: Container(
                                    height: 24,
                                    width: 24,
                                    child: Image.asset('assets/checkout_icons/checkout_add_method_icon.png')),
                              ),
                              Text('Add Credit/Debit Card',style: TextStyle(color: CustomColors.white),),
                            ],
                          ),
                        ),
                        if(payment == "Credit")
                          Container(
                              height: 42,
                              width: 42,
                              child: Image.asset('assets/checkout_icons/checkout_check_icon.png')),
                        Container(
                          height: 42,
                        )


                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:24.0,vertical: 8),
                child: GestureDetector(
                  onTap: (){
                    setState(() {
                      payment = "E-Wallet";
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: CustomColors.white
                      ),

                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal:8.0),
                                child: Container(
                                    height: 24,
                                    width: 24,
                                    child: Image.asset('assets/checkout_icons/ewallet_icon.png')),
                              ),
                              Text('E-Wallets',style: TextStyle(color: CustomColors.white),),
                            ],
                          ),
                        ),
                        if(payment == "E-Wallet")
                          Container(
                              height: 42,
                              width: 42,
                              child: Image.asset('assets/checkout_icons/checkout_check_icon.png')),

                        Container(
                            height: 42,
                            ),

                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:24.0,vertical: 8),
                child: GestureDetector(
                  onTap: (){
                    setState(() {
                      payment = "NFC";
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: CustomColors.white
                      ),

                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal:8.0),
                                child: Container(
                                    height: 24,
                                    width: 24,
                                    child: Image.asset('assets/checkout_icons/checkout_nfc_icon.png')),
                              ),
                              Text('NFC Card',style: TextStyle(color: CustomColors.white),),
                            ],
                          ),
                        ),
                        if(payment == "NFC")
                          Container(
                              height: 42,
                              width: 42,
                              child: Image.asset('assets/checkout_icons/checkout_check_icon.png')),

                        Container(
                            height: 42,
                            ),

                      ],
                    ),
                  ),
                ),
              ),


              SizedBox(
                height: 24,
              ),


              CustomButton(
                  text: 'Submit',
                  onPressed: ()async{
                    serviceController.removeCard();
                    if (payment != null){
                      Navigator.pushReplacement(context,PageRouteBuilder(

                      pageBuilder: (c, a1, a2) => TrackOrder(),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                      child: child,
                      );
                      },
                      transitionDuration: Duration(milliseconds: 300),
                      ));
                    }else{
                          PanaraInfoDialog.show(
                          context,
                          title: "Alert",
                          message: "please enter the payment method",
                          color: CustomColors.MainColor,

                          panaraDialogType: PanaraDialogType.custom,
                          barrierDismissible: false,
                          buttonText: 'Ok', onTapDismiss: () {
                          Navigator.pop(context);
                          }, // optional parameter (default is true)
                          );
                          }
                  },
              ),
              ]),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }


  void showAddressDialog(BuildContext context,String? text,int? index,) {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return WritingAddressPopup(text: text,);
      },
    ).then((data){
      if(data!=null){
        if(index != null){
          addressList[index].address = data.toString();
        }else{
          addressList.add(Address(id: addressList.isNotEmpty?addressList[addressList.length-1].id+1:1, address: data.toString()));
        }
        setState(() {

        });
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        serviceController.saveAddressToSharedPref(userProvider.user!.key!,addressModelToJson(AddressModel(addresses: addressList)));
        if(selectedAddress==null){
          selectedAddress = addressList[0].id;
          setState(() {

          });
        }
      }
      // then will return value when the loginScreen's pop is called.
      // _displaySnackBar(context,data);
    });
  }

}
