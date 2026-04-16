import 'package:flick_video_player/flick_video_player.dart';
import 'package:flutter/material.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:video_player/video_player.dart';

class TutorialsScreen extends StatefulWidget {
  const TutorialsScreen({Key? key}) : super(key: key);

  @override
  _TutorialsScreenState createState() => _TutorialsScreenState();
}

class _TutorialsScreenState extends State<TutorialsScreen> {

  final controller = PageController(initialPage: 0,viewportFraction: 1, keepPage: false,);
  // ServiceApi serviceApi = ServiceApi();


  FlickManager? flickManager;

  VideoPlayerController? _videoPlayerController;
  Future<void>? _initializeVideoPlayerFuture;



  int index = 0;

  @override
  void initState() {
    // flickManager = FlickManager(
    //   videoPlayerController:
    //   VideoPlayerController.asset("assets/video.mp4"),
    //   autoPlay: true,
    // );

    controller.addListener(() {
      print(controller.page!.toInt());
      setState(() {
        index = controller.page!.toInt();
      });
    });

    _videoPlayerController = VideoPlayerController.asset(
      'assets/Tutorials/Bust.m4v',
    );
    _initializeVideoPlayerFuture = _videoPlayerController!.initialize();

    _videoPlayerController!.setLooping(false);
    super.initState();
    _videoPlayerController!.play();

  }

