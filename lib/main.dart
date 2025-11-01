import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Météo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const PrevisionInterface(),
    );
  }
}

class PrevisionInterface extends StatefulWidget {
  const PrevisionInterface({super.key});

  @override
  State<PrevisionInterface> createState() => _PrevisionInterfaceState();
}

class _PrevisionInterfaceState extends State<PrevisionInterface> {
  final TextEditingController _villeController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _donneesMeteo;
  String _errorMessage = '';

  // REMPLACEZ CETTE CLÉ PAR VOTRE CLÉ API OPENWEATHER
  final String _apiKey = '8eca4b3c9c33d8633e18e5cb99b4466f';

  Future<void> _recupererDonnees() async {
    if (_villeController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez entrer le nom d\'une ville';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _donneesMeteo = null;
    });

    try {
      final String ville = _villeController.text;
      final String url =
          'https://api.openweathermap.org/data/2.5/weather?q=$ville&appid=$_apiKey&units=metric&lang=fr';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        setState(() {
          _donneesMeteo = json.decode(response.body);
        });
      } else if (response.statusCode == 404) {
        setState(() {
          _errorMessage = 'Ville non trouvée';
        });
      } else {
        setState(() {
          _errorMessage = 'Erreur de connexion: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Météo'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _villeController,
              decoration: const InputDecoration(
                labelText: 'Nom de la ville',
                border: OutlineInputBorder(),
                hintText: 'Ex: Paris, London, Tokyo',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _recupererDonnees,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Obtenir la météo',
                      style: TextStyle(fontSize: 16),
                    ),
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_errorMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              )
            else if (_donneesMeteo != null)
              DonneesMeteoWidget(donneesMeteo: _donneesMeteo!),
            const SizedBox(height: 20),
            if (_donneesMeteo == null && !_isLoading && _errorMessage.isEmpty)
              const Column(
                children: [
                  Icon(Icons.cloud, size: 100, color: Colors.grey),
                  SizedBox(height: 20),
                  Text(
                    'Entrez une ville pour voir la météo',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class DonneesMeteoWidget extends StatelessWidget {
  final Map<String, dynamic> donneesMeteo;

  const DonneesMeteoWidget({
    super.key,
    required this.donneesMeteo,
  });

  String getWeatherIcon(String mainCondition) {
    switch (mainCondition) {
      case 'Clear':
        return '☀️';
      case 'Clouds':
        return '☁️';
      case 'Rain':
        return '🌧️';
      case 'Snow':
        return '❄️';
      case 'Thunderstorm':
        return '⛈️';
      case 'Drizzle':
        return '🌦️';
      default:
        return '🌤️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String ville = donneesMeteo['name'];
    final double temperature = donneesMeteo['main']['temp'];
    final String description = donneesMeteo['weather'][0]['description'];
    final String condition = donneesMeteo['weather'][0]['main'];
    final int humidite = donneesMeteo['main']['humidity'];
    final double vent = donneesMeteo['wind']['speed'];

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              ville,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              getWeatherIcon(condition),
              style: const TextStyle(fontSize: 60),
            ),
            const SizedBox(height: 10),
            Text(
              '${temperature.toStringAsFixed(1)}°C',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem('💧', '$humidite%'),
                _buildInfoItem('💨', '${vent.toStringAsFixed(1)} m/s'),
                _buildInfoItem('🌡️', '${donneesMeteo['main']['feels_like'].toStringAsFixed(1)}°C'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String icon, String value) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}