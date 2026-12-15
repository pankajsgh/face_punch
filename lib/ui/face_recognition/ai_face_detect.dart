import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:face_punch/core/network/api_provider.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/toast.dart';
import 'package:face_punch/core/widget/widget_updater.dart';
import 'package:face_punch/ui/face_recognition/data/attendance_local_storage.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:location/location.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:dio/dio.dart' as mp;
import 'custom_camera_view.dart';
import 'package:audioplayers/audioplayers.dart';


class AiDetectorExample extends StatefulWidget {
  final List<EmployeePhotoValItem> employeePhotoValList;
  const AiDetectorExample({required this.employeePhotoValList});
  @override
  State<AiDetectorExample> createState() => _FaceDetectorExampleState();
}

class _FaceDetectorExampleState extends State<AiDetectorExample> {

  final picker = ImagePicker();
  late Interpreter interpreter;
  List<double>? emb1;
  File? captureImage;
  InputImage? inputImage;
  double matchPercent =0.0;
  bool isMatch = false;
  UpdateWidget updateWidget = UpdateWidget();
  bool isCaptured = false;
  var empId = "";
  final Location locationTracker = Location();
  LocationData? currentLatLong;
  bool isPunchAttendance= false;
  String punchInPhoto = "";
  String lastPunchId = "";
  String employeeName ="";
  bool _isPopupOpen = false;
  bool isMatched = false;
  final player = AudioPlayer();

  @override
  void initState() {
    loadModel();
    getLatLong();
    SystemChannels.lifecycle.setMessageHandler((message) async {
      if (message == 'AppLifecycleState.paused') {
        if (_isPopupOpen && Navigator.canPop(context)) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      }
      return null;
    });
    super.initState();
  }


  Future<void> getLatLong() async {
    currentLatLong = await locationTracker.getLocation();
    setState(() {

        });
  }


  Future<XFile?> convertJpgToWebp(File jpgFile) async {
    try {

      if (!await jpgFile.exists()) {
        return null;
      }
      final dir = jpgFile.parent.path;
      final name = jpgFile.uri.pathSegments.last.split('.').first;

      final outputPath = "$dir/${DateTime.now().millisecondsSinceEpoch}.webp";

      final result = await FlutterImageCompress.compressAndGetFile(
        jpgFile.path,
        outputPath,
        format: CompressFormat.webp,
        quality: 80,
      );
      return result; // File if success, null if failed
    } catch (e) {
      print("Error converting to WebP: $e");
      return null;
    }
  }

  // void addEmployeeAttendance(BuildContext context, File imageFile, String employeeId) async {
  //   isPunchAttendance = true;
  //   bool isConnected = await hasInternet();
  //   if(!isConnected){
  //     isPunchAttendance = false;
  //     showMessage("No Internet Connection", type:  ToastType.error);
  //     return;
  //   }
  //
  //   updateWidget.update();
  //   Map<String, dynamic> requestBody = {};
  //   requestBody['uid'] = employeeId;
  //   requestBody['login_id'] = GlobalVars.userId;
  //   requestBody['device_id'] = GlobalVars.deviceId;
  //   requestBody['App_Version'] = GlobalVars.appVersion;
  //   requestBody['latitude']= "${currentLatLong!.latitude}";
  //   requestBody['longitude']= "${currentLatLong!.longitude}";
  //
  //   Map<String, dynamic> data ={};
  //
  //   if(GlobalVars.isOffline)
  //     {
  //       // data = await ApiProvider.getDummyAttendanceResponse(employeeId);
  //     } else {
  //       // data = await ApiProvider.createAttendanceEmploy(requestBody);
  //   }
  //
  //   if (data.isEmpty) {
  //     showMessage("Internet Error", type: ToastType.error);
  //     Future.delayed(Duration(milliseconds: 800), (){
  //       isPunchAttendance = false;
  //       updateWidget.update();
  //     });
  //     return;
  //   }
  //   if(data["error"]==true)
  //   {
  //     data["name"] =  "${data["name"]} \n (${data["empl_Code"]})";
  //     lastPunchId = employeeId;
  //
  //     if(data["Photo"]!=null) {
  //      punchInPhoto =  data["Photo"];
  //     }
  //
  //     if(data["AttId"]!=null && data["AttType"]!=null){
  //       XFile? xfile = await convertJpgToWebp(imageFile);
  //          if(xfile!=null){
  //         requestBody['photo'] = await mp.MultipartFile.fromFile(xfile.path, filename: xfile.path.split('/').last);
  //       } else {
  //         requestBody['photo'] = await mp.MultipartFile.fromFile(imageFile.path, filename: imageFile.path.split('/').last);
  //       }
  //
  //       String imagePath ='';
  //
  //       if(GlobalVars.isOffline)
  //         {
  //           imagePath = await saveImageLocally(id: data["AttId"], imagePath:xfile!=null? xfile.path:imageFile.path, type: 'employee_attendance');
  //         }
  //
  //       showAttendanceDialog(context, mapData:data, uploadImage: imagePath).then((value){
  //         resetAll();
  //       });
  //     }
  //
  //   }  else {
  //     if(data["msg"]!=null)
  //       {
  //         showMessage(data["msg"]);
  //       }
  //     isPunchAttendance = false;
  //     updateWidget.update();
  //   }
  //   return null;
  // }



