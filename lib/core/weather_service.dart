import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherService {
  final String llaveApi = "1dc922b0e7219fbe45028b2e9218d525"; 
  
  Future<Map<String, dynamic>?> fetchWeather() async {
    // Si la llave es la de prueba y falla, devolvemos datos simulados para no romper la UI
    try {
      Position posicion = await _determinarPosicion();
      final respuesta = await http.get(Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=${posicion.latitude}&lon=${posicion.longitude}&appid=$llaveApi&units=metric&lang=es'
      )).timeout(const Duration(seconds: 5));

      if (respuesta.statusCode == 200) {
        return json.decode(respuesta.body);
      }
    } catch (e) {
      print("Error al obtener clima: $e");
    }
    
    // NO devolver datos simulados (peligroso para ancianos). Retornar null para indicar error/offline.
    return null;
  }

  Future<Position> _determinarPosicion() async {
    bool servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) return Future.error('Servicios deshabilitados');

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    
    return await Geolocator.getCurrentPosition();
  }

  String getWeatherAlert(double temperatura) {
    if (temperatura > 30) return "¡Hace calor! Hidrátate.";
    if (temperatura < 10) return "Hace frío. Abrígate.";
    return "Clima agradable.";
  }
}
