import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'models/member_card_sale_logs_entity.dart';

/// Function to open camera in a dialog
Future<void> openCameraWindows({
  required BuildContext context, 
  required MemberCardSaleLogsData memberCardSaleLogsData,
  required double dialogWidth,
  required double dialogHeight,
  required Future<void> Function(MemberCardSaleLogsData) uploadFunction,
  required Widget Function(String text, {Key? key, int? maxLines, double? w}) textBuilder,
  required Widget Function(String text, {VoidCallback? onPressed}) buttonBuilder,
  required Widget Function(double height) verticalSpaceBuilder,
  required Widget Function(double width) horizontalSpaceBuilder,
  String title = '拍照',
}) async {
  await showDialog(
    context: context, 
    builder: (context) {
      return _DraggableDialog(
        title: title,
        width: dialogWidth,
        height: dialogHeight,
        child: CameraWindowsTakePicture(
          memberCardSaleLogsData: memberCardSaleLogsData,
          uploadFunction: uploadFunction,
          textBuilder: textBuilder,
          buttonBuilder: buttonBuilder,
          verticalSpaceBuilder: verticalSpaceBuilder,
          horizontalSpaceBuilder: horizontalSpaceBuilder,
        ),
      );
    },
  );
}

/// Draggable dialog widget
class _DraggableDialog extends StatefulWidget {
  final String title;
  final Widget child;
  final double width;
  final double height;

  const _DraggableDialog({
    required this.title,
    required this.child,
    required this.width,
    required this.height,
  });

  @override
  _DraggableDialogState createState() => _DraggableDialogState();
}

class _DraggableDialogState extends State<_DraggableDialog> {
  Offset position = const Offset(0.0, 0.0);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Stack(
        children: [
          Positioned(
            left: position.dx,
            top: position.dy,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  position = Offset(
                    position.dx + details.delta.dx,
                    position.dy + details.delta.dy,
                  );
                });
              },
              child: Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.of(context).pop(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: widget.child),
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

/// Camera widget for taking pictures
class CameraWindowsTakePicture extends StatefulWidget {
  final MemberCardSaleLogsData memberCardSaleLogsData;
  final Future<void> Function(MemberCardSaleLogsData) uploadFunction;
  final Widget Function(String text, {Key? key, int? maxLines, double? w}) textBuilder;
  final Widget Function(String text, {VoidCallback? onPressed}) buttonBuilder;
  final Widget Function(double height) verticalSpaceBuilder;
  final Widget Function(double width) horizontalSpaceBuilder;

  const CameraWindowsTakePicture({
    Key? key,
    required this.memberCardSaleLogsData,
    required this.uploadFunction,
    required this.textBuilder,
    required this.buttonBuilder,
    required this.verticalSpaceBuilder,
    required this.horizontalSpaceBuilder,
  }) : super(key: key);