  Future<void> addEmployeeAttendance(
      BuildContext context,
      String employeeId,
      File imageFile, {
        required String employeeName,
        required String designation,
      }) async {
    if (isPunchAttendance) return;

    isPunchAttendance = true;
    updateWidget.update();

    String imagePath = '';

    try {
      final requestBody = <String, dynamic>{
        'uid': employeeId,
        'login_id': GlobalVars.userId,
        'device_id': GlobalVars.deviceId,
        'App_Version': GlobalVars.appVersion,
        'latitude': '${currentLatLong?.latitude ?? ''}',
        'longitude': '${currentLatLong?.longitude ?? ''}',
      };

      final XFile? xfile = await convertJpgToWebp(imageFile);
      final File uploadFile = File(xfile?.path ?? imageFile.path);

      Map<String, dynamic> data = {};

      if (GlobalVars.isOffline) {
        imagePath = await saveImageLocally(
          id: '${employeeId}_${DateTime.now().millisecondsSinceEpoch}',
          imagePath: uploadFile.path,
          type: 'employee_attendance',
        );

        final result = await AttendanceLocalStorage.markAttendance(
          employeeId: int.parse(employeeId),
          employeeName: employeeName,
          designation: designation,
          photoPath: imagePath,
          markedBy: GlobalVars.userId,
        );

        data = {
          'error': true,
          'name': '$employeeName (${result.employeeCode})',
          'empl_Code': result.employeeCode,
          'AttId': result.id,
          'AttType': result.attType,
          'time': result.time,
          'Photo': result.photoPath,
          'checkin': result.attType == 'IN' ? result.time : '',
          'checkout': result.attType == 'OUT' ? result.time : '',
        };
      } else {

      }

      if (data.isEmpty) {
        showMessage('Internet Error', type: ToastType.error);
        return;
      }

      if (data['error'] == true) {
        data['name'] =
        '${data['name'] ?? employeeName} \n (${data['empl_Code'] ?? employeeId})';

        lastPunchId = employeeId;

        if (data['Photo'] != null &&
            data['Photo'].toString().isNotEmpty) {
          punchInPhoto = data['Photo'];
        }

        if (data['AttId'] != null && data['AttType'] != null) {
          if (!context.mounted) return;

          await showAttendanceDialog(
            context,
            mapData: data,
            uploadImage: imagePath,
          );
        } else {
          showMessage('Attendance response is incomplete');
        }
      } else {
        showMessage(
          data['msg']?.toString() ?? 'Attendance failed',
          type: ToastType.error,
        );
      }
    } catch (e) {
      print('Attendance Error: $e');

      final message = e.toString();

      showMessage(
        message.contains('already completed')
            ? 'Attendance already completed for today.'
            : 'Unable to mark attendance',
        type: ToastType.error,
      );
    } finally {
      isPunchAttendance = false;
      _isPopupOpen = false;
      resetAll();
    }
  }



