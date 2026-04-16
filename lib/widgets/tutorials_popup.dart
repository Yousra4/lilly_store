import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:video_player/video_player.dart';

class TutorialsVideoScreen extends StatefulWidget {
  final String? type;
  final String? link;
  const TutorialsVideoScreen({Key? key,this.type,this.link}) : super(key: key);

  @override
  State<TutorialsVideoScreen> createState() => _TutorialsVideoScreenState();
}

class _TutorialsVideoScreenState extends State<TutorialsVideoScreen> {
  VideoPlayerController? _videoPlayerController;
  Future<void>? _initializeVideoPlayerFuture;


  @override
  void initState() {
    // flickManager = FlickManager(
    //   videoPlayerController:
    //   VideoPlayerController.asset("assets/video.mp4"),
    //   autoPlay: true,
    // );


    if(widget.link!=null){
      _videoPlayerController = VideoPlayerController.asset(
        widget.link!,
      );
    }else{
      _videoPlayerController = VideoPlayerController.asset(
        'assets/Tutorials/Shoulder.mp4',
      );
    }


    _initializeVideoPlayerFuture = _videoPlayerController!.initialize();

    _videoPlayerController!.setLooping(false);
    super.initState();
    _videoPlayerController!.play();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft
    ]);

  }

  @override
  void dispose() {
    // flickManager!.dispose();
    _videoPlayerController!.dispose();
    super.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp
    ]);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MediaQuery.of(context).orientation != Orientation.landscape?CustomColors.black.withOpacity(0.1):CustomColors.black,
      body: Container(
        color: CustomColors.black.withOpacity(0.1),

        child: Column(
          children: [
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.1),))),
            MediaQuery.of(context).orientation != Orientation.landscape?Container(
              color: CustomColors.black.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  padding: const EdgeInsets.all(8.0),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: CustomColors.white,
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
                              child: Icon(Icons.close,color: CustomColors.MainColor,),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text('how to measure your ${widget.type!}?',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400,color: CustomColors.black),),
                      ),
                      IntrinsicHeight(
                        child: Container(
                          width: MediaQuery.of(context).size.width-36,
                          height: (MediaQuery.of(context).size.width-36)*480/853,
                          child: VideoPlayer(_videoPlayerController!),
                        ),
                      ),
                      SizedBox(
                        height: 16,
                      )
                    ],
                  ),
                ),
              ),
            ):IntrinsicHeight(
              child: Container(
                width: MediaQuery.of(context).size.width-100,
                height: (MediaQuery.of(context).size.width-100)*480/853,
                child: VideoPlayer(_videoPlayerController!),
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
}

