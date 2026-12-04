// Stub para plataformas sem dart:ffi (web).
// A implementação real está em tflite_real.dart (mobile).
import 'dart:io';
import '../../core/constants.dart';
import '../../data/models/analise_model.dart';

Future<AnaliseResult> runInference(File imageFile, Modo modo) async {
  throw UnsupportedError('TFLite não disponível nesta plataforma.');
}