  void resetAll(){
    emb1 = null;
    captureImage = null;
    isCaptured = false;
    similarity = "";
    employeeName = "";
    matchPercent = 0.0;
    empId = "";
    punchInPhoto = "";
    updateWidget.isPhotoSaved = false;
    isPunchAttendance = false;
    isMatched = false;
    updateWidget.update();
  }


  Future<void> loadModel() async {
    interpreter = await Interpreter.fromAsset('assets/mobilefacenet.tflite');
  }

  @override
  void dispose() {
    super.dispose();
  }

  var similarity ="";


  Float32List imageToInput(img.Image face) {
    final resized = img.copyResize(face, width: 112, height: 112);
    final input = Float32List(1 * 112 * 112 * 3);
    int index = 0;

    for (int y = 0; y < 112; y++) {
      for (int x = 0; x < 112; x++) {
        final pixel = resized.getPixel(x, y); // Pixel object
        input[index++] = (pixel.r.toDouble() - 127.5) / 127.5;
        input[index++] = (pixel.g.toDouble() - 127.5) / 127.5;
        input[index++] = (pixel.b.toDouble() - 127.5) / 127.5;
      }
    }

    return input;
  }


  List<double> getFaceEmbedding(img.Image face)  {
    final input = imageToInput(face).reshape([1, 112, 112, 3]); // 4D input
    final outputShape = interpreter.getOutputTensors()[0].shape; // e.g., [1, 192]
    final outputSize = outputShape.reduce((a, b) => a * b);
    final output = List.filled(outputSize, 0.0).reshape(outputShape);
    interpreter.run(input, output);
    return List<double>.from(output[0]);
  }



  Future<List<double>?> pickPhotoAndGetEmbeddingNew(File photo) async {
    // Detect face
    final inputImage = InputImage.fromFilePath(photo.path);
    final options = FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      performanceMode: FaceDetectorMode.fast,
    );

    final faceDetector = FaceDetector(options: options);

    final faces = await faceDetector.processImage(inputImage);

    if (faces.isEmpty) return null;

    final faceBox = faces.first.boundingBox;
    final bytes = File(photo.path).readAsBytesSync();

    img.Image image = img.decodeImage(bytes)!;
    final cropped = img.copyCrop(
      image,
      x: faceBox.left.toInt(),
      y: faceBox.top.toInt(),
      width: faceBox.width.toInt(),
      height: faceBox.height.toInt(),
    );

