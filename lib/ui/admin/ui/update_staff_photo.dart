import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:dio/dio.dart' as mp;
import 'package:face_punch/core/database/repositories/employee_repository.dart';
import 'package:face_punch/core/network/api_provider.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/widget_updater.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';

class ConfigureStaffScreen extends StatefulWidget {
  final String staffName;
  final String staffId;
  final String staffCode;
  final String staffType;

  const ConfigureStaffScreen({
    super.key,
    required this.staffName,
    required this.staffId,
    required this.staffCode,
    required this.staffType,
  });

  @override
  State<ConfigureStaffScreen> createState() => _ConfigureStaffScreenState();
}

class _ConfigureStaffScreenState extends State<ConfigureStaffScreen> {
  CameraController? _controller;
  bool isCameraReady = false;
  late FaceDetector _faceDetector;
  File? imageFile;
  late Interpreter interpreter;
  List<double>? emb;
  UpdateWidget updateWidget = UpdateWidget();
  bool isUploading = false;
  bool isTaking = false;
  bool _isDetecting = false;
  List<Face> faces = [];
  Timer? _timer;
  bool isShowBox = false;
  int captureIndex = 0;

  @override
  void initState() {
    super.initState();
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: false,
        enableClassification: true,
        performanceMode: FaceDetectorMode.fast,
      ),
    );
    initCamera();
  }


  void startCheckingFace() {
    _timer = Timer.periodic(Duration(milliseconds: 1000), (timer) {
      if (mounted)
      {
        if(imageFile==null)
          {
            if(!isTaking) {
              _captureIfFaceCentered();
            }
          }

      }
    });
  }

  void stopCheckingFace() {
    _timer?.cancel();
  }

  Future<void> _captureIfFaceCentered() async {

    if (!_controller!.value.isInitialized || _isDetecting) return;

    _isDetecting = true;

    try{

      XFile file = await _controller!.takePicture();
      final inputImage = InputImage.fromFilePath(file.path);

      // Detect faces
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isNotEmpty) {

        final face = faces.first;
        final box = face.boundingBox;

        if(box.left>20 && box.top>20 && box.height>220 && box.width>220)
        {


         double height = box.height;
         double width = box.width;

          if((height - width).abs() < 20 && box.bottom<600)
          {
            isShowBox = true;
            updateWidget.update();
          } else {
            isShowBox = false;
            updateWidget.update();
          }
        } else {
          isShowBox = false;
          updateWidget.update();
        }
      } else {
        isShowBox = false;
        updateWidget.update();
      }
    }catch(e){
      print(e);
    }
    _isDetecting = false;
  }

  Future<void> initCamera() async {
    final cameras = await availableCameras();
    _controller = CameraController(cameras.last, ResolutionPreset.medium, enableAudio:false,  imageFormatGroup: ImageFormatGroup.yuv420,  );

    await _controller!.initialize();

    isCameraReady = true;

    interpreter = await Interpreter.fromAsset('assets/mobilefacenet.tflite');

    if(_controller!=null)
      {
        startCheckingFace();
      }

    setState(() {

    });

  }

  Future<File> takeNonMirroredPhoto(XFile rawPhoto) async {

    bool isFront = _controller!.description.lensDirection == CameraLensDirection.front;

    File file = File(rawPhoto.path);

    if (isFront) {
      // Read image bytes
      Uint8List bytes = await file.readAsBytes();
      img.Image? original = img.decodeImage(bytes);

      if (original != null) {
        // Flip horizontally (fix mirror)
        img.Image flipped = img.flipHorizontal(original);

        // Save again
        File newFile = await file.writeAsBytes(img.encodeJpg(flipped));
        return newFile;
      }
    }
    return file;
  }

  Future<void> takePhoto() async {
    if (!_controller!.value.isInitialized || isTaking) return;

    isTaking = true;
    updateWidget.update();
    XFile? rawfile;
    try{
      rawfile = await _controller?.takePicture();
    }
    catch (e){
      if(captureIndex< 2){
        captureIndex++;
        Future.delayed(Duration(milliseconds: 300), () {
          takePhoto();
        });
      }
      print(e);
    }

    if(rawfile!=null)
      {

        final inputImage = InputImage.fromFilePath(rawfile.path);
        // Detect faces
        final faces = await _faceDetector.processImage(inputImage);

        try{
          if (faces.isNotEmpty) {
            final face = faces.first;
            final box = face.boundingBox;

            if(box.left>20 && box.top>20 && box.height>170 && box.width>170)
            {

            emb = await pickPhotoAndGetEmbeddingNew(rawfile);

            File flipPhoto = await takeNonMirroredPhoto(rawfile);

            setState(() {
               imageFile = flipPhoto;
             });

            } else {
              showMessage("Face is not Align Center");
            }
          } else {
            showMessage("No Face is Detected");
          }
        }catch(e){
          print(e);
        }

      }
    isTaking = false;
    updateWidget.update();
  }

  Future<List<double>?> pickPhotoAndGetEmbeddingNew(XFile photo) async {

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
    return await getFaceEmbedding(cropped);
  }

  Future<List<double>> getFaceEmbedding(img.Image face) async {
    // Convert face to Float32List
    final input = imageToInput(face).reshape([1, 112, 112, 3]); // 4D input

    // Get output shape dynamically from model
    final outputShape = interpreter.getOutputTensors()[0].shape; // e.g., [1, 192]
    final outputSize = outputShape.reduce((a, b) => a * b);

    // Allocate output buffer
    final output = List.filled(outputSize, 0.0).reshape(outputShape);

    // Run interpreter
    interpreter.run(input, output);

    // Return embedding as List<double>
    return List<double>.from(output[0]);
  }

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


  Future<XFile?> convertJpgToWebp(File jpgFile) async {
    try {
      // Generate output path automatically
      final dir = jpgFile.parent.path;
      final name = jpgFile.uri.pathSegments.last.split('.').first;
      final outputPath = "$dir/$name.webp";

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


  Future<void> updateEmployeeData() async {
    if (imageFile == null) {
      showMessage('Please select an employee photo');
      return;
    }

    if (emb == null) {
      showMessage('Face embedding not found');
      return;
    }

    try {
      isUploading = true;
      updateWidget.update();

      // Convert image to WebP
      final XFile? xfile = await convertJpgToWebp(imageFile!);

      // Choose converted image or original image
      final File sourceFile = File(xfile?.path ?? imageFile!.path);

      // Save photo locally
      final directory = await getApplicationDocumentsDirectory();

      final photoDirectory = Directory(
        '${directory.path}/employee_photos',
      );

      if (!await photoDirectory.exists()) {
        await photoDirectory.create(recursive: true);
      }

      final fileName =
          '${widget.staffId}_${DateTime.now().millisecondsSinceEpoch}.webp';

      final savedPath = '${photoDirectory.path}/$fileName';

      await sourceFile.copy(savedPath);

      // Update employee in SQLite
      final result = await EmployeeRepository.updateEmployee(
        data: {
          'photo': savedPath,
          'photo_value': emb.toString(),
        },
        id: int.parse(widget.staffId),
      );

      if (result > 0) {
        showMessage('Employee photo updated successfully');

        if (!mounted) return;

        setState(() {
          imageFile = null;
          emb = null;
        });

        Navigator.pop(context);
      } else {
        showMessage('Unable to update employee');
      }
    } catch (e) {
      debugPrint('Update employee error: $e');
      showMessage('Something went wrong: $e');
    } finally {
      isUploading = false;
      updateWidget.update();
    }
  }


  // Future<void> updateEmployeeData() async {
  //   bool isConnected = await hasInternet();
  //   if(!isConnected){
  //     return;
  //   }
  //
  //   XFile? xfile = await convertJpgToWebp(imageFile!);
  //
  //   Map<String, dynamic> requestBody = {};
  //   requestBody['uid'] = GlobalVars.userId;
  //   requestBody['emp_id'] = widget.staffId;
  //   requestBody['PhotoValue'] = emb.toString();
  //
  //   if(xfile!=null){
  //     requestBody['photo'] = await mp.MultipartFile.fromFile(xfile.path, filename: xfile.path.split('/').last);
  //   } else {
  //     requestBody['photo'] = await mp.MultipartFile.fromFile(imageFile!.path, filename: imageFile!.path.split('/').last);
  //   }
  //   var data ={};
  //
  //   // data = await ApiProvider.createServerRequest(requestBody:requestBody, apiUrl: '');
  //
  //   if(data["error"])
  //     {
  //       showMessage(data["msg"]);
  //       setState(() {
  //         imageFile = null;
  //         emb = null;
  //       });
  //       Navigator.pop(context);
  //     }
  //
  //   isUploading = false;
  //   updateWidget.update();
  // }

  @override
  void dispose() {
    _controller?.dispose();
    stopCheckingFace();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "Configure Staff",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        leadingWidth: 40,
        elevation: 0,
      ),

      body: Stack(
        children: [
          // Camera Preview
          if(imageFile!=null)
            Image.file(File(imageFile!.path))
          else
          if (isCameraReady)
            Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: CameraPreview(_controller!),
            )
          else
            const Center(child: CircularProgressIndicator()),

          SizedBox(
            height: MediaQuery.of(context).size.height - 300,
            width: MediaQuery.of(context).size.width,
            child: ListenableBuilder(
              listenable: updateWidget,
              builder: (context, _) {
                return IgnorePointer(
                  child: CustomPaint(
                    painter: FramePainter3(
                      color: isShowBox
                          ? Colors.green
                          : Colors.white70,
                    ),
                    size: Size.infinite,
                  ),
                );
              },
            ),
          ),

          // Corner Overlay


          // Bottom White Card
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.only(bottom: 20, top: 0, left: 10, right: 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    imageFile!=null?
                    ListenableBuilder(listenable: updateWidget,
                          builder: (context,_){
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0, bottom: 6),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: isUploading? Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SizedBox(
                                      height: 26,
                                      width: 26,
                                      child: CircularProgressIndicator()),
                                ): SizedBox(
                                      height: 36,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12), // 👈 round corners
                                          ),
                                          padding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
                                        ),
                                        onPressed: () {

                                          isUploading = true;
                                          updateWidget.update();
                                          updateEmployeeData();

                                          // Capture logic here
                                        },
                                        child: Text( "Upload", style: GoogleFonts.roboto(color: Colors.white),),
                                      ),
                                    ),
                              ),
                            );
                          }):SizedBox(height: 20,),

                    Text("चेहरा कैमरे के सेंटर में रखें, क्लोज-अप लें, और ध्यान रहे कि चेहरे के पीछे से कोई रोशनी न आए। रोशनी हमेशा सामने से हो, आँखें खुली रखें, और चेहरा ही साफ से कैप्चर हो।", style:GoogleFonts.roboto(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.w500),),

                    Text(
                      "${widget.staffName} (${widget.staffCode})",
                      style:
                      GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 18),
                    ),

                    const SizedBox(height: 18),
            
                    Row(
                      children: [
                        SizedBox(width: 16,),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 0.5,
                              backgroundColor: Colors.grey.shade50,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14), // 👈 round corners
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Go Back"),
                          ),
                        ),
                        SizedBox(width: 16,),
            
                        ListenableBuilder(listenable: updateWidget,
                            builder: (context, _){
                              return Expanded(
                                child:  ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0.5,
                                    backgroundColor: imageFile!=null? primaryAppColor: isShowBox? primaryAppColor:Colors.grey.shade200,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14), // 👈 round corners
                                    ),
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  onPressed: () {
                                    if(imageFile!=null)
                                    {
                                      setState(() {
                                        imageFile = null;
                                        emb = null;
                                      });
                                    } else {
                                      if(!isTaking)
                                      {
                                        if(isShowBox)
                                          {
                                            captureIndex = 0;
                                            takePhoto();
                                          }
                                      }
                                    }
                                    // Capture logic here
                                  },
                                  child: isTaking? SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      )): Text( imageFile!=null? "Retake Photo":"Take Photo", style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.w500),),
                                ),
                              );
            
                            }),
            
                        SizedBox(width: 16,),
            
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FramePainter3 extends CustomPainter {
  final Color color;

  FramePainter3({this.color = Colors.white70});

  @override
  void paint(Canvas canvas, Size size) {
    const double cornerSize = 46;
    const double strokeWidth = 8;
    const double paddingWidth = 40;
    const double paddingHeight = 70;
    const double bottomPadding = 80;
    const double radius = 12;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final left = paddingWidth;
    final top = paddingHeight;
    final right = size.width - paddingWidth;
    final bottom = size.height - bottomPadding;

    final double pi = 3.141592653589793;

    // Top-left
    canvas.drawArc(
      Rect.fromLTWH(left, top, radius * 2, radius * 2),
      pi,
      pi / 2,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(left + radius, top),
      Offset(left + cornerSize, top),
      paint,
    );
    canvas.drawLine(
      Offset(left, top + radius),
      Offset(left, top + cornerSize),
      paint,
    );

    // Top-right
    canvas.drawArc(
      Rect.fromLTWH(right - radius * 2, top, radius * 2, radius * 2),
      -pi / 2,
      pi / 2,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(right - cornerSize, top),
      Offset(right - radius, top),
      paint,
    );
    canvas.drawLine(
      Offset(right, top + radius),
      Offset(right, top + cornerSize),
      paint,
    );

    // Bottom-left
    canvas.drawArc(
      Rect.fromLTWH(left, bottom - radius * 2, radius * 2, radius * 2),
      pi / 2,
      pi / 2,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(left, bottom - cornerSize),
      Offset(left, bottom - radius),
      paint,
    );
    canvas.drawLine(
      Offset(left + radius, bottom),
      Offset(left + cornerSize, bottom),
      paint,
    );

    // Bottom-right
    canvas.drawArc(
      Rect.fromLTWH(right - radius * 2, bottom - radius * 2, radius * 2, radius * 2),
      0,
      pi / 2,
      false,
      paint,
    );
    canvas.drawLine(
      Offset(right - cornerSize, bottom),
      Offset(right - radius, bottom),
      paint,
    );
    canvas.drawLine(
      Offset(right, bottom - cornerSize),
      Offset(right, bottom - radius),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant FramePainter3 oldDelegate) {
    return oldDelegate.color != color;
  }
}

