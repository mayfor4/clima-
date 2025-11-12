import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../widgets/weather_card.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _controller = TextEditingController();
  String? _error;
  bool _loading = false;
  Map<String, dynamic>? _weather;

  final Map<String, Map<String, dynamic>> _cache = {};

  Future<http.Response> _fetchWithRetry(Uri uri, {int retries = 2}) async {
    int attempt = 0;
    while (true) {
      try {
        final response = await http
            .get(uri)
            .timeout(const Duration(seconds: 8));
        return response;
      } on TimeoutException {
        if (attempt >= retries) rethrow;
        final delay = Duration(seconds: 2 * (attempt + 1));
        await Future.delayed(delay);
        attempt++;
      } catch (_) {
        if (attempt >= retries) rethrow;
        final delay = Duration(seconds: 2 * (attempt + 1));
        await Future.delayed(delay);
        attempt++;
      }
    }
  }

  Future<void> fetchWeather(String city) async {
    final sanitizedCity = city.trim().replaceAll(RegExp(r'[^a-zA-ZÀ-ÿ\s]'), '');
    if (sanitizedCity.isEmpty) {
      setState(() => _error = 'Por favor ingresa una ciudad válida.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _weather = null;
    });

    if (_cache.containsKey(sanitizedCity)) {
      setState(() {
        _weather = _cache[sanitizedCity];
        _loading = false;
      });
      return;
    }

    try {
      final apiKey = dotenv.env['API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        setState(() => _error = 'Error: API key no configurada.');
        return;
      }

      final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
        'q': '$sanitizedCity,MX',
        'appid': apiKey,
        'units': 'metric',
        'lang': 'es',
      });

      final response = await _fetchWithRetry(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _cache[sanitizedCity] = data;
        setState(() {
          _weather = data;
        });
      } else if (response.statusCode == 404) {
        setState(() => _error = 'Ciudad no encontrada.');
      } else if (response.statusCode == 429) {
        setState(() => _error = 'Demasiadas solicitudes. Intenta más tarde.');
      } else {
        setState(() => _error = 'Error del servidor: ${response.statusCode}');
      }
    } on TimeoutException {
      setState(() => _error = 'Tiempo de espera agotado.');
    } catch (e) {
      setState(() => _error = 'Error al conectar con el servidor.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌦 Consulta del Clima'),
        backgroundColor: Colors.blueAccent,
        elevation: 4,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF90CAF9), Color(0xFFE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Ingresa una ciudad',
                  labelStyle: const TextStyle(color: Colors.black87),
                  prefixIcon: const Icon(Icons.location_city),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: fetchWeather,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => fetchWeather(_controller.text),
                icon: const Icon(Icons.search),
                label: const Text('Buscar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_loading)
                const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text("Cargando datos del clima..."),
                  ],
                )
              else if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                )
              else if (_weather != null)
                Expanded(
                  child: WeatherCard(
                    city: _weather!['name'],
                    temperature: _weather!['main']['temp'].toStringAsFixed(1),
                    description: _weather!['weather'][0]['description'],
                    icon: _weather!['weather'][0]['icon'],
                  ),
                )
              else
                const Expanded(
                  child: Center(
                    child: Text(
                      '🌎 Ingresa una ciudad para consultar el clima',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