    // Get embedding
    return getFaceEmbedding(cropped);
  }

  double cosineSimilarity(List<double> e1, List<double> e2,) {
    double dot = 0.0;
    double normA = 0.0;
    double normB = 0.0;

    if (e1.isEmpty || e2.isEmpty || e1.length != e2.length) {
      print('Invalid vectors: e1=${e1.length}, e2=${e2.length}');
      return 0.0;
    }

    for (int i = 0; i < e1.length; i++) {
      dot += e1[i] * e2[i];
      normA += e1[i] * e1[i];
      normB += e2[i] * e2[i];
    }
    var data = dot / (sqrt(normA) * sqrt(normB));
    return data;
  }

  Future<void> heavyComputation(File file) async {
    updateWidget.update();

    List<double>? embedding;

    try {
      embedding = await pickPhotoAndGetEmbeddingNew(file);
    } catch (e) {
      print('Face embedding error: $e');
      resetAll();
      return;
    }

    if (embedding == null || embedding.isEmpty) {
      resetAll();
      return;
    }

    const double threshold = 0.72;

    double bestSimilarity = 0.0;
    EmployeePhotoValItem? matchedEmployee;

    for (final employee in widget.employeePhotoValList) {
      final employeeEmbedding = employee.photoValue;

      if (employeeEmbedding.isEmpty ||
          employeeEmbedding.length != embedding.length) {
        continue;
      }

      final similarity = cosineSimilarity(
        embedding,
        employeeEmbedding,
      );

      if (similarity > bestSimilarity) {
        bestSimilarity = similarity;
        matchedEmployee = employee;
      }
    }

    if (matchedEmployee == null || bestSimilarity < threshold) {
      isMatch = false;
      similarity = 'Employee Enrollment Not Found ❌';
      updateWidget.update();

      Future.delayed(const Duration(seconds: 1), resetAll);
      return;
    }

    if (matchedEmployee.empId == lastPunchId) {
      isMatch = false;
      similarity = 'Already Punched';
      updateWidget.update();

      Future.delayed(const Duration(seconds: 1), resetAll);
      return;
    }

    empId = matchedEmployee.empId;
    employeeName = matchedEmployee.name;
    matchPercent = bestSimilarity;

    similarity = 'Face Matched: ${matchedEmployee.name}';
    isMatch = true;
    isMatched = true;
    captureImage = file;

    updateWidget.update();
  }

  Future<dynamic> showAttendanceDialog(BuildContext context, {required Map<String, dynamic> mapData, required uploadImage}) async {
    _isPopupOpen = true;

    Timer? dialogTimer;



    Future<bool> waitOneSecond() async {

      Map<String, dynamic> dataUploadPhoto = {};

      try {
        await player.play(AssetSource('sound/notification-attendance.mp3'));
      } catch (e) {
        print("Play failed: $e");
      }

      return true;
    }



    // Auto remove dialog after 2 seconds
    dialogTimer = Timer(const Duration(seconds: 2), () {
      if (_isPopupOpen && context.mounted && Navigator.of(context).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) {
              dialogTimer?.cancel();
              _isPopupOpen = false;
            },
            child: Dialog(
              insetPadding: const EdgeInsets.only(left: 20, right: 20, bottom: 30),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        /// USER IMAGE
                        Padding(
                          padding: const EdgeInsets.only(bottom: 50.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              mapData["Photo"] ?? "",
                              height: 360,
                              width: 300,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.file(
                                  File(mapData["Photo"] ?? ""),
                                  height: 360,
                                  width: 300,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const SizedBox(
                                      height: 360,
                                      width: 300,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),

                        FutureBuilder<bool>(
                          future: waitOneSecond(), // your future function
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: CircularProgressIndicator(strokeWidth: 4,),
                              );
                            }
                            if(snapshot.connectionState == ConnectionState.done)
                            {
                              if(snapshot.data !=null && snapshot.data==true)
                              {
                                return ClipRRect(
                                    borderRadius: BorderRadius.circular(30),
                                    child: Image.asset('assets/animation/success_animation.gif',
                                      opacity: AlwaysStoppedAnimation(0.7),
                                      height: 110, width: 110,));
                              }
                            }
                            return Container(
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(60)
                                ),
                                height: 100, width: 100,
                                child:Column(
                                  children: [
                                    SizedBox(height: 10,),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(60),
                                      child: Image.asset(
                                        "assets/icons/icon_stay.png",// your image
                                        height: 30,
                                        width: 30,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Text("Wait", style: TextStyle(fontSize: 12),)

                                  ],
                                )
                            );
                          },
                        )
                      ],
                    ),

                    const SizedBox(height: 6),
                    /// NAME
                    Text(
                      mapData["name"] ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    if (mapData["checkin"] != null && mapData["checkin"].toString().isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Check In at  ", style: GoogleFonts.roboto(color: Colors.green, fontWeight: FontWeight.w500)),
                          Text("${mapData["checkin"]}", style: GoogleFonts.roboto(fontWeight: FontWeight.w500)),
                        ],
                      )
                    else if (mapData["checkout"] != null && mapData["checkout"].toString().isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Check Out at  ", style: GoogleFonts.roboto(color: Colors.red, fontWeight: FontWeight.w500)),
                          Text("${mapData["checkout"]}", style: GoogleFonts.roboto(fontWeight: FontWeight.w500)),
                        ],
                      ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } finally {
      dialogTimer.cancel();
      _isPopupOpen = false;
    }
  }

  Widget _cameraTimeoutView(double screenHeight, VoidCallback onRestart) {
    return Container(
      width: double.infinity,
      height: screenHeight * 0.56,
      color: const Color(0xFF202B36),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 105,
              width: 105,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.no_photography_rounded,
                size: 52,
                color: Colors.lightBlueAccent,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              "Camera Paused",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 25),
              child: Text(
                "Face detection stopped. Restart the camera to try again.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: onRestart,
              icon: const Icon(Icons.refresh),
              label: const Text("Restart Camera"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attendanceButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 19),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return
    Scaffold(
    backgroundColor: const Color(0xFF101820),
    body: currentLatLong != null
        ? SafeArea(
      child: ListenableBuilder(
        listenable: updateWidget,
        builder: (context, index) {
          final screenHeight = MediaQuery.of(context).size.height;
          return Padding(
            padding: const EdgeInsets.only(
              top: 20,
              left: 16,
              right: 16
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Camera / Captured Image
                  Container(
                    width: double.infinity,
                    // height: screenHeight * 0.6,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xFF202B36),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: captureImage != null
                        ? SizedBox(
                      height:screenHeight * 0.56,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..scale(-1.0, 1.0, 1.0),
                            child: Image.file(
                              captureImage!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                    )
                        : punchInPhoto.isEmpty
                        ? updateWidget.isTimeout
                        ? _cameraTimeoutView(
                      screenHeight,
                          () {
                        updateWidget.isTimeout = false;
                        updateWidget.update();
                      },
                    )
                        : CustomCameraView(
                      callBack: (File file) {heavyComputation(file);},
                      updateWidget: updateWidget,
                    )
                        : const Center(
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white38,
                        size: 55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Similarity result
                  if (similarity.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isMatch
                            ? Colors.green.withValues(alpha: 0.12)
                            : Colors.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isMatch
                              ? Colors.green.withOpacity(0.35)
                              : Colors.red.withOpacity(0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isMatch
                                ? Icons.check_circle
                                : Icons.info_outline,
                            color: isMatch
                                ? Colors.greenAccent
                                : Colors.redAccent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              similarity,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isMatch
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  // Action buttons
                  if (similarity.isNotEmpty)
                    Row(
                      children: [
                        if (punchInPhoto.isEmpty)
                          Expanded(
                            child: _attendanceButton(
                              title: isMatch ? "Try Again" : "Wait...",
                              icon: Icons.refresh,
                              color: primaryAppColor,
                              onTap: resetAll,
                            ),
                          ),

                        if (captureImage != null) ...[
                          if (punchInPhoto.isEmpty)
                            const SizedBox(width: 12),

                          if(empId.isNotEmpty)
                          Expanded(
                            child: _attendanceButton(
                              title: isPunchAttendance
                                  ? "Punching...":
                                  "Confirm",
                              icon: Icons.how_to_reg,
                              color: colorGreenHighlight,
                              onTap: () {
                                if (empId != lastPunchId) {
                                  if (!isPunchAttendance) {
                                    addEmployeeAttendance(
                                      context,
                                      empId,
                                      captureImage!,
                                      designation: '',
                                      employeeName: employeeName,
                                    );
                                  }
                                } else {
                                  Future.delayed(
                                    const Duration(milliseconds: 1000),
                                        () {
                                      resetAll();
                                    },
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ],
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!updateWidget.isTimeout) ...[
                          // STEP 1: CAPTURE FACE
                          _buildStep(
                            title: "Capturing",
                            isCompleted: isCaptured,
                            isActive: !isCaptured,
                          ),
                          // CONNECTING LINE
                          Padding(
                            padding: const EdgeInsets.only(bottom: 22.0),
                            child: Container(
                              width: 60,
                              height: 2,
                              margin: const EdgeInsets.symmetric(horizontal: 10),
                              color: isCaptured
                                  ? Colors.green
                                  : Colors.white24,
                            ),
                          ),

                          // STEP 2: CHECK SIMILARITY
                          _buildStep(
                            title: "Verification",
                            isCompleted: isMatched,
                            isActive: isCaptured && !isMatched,
                          ),
                        ],
                      ],
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    )
        : const Center(
      child: CircularProgressIndicator(
        color: Colors.white,
      ),
    ),
    );
  }

  Widget _buildStep({
    required String title,
    required bool isCompleted,
    required bool isActive,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCompleted)
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 20,
          )
        else if (isActive)
          const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.orange,
            ),
          )
        else
          const Icon(
            Icons.circle_outlined,
            color: Colors.white38,
            size: 20,
          ),

        const SizedBox(width: 6),

        Text(
          title,
          style: TextStyle(
            color: isCompleted
                ? Colors.green
                : isActive
                ? Colors.orange
                : Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
