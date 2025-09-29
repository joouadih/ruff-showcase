import 'dart:io';
import 'dart:math';
import 'dart:isolate';
import 'package:image/image.dart' as image_lib;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:camera/camera.dart';
import 'package:ruff/services/image_utils.dart';

class IsolateInference {
  static const String _debugName = "TFLITE_INFERENCE";
  final ReceivePort _receivePort = ReceivePort();
  late Isolate _isolate;
  late SendPort _sendPort;

  SendPort get sendPort => _sendPort;

  Future<void> start() async {
    _isolate = await Isolate.spawn<SendPort>(
      entryPoint,
      _receivePort.sendPort,
      debugName: _debugName,
    );
    _sendPort = await _receivePort.first;
  }

  Future<void> close() async {
    _isolate.kill();
    _receivePort.close();
  }

  /// Entry point for the isolate
  static void entryPoint(SendPort sendPort) async {
    final port = ReceivePort();
    sendPort.send(port.sendPort);

    await for (final InferenceModel isolateModel in port) {
      // 1️⃣ Convert image
      image_lib.Image? img;
      if (isolateModel.isCameraFrame()) {
        img = ImageUtils.convertCameraImage(isolateModel.cameraImage!);
      } else {
        img = isolateModel.image;
      }

      // 2️⃣ Resize image to model input
      image_lib.Image imageInput = image_lib.copyResize(
        img!,
        width: isolateModel.inputShape[1],
        height: isolateModel.inputShape[2],
      );

      if (Platform.isAndroid && isolateModel.isCameraFrame()) {
        imageInput = image_lib.copyRotate(imageInput, angle: 90);
      }

      // 3️⃣ Prepare input tensor [1, height, width, 3]
      final input = [
        List.generate(
          imageInput.height,
          (y) => List.generate(imageInput.width, (x) {
            final pixel = imageInput.getPixel(x, y);
            return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
          }),
        ),
      ];

      // 4️⃣ Single output tensor matching [1, 2166, 1]
      var outputs = <int, Object>{
        0: List.generate(1, (_) => List.generate(2166, (_) => [0.0])),
      };

      // 5️⃣ Run inference
      Interpreter interpreter = Interpreter.fromAddress(
        isolateModel.interpreterAddress,
      );
      interpreter.runForMultipleInputs([input], outputs);

      // 6️⃣ Post-process logits → probabilities
      final confidences = outputs[0] as List<List<List<double>>>; // [1,2166,1]

      // Sigmoid helper
      double sigmoid(double x) => 1.0 / (1.0 + exp(-x));

      // 7️⃣ Compute maximum confidence across all anchors
      double maxConf = 0.0;
      for (int i = 0; i < 2166; i++) {
        final logit = confidences[0][i][0];
        final prob = sigmoid(logit);
        if (prob > maxConf) maxConf = prob;
      }

      print("Max$maxConf");

      // 8️⃣ Send classification map with dog confidence
      var classification = <String, double>{};
      classification['dog'] = maxConf;

      isolateModel.responsePort.send(classification);
    }
  }
}

/// Model container for isolate
class InferenceModel {
  CameraImage? cameraImage;
  image_lib.Image? image;
  int interpreterAddress;
  List<String> labels;
  List<int> inputShape;
  List<int> outputShape;
  TensorType outputType;
  late SendPort responsePort;

  InferenceModel(
    this.cameraImage,
    this.image,
    this.interpreterAddress,
    this.labels,
    this.outputType,
    this.inputShape,
    this.outputShape,
  );

  bool isCameraFrame() => cameraImage != null;
}
