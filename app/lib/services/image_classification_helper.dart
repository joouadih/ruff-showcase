import 'dart:isolate';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'isolate_inference.dart';

class ImageClassificationHelper {
  static const modelPath = 'assets/models/dog_ssd_float16.tflite';
  static const labelsPath = 'assets/models/labels.txt';

  late final Interpreter interpreter;
  late final List<String> labels;
  late final IsolateInference isolateInference;
  late Tensor inputTensor;
  late Tensor outputTensor;

  Future<bool> isDogImage(img.Image image, {double threshold = 0.1}) async {
    final results = await inferenceImage(image);

    // Probability of being a dog
    final dogProb = results["no_dog_prob"] != null
        ? (1 - (results["no_dog_prob"]!))
        : 0.0;

    print(dogProb);

    return dogProb >= threshold;
  }

  Future<void> _loadModel(String modelPath) async {
    final options = InterpreterOptions();

    // if (Platform.isAndroid) {
    //   options.addDelegate(XNNPackDelegate());
    // }
    // if (Platform.isIOS) {
    //   options.addDelegate(GpuDelegate());
    // }

    interpreter = await Interpreter.fromAsset(modelPath, options: options);
    inputTensor = interpreter.getInputTensors().first;
    outputTensor = interpreter.getOutputTensors().first;

    print('Interpreter loaded: ${inputTensor.shape} → ${outputTensor.shape}');
  }

  Future<void> _loadLabels(String labelsPath) async {
    final labelTxt = await rootBundle.loadString(labelsPath);
    labels = labelTxt.split('\n').where((e) => e.isNotEmpty).toList();
  }

  Future<void> initHelper([
    String mPath = modelPath,
    String lPath = labelsPath,
  ]) async {
    await _loadLabels(lPath);
    await _loadModel(mPath);
    isolateInference = IsolateInference();
    await isolateInference.start();
    print("ImageClassifier - initHelper() done");
  }

  Future<Map<String, double>> _inference(InferenceModel inferenceModel) async {
    final responsePort = ReceivePort();
    inferenceModel.responsePort = responsePort.sendPort;

    isolateInference.sendPort.send(inferenceModel);
    final results = await responsePort.first;
    return results;
  }

  Future<Map<String, double>> inferenceCameraFrame(
    CameraImage cameraImage,
  ) async {
    final isolateModel = InferenceModel(
      cameraImage,
      null,
      interpreter.address,
      labels,
      inputTensor.type,
      inputTensor.shape,
      outputTensor.shape,
    );
    return _inference(isolateModel);
  }

  Future<Map<String, double>> inferenceImage(img.Image image) async {
    final isolateModel = InferenceModel(
      null,
      image,
      interpreter.address,
      labels,
      inputTensor.type,
      inputTensor.shape,
      outputTensor.shape,
    );
    return _inference(isolateModel);
  }

  Future<void> close() async {
    isolateInference.close();
  }
}
