import '../modelos/city.dart';
import '../servicio/air_quality_service.dart';
import 'package:flutter/material.dart';

class AirQualityController {
  City? selectedCity;
  String? selectedDate; // YYYY-MM-DD
  double? exposureHours;

  /// Calcula el índice y devuelve el resultado listo para mostrar
  Future<Map<String, dynamic>?> calculateExposureIndex() async {
    if (selectedCity == null || selectedDate == null || (exposureHours ?? 0) <= 0) {
      return {'error': 'Por favor completa todos los campos correctamente'};
    }

    try {
      final double avgPM25 = await AirQualityService.getDailyAveragePM25(
        latitude: selectedCity!.latitude,
        longitude: selectedCity!.longitude,
        date: selectedDate!,
      );

      final double index = avgPM25 * exposureHours!;

      String riskLevel;
      Color riskColor;
      if (index < 100) {
        riskLevel = 'Bajo';
        riskColor = Colors.green;
      } else if (index <= 200) {
        riskLevel = 'Moderado';
        riskColor = Colors.orange;
      } else {
        riskLevel = 'Alto';
        riskColor = Colors.red;
      }

      return {
        'index': index,
        'riskLevel': riskLevel,
        'riskColor': riskColor,
        'avgPM25': avgPM25,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}