  @override
  State<CameraWindowsTakePicture> createState() => _CameraWindowsTakePictureState();
}

class _CameraWindowsTakePictureState extends State<CameraWindowsTakePicture> {
  String _cameraInfo = 'Unknown';
  List<CameraDescription> _cameras = <CameraDescription>[];
  int _cameraIndex = 0;
  int _cameraId = -1;
  bool _initialized = false;
  Size? _previewSize;
  // Default to 720P resolution (medium) and disable audio
  final MediaSettings _mediaSettings = const MediaSettings(
    resolutionPreset: ResolutionPreset.medium,
    fps: 15,
    videoBitrate: 200000,
    audioBitrate: 32000,
    enableAudio: false,
  );
  StreamSubscription<CameraErrorEvent>? _errorStreamSubscription;
  StreamSubscription<CameraClosingEvent>? _cameraClosingStreamSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsFlutterBinding.ensureInitialized();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCameras();
    });
  }

  @override
  void dispose() {
    _disposeCurrentCamera();
    _errorStreamSubscription?.cancel();
    _errorStreamSubscription = null;
    _cameraClosingStreamSubscription?.cancel();
    _cameraClosingStreamSubscription = null;
    super.dispose();
  }

  /// Get available cameras
  Future<void> _fetchCameras() async {
    String cameraInfo;
    List<CameraDescription> cameras = <CameraDescription>[];

    int cameraIndex = 0;
    try {
      cameras = await CameraPlatform.instance.availableCameras();
      if (cameras.isEmpty) {
        cameraInfo = '没有检测到可用摄像头';
      } else {
        cameraIndex = _cameraIndex % cameras.length;
        cameraInfo = '已找到摄像头: ${cameras[cameraIndex].name}';
      }
    } on PlatformException catch (e) {
      cameraInfo = '获取摄像头失败: ${e.code}: ${e.message}';
    }

    if (mounted) {
      setState(() {
        _cameraIndex = cameraIndex;
        _cameras = cameras;
        _cameraInfo = cameraInfo;
      });
      
      // Auto-initialize camera
      if (_initialized) {
        _disposeCurrentCamera();
      }
      _initializeCamera();
    }
  }

  /// Initialize camera
  Future<void> _initializeCamera() async {
    assert(!_initialized);

    if (_cameras.isEmpty) {
      return;
    }

    int cameraId = -1;
    try {
      final int cameraIndex = _cameraIndex % _cameras.length;
      final CameraDescription camera = _cameras[cameraIndex];

      cameraId = await CameraPlatform.instance.createCameraWithSettings(
        camera,
        _mediaSettings,
      );

      // 取消旧的订阅
      _errorStreamSubscription?.cancel();
      _errorStreamSubscription = CameraPlatform.instance.onCameraError(cameraId).listen(_onCameraError);

      // 取消旧的订阅
      _cameraClosingStreamSubscription?.cancel();
      _cameraClosingStreamSubscription = CameraPlatform.instance.onCameraClosing(cameraId).listen(_onCameraClosing);

      final Future<CameraInitializedEvent> initialized = CameraPlatform.instance.onCameraInitialized(cameraId).first;

      await CameraPlatform.instance.initializeCamera(
        cameraId,
      );

      final CameraInitializedEvent event = await initialized;
      _previewSize = Size(
        event.previewWidth,
        event.previewHeight,
      );

      if (mounted) {
        setState(() {
          _initialized = true;
          _cameraId = cameraId;
          _cameraIndex = cameraIndex;
          _cameraInfo = '正在使用摄像头: ${camera.name} (720P)';
        });
      }
    } on CameraException catch (e) {
      try {
        if (cameraId >= 0) {
          await CameraPlatform.instance.dispose(cameraId);
        }
      } on CameraException catch (e) {
        debugPrint('释放摄像头失败: ${e.code}: ${e.description}');
      }

      // Reset state
      if (mounted) {
        setState(() {
          _initialized = false;
          _cameraId = -1;
          _cameraIndex = 0;
          _previewSize = null;
          _cameraInfo = '初始化摄像头失败: ${e.code}: ${e.description}';
        });
      }
    }
  }

  /// Dispose current camera
  Future<void> _disposeCurrentCamera() async {
    if (_cameraId >= 0 && _initialized) {
      try {
        await CameraPlatform.instance.dispose(_cameraId);

        if (mounted) {
          setState(() {
            _initialized = false;
            _cameraId = -1;
            _previewSize = null;
            _cameraInfo = '摄像头已释放';
          });
        }
      } on CameraException catch (e) {
        if (mounted) {
          setState(() {
            _cameraInfo = '释放摄像头失败: ${e.code}: ${e.description}';
          });
        }
      }
    }
  }

  /// Build preview widget
  Widget _buildPreview() {
    return CameraPlatform.instance.buildPreview(_cameraId);
  }

  /// Take picture
  Future<void> _takePicture() async {
    final XFile file = await CameraPlatform.instance.takePicture(_cameraId);
    _showInSnackBar('照片已保存至: ${file.path}');
    String photoBase64 = await File(file.path).readAsBytes().then((value) => base64Encode(value));
    widget.memberCardSaleLogsData.photo = photoBase64;
    await widget.uploadFunction(widget.memberCardSaleLogsData);
  }

  /// Camera error handler
  void _onCameraError(CameraErrorEvent event) {
    if (mounted) {
      _scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('错误: ${event.description}')),
      );

      // Release camera on error
      _disposeCurrentCamera();
      _fetchCameras();
    }
  }

  /// Camera closing handler
  void _onCameraClosing(CameraClosingEvent event) {
    if (mounted) {
      _showInSnackBar('摄像头正在关闭');
    }
  }

  /// Show snackbar message
  void _showInSnackBar(String message) {
    _scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
    ));
  }

  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: _scaffoldMessengerKey,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Column(
            children: [
              if (_initialized && _cameraId > 0 && _previewSize != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                  ),
                  child: Align(
                    child: Container(
                      constraints: const BoxConstraints(
                        maxHeight: 500,
                      ),
                      child: AspectRatio(
                        aspectRatio: _previewSize!.width / _previewSize!.height,
                        child: _buildPreview(),
                      ),
                    ),
                  ),
                ),
              widget.textBuilder(_cameraInfo, maxLines: 3),
            ],
          ),
          widget.horizontalSpaceBuilder(24),
          Column(
            children: [
              widget.verticalSpaceBuilder(12),
              if (_cameras.isEmpty)
                widget.buttonBuilder(
                  '重新检测摄像头',
                  onPressed: _fetchCameras,
                ),
              widget.buttonBuilder(
                '拍照上传',
                onPressed: _initialized ? _takePicture : null,
              ),
            ],
          ),
          widget.horizontalSpaceBuilder(24),
        ],
      ),
    );
  }
}

