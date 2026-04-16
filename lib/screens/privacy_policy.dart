import 'package:flutter/material.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/decoration_styles.dart';

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({Key? key}) : super(key: key);

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.SecondColor,
      body: Container(
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(8),
        decoration: decorationBackground,
        child: Column(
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
                  Center(child: Text('Privacy Policy',style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14,color: CustomColors.white),)),

                  SizedBox(width: 60,)
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: ListView(
                  children: [

                    Text(
                      'Last updated: February 9, 2022',style: TextStyle(color: CustomColors.black,fontSize: 14,fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'This Privacy Policy describes Our policies and procedures on the collection, use and disclosure of Your information when You use the Service and tells You about Your privacy rights and how the law protects You. \nWe use Your Personal data to provide and improve the Service. By using the Service, You agree to the collection and use of information in accordance with this Privacy Policy.'
                   ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),
                    SizedBox(height: 12,),
                    Text( 
                      'Collecting And Using Your Personal Data',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'While using Our Service, We may ask You to provide Us with certain personally identifiable information that can be used to contact or identify You. Personally identifiable information may include, but is not limited to: \nEmail address \nFirst name and last name\n Phone Number & State and Address for delivery purposes'
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14,),
                    ),
                    SizedBox(height: 12,),

                    Text(
                      'Tracking Technologies And Cookies',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),

                    Text(
                        'Necessary / Essential Cookies \nType: Session Cookies\n Purpose: These Cookies are essential to provide You with services available through the Website and to enable You to use some of its features. They help to authenticate users and prevent fraudulent use of user accounts. Without these Cookies, the services that You have asked for cannot be provided, and We only use these Cookies to provide You with those services.\nFunctionality Cookies\n Type: Persistent Cookies\nPurpose: These Cookies allow us to remember choices You make when You use the Website, such as remembering your login details or language preference. The purpose of these Cookies is to provide You with a more personal experience and to avoid You having to re-enter your preferences every time You use the Website.\nFor more information about the cookies we use and your choices regarding cookies, please visit our Cookies Policy or the Cookies section of our Privacy Policy.'
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),
                    SizedBox(height: 12,),

                    Text(
                      'USE OF YOUR Personal Data',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),

                    Text(
                      'The Company may use Personal Data for the following purposes:\n To provide and maintain our Service, including to monitor the usage of our Service.\n To manage Your Account: to manage Your registration as a user of the Service. The Personal Data You provide can give You access to different functionalities of the Service that are available to You as a registered user.\n For the performance of a contract: the development, compliance and undertaking of the purchase contract for the products, items or services You have purchased or of any other contract with Us through the Service.\n To contact You: To contact You by email, telephone calls, SMS, or other equivalent forms of electronic communication, such as a mobile application\'s push notifications regarding updates or informative communications related to the functionalities, products or contracted services, including the security updates, when necessary or reasonable for their implementation.\n To provide You with news, special offers and general information about other goods, services and events which we offer that are similar to those that you have already purchased or enquired about unless You have opted not to receive such information.\n To manage Your requests: To attend and manage Your requests to Us.\n For other purposes: We may use Your information for other purposes, such as data analysis, identifying usage trends, determining the effectiveness of our promotional campaigns and to evaluate and improve our Service, products, services, marketing and your experience.'
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),
                    SizedBox(height: 12,),

                    Text(
                      'Transfer Of Your PERSONAL DATA',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),

                    Text(
                        'Your information, including Personal Data, is processed at the Company\'s operating offices and in any other places where the parties involved in the processing are located. It means that this information may be transferred to — and maintained on — computers located outside of Your state, province, country or other governmental jurisdiction where the data protection laws may differ than those from Your jurisdiction.\nYour consent to this Privacy Policy followed by Your submission of such information represents Your agreement to that transfer.\nThe Company will take all steps reasonably necessary to ensure that Your data is treated securely and in accordance with this Privacy Policy and no transfer of Your Personal Data will take place to an organization or a country unless there are adequate controls in place including the security of Your data and other personal information.'
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),
                    SizedBox(height: 12,),

                    Text(
                      'Security Of Your PERSONAL DATA',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),

                    Text(
                      'The security of Your Personal Data is important to Us, but remember that no method of transmission over the Internet, or method of electronic storage is 100% secure. While We strive to use commercially acceptable means to protect Your Personal Data, We cannot guarantee its absolute security.'
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),
                    SizedBox(height: 12,),

                    Text(
                      'Changes To This Privacy Policy',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),

                    Text(
                      'We may update Our Privacy Policy from time to time. We will notify You of any changes by posting the new Privacy Policy on this page.\nWe will let You know via email and/or a prominent notice on Our Service, prior to the change becoming effective and update the "Last updated" date at the top of this Privacy Policy.\nYou are advised to review this Privacy Policy periodically for any changes. Changes to this Privacy Policy are effective when they are posted on this page.'
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),

                    SizedBox(height: 12,),

                    Text(
                      'Contact Us',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),

                    Text(
                      'If you have any questions about this Privacy Policy, You can contact us:\nBy email: '
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),
                    GestureDetector(
                        onTap: (){
                          // _launchURL("bonder@digitalbondmena.com","","");
                        },
                        child: Text('Bonder@digitalbondmena.com')),
                    SizedBox(height: 12,),

                    Text(
                      'Data Deletion Instructions',style: TextStyle(color: CustomColors.white,fontSize: 14,fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'At any time... you can contact us for your data deletion... This data deletion will remove your personal data (name & email) and your orders from our website.\nFor data deletion... You just have to supply us with your user id, You can send it to us:\nBy email: '
                      ,style: TextStyle(color: CustomColors.white,fontSize: 14),
                    ),
                    GestureDetector(
                        onTap: (){
                          // _launchURL("bonder@digitalbondmena.com","","");
                        },
                        child: Text('Bonder@digitalbondmena.com')),
                    SizedBox(height: 32,),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // _launchURL(String toMailId, String subject, String body) async {
  //   var url = 'mailto:$toMailId?subject=$subject&body=$body';
  //   if (await canLaunch(url)) {
  //     await launch(url);
  //   } else {
  //     throw 'Could not launch $url';
  //   }
  // }

}