  @override
  void dispose() {
    // flickManager!.dispose();
    _videoPlayerController!.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final pages = [
      Stack(
        children: [

          Positioned(
            bottom: 120,
            child: Container(
              width: MediaQuery.of(context).size.width,
              child: Column(
                children: [
                  Text('title1',style: TextStyle(fontSize: 22,fontWeight: FontWeight.w600,color: CustomColors.MainColor),),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('tutorial1',textAlign: TextAlign.center,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: CustomColors.black),),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      Stack(
        children: [

          Positioned(
            bottom: 120,
            child: Container(
              width: MediaQuery.of(context).size.width,
              child: Column(
                children: [
                  Text('title2',style: TextStyle(fontSize: 22,fontWeight: FontWeight.w600,color: CustomColors.MainColor),),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('tutorial2',textAlign: TextAlign.center,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: CustomColors.black),),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      Stack(
        children: [

          Positioned(
            bottom: 120,
            child: Container(
              width: MediaQuery.of(context).size.width,
              child: Column(
                children: [
                  Text('title3',style: TextStyle(fontSize: 22,fontWeight: FontWeight.w600,color: CustomColors.MainColor),),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('tutorial3',textAlign: TextAlign.center,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: CustomColors.black),),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      Stack(
        children: [

          Positioned(
            bottom: 120,
            child: Container(
              width: MediaQuery.of(context).size.width,
              child: Column(
                children: [
                  Text('title4',style: TextStyle(fontSize: 22,fontWeight: FontWeight.w600,color: CustomColors.MainColor),),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('tutorial4',textAlign: TextAlign.center,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: CustomColors.black),),
                  ),
                ],
              ),
            ),
          ),

        ],
      ),
      GestureDetector(
        onPanUpdate: (details) {
          // Swiping in right direction.
          if (details.delta.dx > 0) {
            Navigator.of(context).push(MaterialPageRoute(builder: (context)=>WelcomeScreen()));
          }

          // Swiping in left direction.
          if (details.delta.dx < 0) {

          }
        },
        child: Stack(
          children: [

            Positioned(
              bottom: 120,
              child: Container(
                width: MediaQuery.of(context).size.width,
                child: Column(
                  children: [
                    Text('title5',style: TextStyle(fontSize: 22,fontWeight: FontWeight.w600,color: CustomColors.MainColor),),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('tutorial5',textAlign: TextAlign.center,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: CustomColors.black),),
                    ),
                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    ];
    return WillPopScope(
      onWillPop: (){
        // Navigator.pushAndRemoveUntil(
        //     context,
        //     MaterialPageRoute(
        //         builder: (context) => LanguageScreen()), (Route<dynamic> route) => false);

        return Future.value(false);
      },
      child: Scaffold(
          backgroundColor: CustomColors.white,

          body:  SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Container(
                //   height: MediaQuery.of(context).size.width*2/3,
                //
                //   child: FlickVideoPlayer(
                //       flickManager: flickManager!
                //   ),),

                // _videoPlayerController!.value.isInitialized?
                Container(
                    height: MediaQuery.of(context).size.width*2/3,
                child: VideoPlayer(_videoPlayerController!),
                ),
                //     :Container(
                //     height: MediaQuery.of(context).size.width*2/3,
                //   color: CustomColors.MainColor,
                // ),

                Container(
                  height: MediaQuery.of(context).size.width/2,
                  child: PageView.builder(
                    controller: controller,
                    itemCount: pages.length,

                    itemBuilder: (_, index) {
                      return pages[index];
                    },
                  ),
                ),
                // Center(
                //   child: SmoothPageIndicator(
                //     controller: controller,
                //     count: pages.length,
                //     onDotClicked: (i){
                //       controller.animateToPage(i, duration: Duration(milliseconds: 800), curve: Curves.easeIn);
                //     },
                //
                //     effect: WormEffect(
                //         dotHeight: 10,
                //         dotWidth: 10,
                //         type: WormType.thin,
                //         dotColor: CustomColors.white,
                //         activeDotColor: CustomColors.black
                //       // strokeWidth: 5,
                //     ),
                //   ),
                // ),
                // Positioned(
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //       children: [
                //         Padding(
                //           padding: const EdgeInsets.symmetric(vertical: 40.0,horizontal: 12),
                //           child: GestureDetector(
                //             onTap: ()async{
                //               Navigator.pushAndRemoveUntil(
                //                   context,
                //                   MaterialPageRoute(
                //                       builder: (context) => LanguageScreen()), (Route<dynamic> route) => false);                        },
                //             child: Container(
                //               padding: EdgeInsets.symmetric(horizontal:12,vertical: 8),
                //               decoration: BoxDecoration(
                //                 border: Border.all(
                //                   color: CustomColors.white,
                //                 ),
                //                 borderRadius: BorderRadius.circular(12),
                //               ),
                //               child: Text('Back'.tr(),style: TextStyle(fontSize: 12,color: CustomColors.white),),
                //             ),
                //           ),
                //         ),
                //         Padding(
                //           padding: const EdgeInsets.symmetric(vertical: 40.0,horizontal: 12),
                //           child: GestureDetector(
                //             onTap: ()async{
                //               await serviceApi.saveTutorials();
                //               Navigator.of(context).push(MaterialPageRoute(builder: (context)=>LoginTypeScreen()));
                //             },
                //             child: Container(
                //               padding: EdgeInsets.symmetric(horizontal:12,vertical: 8),
                //               decoration: BoxDecoration(
                //                 border: Border.all(
                //                   color: CustomColors.white,
                //                 ),
                //                 borderRadius: BorderRadius.circular(12),
                //               ),
                //               child: Text('Skip'.tr(),style: TextStyle(fontSize: 12,color: CustomColors.white),),
                //             ),
                //           ),
                //         ),
                //       ],
                //     )
                // ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: index < 4?
                  Container(
                    width: MediaQuery.of(context).size.width,
                    child: Center(
                        child: GestureDetector(

                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 26.0,vertical: 2),
                            child: Container(

                              height: MediaQuery.of(context).size.width/8,
                              alignment: Alignment.center,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              width: MediaQuery.of(context).size.width*0.9,
                              decoration: BoxDecoration(
                                color: CustomColors.MainColor,
                                border: Border.all(
                                  color: CustomColors.white,
                                ),
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Text('Next',style: TextStyle(fontSize: 12,color: CustomColors.white),),
                            ),
                          ),

                          onTap: (){


                            setState(() {
                            });
                            controller.animateToPage(index+1, duration: Duration(milliseconds: 150), curve: Curves.easeIn);
                          },
                        )
                    ),
                  ):
                  Container(
                    width: MediaQuery.of(context).size.width,
                    child: Center(
                        child: CustomButton(
                          text: 'Get started',
                          // color: CustomColors.white,
                          onPressed: (){
                            Navigator.of(context).push(MaterialPageRoute(builder: (context)=>WelcomeScreen()));
                          },
                        )
                    ),
                  ),
                ),



              ],
            ),
          )),
    );
  }

// @override
// Widget build(BuildContext context) {
//   final pageList = [
//     PageModel(
//         color: const Color(0xFF678FB4),
//         heroImagePath: 'assets/home.png',
//         title: Text('Request Ride',
//             style: TextStyle(
//               fontWeight: FontWeight.w800,
//               color: Colors.white,
//               fontSize: 34.0,
//             )),
//         body: Text('Request a ride get picked up by a near by community driver',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18.0,
//             )),
//       icon: Icon(
//         Icons.search,
//         color: const Color(0xFF9B90BC),
//       ),
//     ),
//     PageModel(
//         color: const Color(0xFF65B0B4),
//         heroImagePath: 'assets/home.png',
//         title: Text('Confirm Your Driver',
//             style: TextStyle(
//               fontWeight: FontWeight.w800,
//               color: Colors.white,
//               fontSize: 34.0,
//             )),
//         body: Text(
//             'Huge drivers network helps you find comfortable, safe and cheap ride',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18.0,
//             )),
//       icon: Icon(
//         Icons.check_circle,
//         color: const Color(0xFF9B90BC),
//       ),      ),
//     // SVG Pages Example
//     PageModel(
//         color: const Color(0xFF678FB4),
//         heroImagePath: 'assets/home.png',
//         title: Text('Track your ride',
//             style: TextStyle(
//               fontWeight: FontWeight.w800,
//               color: Colors.white,
//               fontSize: 34.0,
//             )),
//         body: Text('Know your driver in advance and be able to view current location in real time on the map',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18.0,
//             )),
//       icon: Icon(
//         Icons.delivery_dining,
//         color: const Color(0xFF9B90BC),
//       ),
//     ),
//     PageModel(
//         color: const Color(0xFF65B0B4),
//         heroImagePath: 'assets/home.png',
//         title: Text('Rate your driver',
//             style: TextStyle(
//               fontWeight: FontWeight.w800,
//               color: Colors.white,
//               fontSize: 34.0,
//             )),
//         body: Text(
//             'You can rate your driver and write your review after the ride is completed',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18.0,
//             )),
//       icon: Icon(
//         Icons.star_rate,
//         color: const Color(0xFF9B90BC),
//       ),
//     ),
//
//   ];
//   return Scaffold(
//     body: FancyOnBoarding(
//       doneButtonText: "Done",
//       skipButtonText: "Skip",
//       pageList: pageList,
//       onDoneButtonPressed: () =>
//           Navigator.of(context).push(MaterialPageRoute(builder: (context)=>LoginScreen())),
//       onSkipButtonPressed: () =>
//           Navigator.of(context).push(MaterialPageRoute(builder: (context)=>LoginScreen())),
//           // Navigator.of(context).push(MaterialPageRoute(builder: (context)=>TestScreen())),
//     ),
//   );
// }
}

class RadioGroup extends StatefulWidget {
  final List<String>? titles;

  final ValueChanged<int>? onIndexChanged;

  const RadioGroup({Key? key, this.titles, this.onIndexChanged})
      : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return  _RadioGroupState();
  }
}

class _RadioGroupState extends State<RadioGroup> {
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    List<Widget> list = [];
    for (int i = 0; i < widget.titles!.length; ++i) {
      list.add(((String title, int index) {
        return  Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Radio<int>(
                value: index,
                groupValue: _index,
                onChanged: (index) {
                  setState(() {
                    _index = index!;
                    widget.onIndexChanged!(_index);
                  });
                }),
            Text(title)
          ],
        );
      })(widget.titles![i], i));
    }

    return new Wrap(
      children: list,
    );
  }
}
