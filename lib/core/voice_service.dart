import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceService {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _stt = stt.SpeechToText();
  bool _estaEscuchando = false;

  VoiceService() {
    _inicializarTts();
  }

  void _inicializarTts() async {
    await _tts.setLanguage("es-ES");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.4);
  }

  Future<void> setVolume(double volume) async {
    await _tts.setVolume(volume);
  }

  Future<void> speak(String texto) async {
    await _tts.speak(texto);
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  Future<void> listen({required Function(String) onResult}) async {
    bool disponible = await _stt.initialize();
    if (disponible) {
      _estaEscuchando = true;
      _stt.listen(
        onResult: (resultado) {
          if (resultado.finalResult) {
            onResult(resultado.recognizedWords);
            _estaEscuchando = false;
          }
        },
        localeId: "es-ES",
      );
    }
  }

  void stopListening() {
    _stt.stop();
    _estaEscuchando = false;
  }

  bool get isListening => _estaEscuchando;
}
