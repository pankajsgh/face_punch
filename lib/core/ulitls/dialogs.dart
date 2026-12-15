import 'package:face_punch/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> showSuccessDialog(
    BuildContext context, {
      String title = "Success",
      String message = "Task updated successfully!",
    })
{
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check),

              const SizedBox(height: 15),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text("OK"),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class AppDialog extends StatelessWidget{
  final String b1Text, b2Text,  description;
  final VoidCallback b1Action, b2Action;
  String? icon;

  AppDialog(this.description, this.b1Text, this.b2Text, this.b1Action, this.b2Action, {this.icon});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 0,
      backgroundColor: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          if(icon!=null)

            Image.asset(icon!, width: 40.0,
              height: 40.0,),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [Expanded(child: Align(alignment: Alignment.center, child: Text(description, style: const TextStyle(fontSize: 14), textAlign: TextAlign.center,)))],),
          ),
          const SizedBox(height: 25,),
          Padding(padding: const EdgeInsets.all(7.0), child: Row(
            children: [
              if(b1Text!='0')
                Expanded(child: InkWell(onTap: b1Action, child: Container(
                  decoration: ShapeDecoration(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(width: 0.4, color: primaryAppColor),
                        borderRadius: BorderRadius.circular(18),)
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Text(b1Text, style: TextStyle(color: primaryAppColor),)],
                  ),),)),
              const SizedBox(width: 3.0,),
              Expanded(child: InkWell(onTap: b2Action, child: Container(
                decoration: ShapeDecoration(
                    color: primaryAppColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),)
                ),
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Text(b2Text, style: const TextStyle(color: Colors.white),)],
                ),),)),
            ],
          ),),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

}

showUpdateDialog({required BuildContext context, required String latestVersion}) {

  showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(onWillPop: ()=> Future.value(false), child: AppDialog(
            'You are using the old version of this App. Please update your app to $latestVersion to continue', '0', 'OK', () {}, () {
          SystemNavigator.pop();
        }));
      });
}