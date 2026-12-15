import 'package:flutter/cupertino.dart';


class WidgetUpdater extends ChangeNotifier {
  bool isLoading = false;

  void enableLoader(){
    isLoading = true;
    notifyListeners();
  }

  void disableLoader(){
    isLoading = false;
    notifyListeners();
  }

  void update (){
    notifyListeners();
  }

}

class UpdateWidget extends ChangeNotifier {
  bool isLoading = false;
  bool isPhotoSaved = false;
  bool isTimeout= false;

  void setTimeOut(bool value){
    isTimeout = value;
    notifyListeners();
  }

  void enableLoader(){
    isLoading = true;
    notifyListeners();
  }

  void disableLoader(){
    isLoading = false;
    notifyListeners();
  }

  void update (){
    notifyListeners();
  }

}