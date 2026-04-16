import 'package:flutter/material.dart';
import 'package:lili_store/utils/colors.dart';

class ListItem extends StatefulWidget {
  final Color? color;
  final String? title;
  final String? image;
  const ListItem({Key? key,this.color,this.title,this.image}) : super(key: key);

  @override
  State<ListItem> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
                // color: widget.color
            ),
            child: Text(widget.title!,style: TextStyle(fontSize: 12,color: CustomColors.black),),
          ),
          // Container(
          //   padding: EdgeInsets.all(12),
          //   decoration: BoxDecoration(
          //       color: CustomColors.white
          //   ),
          //   child: Text(widget.text!,style:TextStyle(fontSize: 12,color: CustomColors.black,fontWeight: FontWeight.w600,fontFamily: 'Comfortaa-SemiBold'),),
          //
          // ),
        ],
      ),
    );
  }

}

class ListItemText extends StatefulWidget {
  final Color? color;
  final String? title;
  final String? image;
  const ListItemText({Key? key,this.color,this.title,this.image}) : super(key: key);

  @override
  State<ListItem> createState() => _ListItemTextState();
}

class _ListItemTextState extends State<ListItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              // color: widget.color
            ),
            child: Row(
              children: [
                  TextField (
                    decoration: InputDecoration(
                    border: InputBorder.none,
                        hintText: 'Enter Your Name'
                    ),
                    ),

                // Container(
                //   padding: EdgeInsets.all(12),
                //   decoration: BoxDecoration(
                //       color: CustomColors.white
                //   ),
                //   child: Text(widget.text!,style:TextStyle(fontSize: 12,color: CustomColors.black,fontWeight: FontWeight.w600,fontFamily: 'Comfortaa-SemiBold'),),
                //
                // ),
              ],
            ),//Text(widget.title!,style: TextStyle(fontSize: 12,color: CustomColors.black),),
          ),
          // Container(
          //   padding: EdgeInsets.all(12),
          //   decoration: BoxDecoration(
          //       color: CustomColors.white
          //   ),
          //   child: Text(widget.text!,style:TextStyle(fontSize: 12,color: CustomColors.black,fontWeight: FontWeight.w600,fontFamily: 'Comfortaa-SemiBold'),),
          //
          // ),
        ],
      ),
    );
  }

}