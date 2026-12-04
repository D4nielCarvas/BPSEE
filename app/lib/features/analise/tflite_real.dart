// Implementação real da inferência TFLite — apenas mobile (dart:ffi disponível).
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../../core/constants.dart';
import '../../data/models/analise_model.dart';

Future<AnaliseResult> runInference(File imageFile, Modo modo) async {
  final asset = modo.isDoenca
      ? 'assets/models/modelo_doenca.tflite'
      : 'assets/models/modelo_arvore.tflite';

  final interpreter = await Interpreter.fromAsset(asset);
  try {
    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('imagem inválida');

    const inputSize = 640;
    final resized = img.copyResize(decoded, width: inputSize, height: inputSize);
    final input = List.generate(
      1,
      (_) => List.generate(inputSize, (y) =>
          List.generate(inputSize, (x) {
            final p = resized.getPixel(x, y);
            return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
          })),
    );
    final output = List.filled(1, List.filled(1, 0.0));
    interpreter.run(input, output);
    // TODO(Etapa 14): NMS real + mapeamento de classes.
    throw UnimplementedError('parser de saída pendente — cai no mock');
  } finally {
    interpreter.close();
  }
}
