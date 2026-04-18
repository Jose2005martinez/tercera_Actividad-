import 'package:flutter/material.dart';
import '../controladores/air_quality_controller.dart';
import '../utils/cities.dart';
import '../modelos/city.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AirQualityController _controller = AirQualityController();
  final _formKey = GlobalKey<FormState>();

  City? _selectedCity;
  DateTime? _selectedDateValue;
  final TextEditingController _hoursController = TextEditingController();

  Map<String, dynamic>? _result;
  bool _isLoading = false;

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateValue ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 7)),
      locale: const Locale('es', 'CO'),
    );
    if (picked != null) {
      setState(() {
        _selectedDateValue = picked;
        _controller.selectedDate = _formatDate(picked);
      });
    }
  }

  Future<void> _calculate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    _controller.selectedCity = _selectedCity;
    _controller.exposureHours = double.tryParse(_hoursController.text);

    final result = await _controller.calculateExposureIndex();

    setState(() {
      _result = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Calidad del Aire'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dropdown Ciudad
              DropdownButtonFormField<City>(
                value: _selectedCity,
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  border: OutlineInputBorder(),
                ),
                items: colombianCities.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(city.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCity = value;
                    _controller.selectedCity = value;
                  });
                },
                validator: (value) => value == null ? 'Selecciona una ciudad' : null,
              ),
              const SizedBox(height: 16),

              // Fecha
              TextFormField(
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Fecha de consulta',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                controller: TextEditingController(
                  text: _selectedDateValue != null ? _formatDate(_selectedDateValue!) : '',
                ),
                onTap: () => _selectDate(context),
                validator: (value) => value!.isEmpty ? 'Selecciona una fecha' : null,
              ),
              const SizedBox(height: 16),

              // Horas de exposición
              TextFormField(
                controller: _hoursController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Horas de exposición diaria',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingresa las horas';
                  if (double.tryParse(value) == null || double.parse(value) <= 0) {
                    return 'Ingresa un valor mayor a 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Botón
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _calculate,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Calcular Índice'),
                ),
              ),
              const SizedBox(height: 24),

              // Resultado
              if (_result != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: _result!.containsKey('error')
                      ? Text(
                          _result!['error'],
                          style: const TextStyle(color: Colors.red),
                        )
                      : Column(
                          children: [
                            Text(
                              'Índice de exposición: ${_result!['index'].toStringAsFixed(1)}',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Nivel de riesgo: ${_result!['riskLevel']}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _result!['riskColor'],
                              ),
                            ),
                          ],
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hoursController.dispose();
    super.dispose();
  }
}