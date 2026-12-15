import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_punch/core/widget/widget_updater.dart';
import 'package:face_punch/ui/admin/ui/update_staff_photo.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:path_provider/path_provider.dart';
import '../../main.dart';

class CustomCameraView extends StatefulWidget {
  Function callBack;
  UpdateWidget updateWidget;

  CustomCameraView({
    required this.callBack,
    required this.updateWidget,
  });

  @override
  State<CustomCameraView> createState() => _CustomCameraViewState();
}

class _CustomCameraViewState extends State<CustomCameraView> {
  late CameraController _controller;
  bool _isDetecting = false;
  late FaceDetector _faceDetector;
  UpdateWidget localUpdate= UpdateWidget();
  Timer? _timer;
  Timer? _timeoutTimer;
  bool isShowBox = false;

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

    _initCamera();
  }


  void startCheckingFace() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: 200), (timer) {
      if (mounted) {
        if (!widget.updateWidget.isPhotoSaved) {
          _captureIfFaceCentered();
        }
      } else {
        stopCheckingFace();
      }
    });
  }

  void stopCheckingFace() {
    _timer?.cancel();
  }

  // ADDED: Stop detection after 1 minute.
  void startDetectionTimeout() {
    _timeoutTimer?.cancel();

    _timeoutTimer = Timer(Duration(seconds: 30), () {
      if (!mounted) return;
      stopCheckingFace();
      widget.updateWidget.setTimeOut(true);
    });
  }


  Future<void> _initCamera() async {
    _controller = CameraController(
      cameras.last,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _controller.initialize();

    setState(() {});

    Future.delayed(Duration(milliseconds: 200), () {
      if (!mounted) return;  
      startCheckingFace();
      // ADDED: Start 1-minute timeout.
      startDetectionTimeout();
    });
  }

  // Auto capture when face is near center.
  Future<void> _captureIfFaceCentered() async {
    if (!_controller.value.isInitialized || _isDetecting) return;

    _isDetecting = true;
    isShowBox = false;
    localUpdate.update();

    try {
      XFile file = await _controller.takePicture();
      final inputImage = InputImage.fromFilePath(file.path);
      // Detect faces.
      final faces = await _faceDetector.processImage(inputImage);

      if (!mounted) return;

      if (faces.isNotEmpty) {
        final face = faces.first;
        final box = face.boundingBox;

        if (box.left > 20 &&
            box.top > 36 &&
            box.height > 200 &&
            box.width > 200) {

          double height = box.height;
          double width = box.width;
          if ((height - width).abs() < 20 && box.bottom < 600 && box.right<500) {
            if (!widget.updateWidget.isPhotoSaved) {
              isShowBox = true;
              localUpdate.update();
              widget.updateWidget.isPhotoSaved = true;
              widget.callBack(File(file.path));
            }
          }
        }
      }
      localUpdate.update();
    } catch (e) {
      localUpdate.update();
    }
    finally {
      _isDetecting = false;
    }
  }

  @override
  void dispose() {
    // Stop timers first
    _timer?.cancel();
    _timeoutTimer?.cancel();

    _controller.dispose();

    _faceDetector.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return SizedBox(
        height: MediaQuery.of(context).size.height*0.6,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        CameraPreview(_controller),
        Positioned.fill(
          child: ListenableBuilder(
            listenable: localUpdate,
            builder: (context, _) {
              return  IgnorePointer(
                child: CustomPaint(
                  painter: isShowBox? FramePainter3(color:Colors.green):FramePainter3(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}