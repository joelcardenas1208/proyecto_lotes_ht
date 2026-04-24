import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(MainApp());
}

// ================= APP =================

class MainApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MapScreen(),
    );
  }
}

// ================= MODELOS =================

class Lote {
  final String id;
  final String nombre;
  final Offset position;

  Lote({
    required this.id,
    required this.nombre,
    required this.position,
  });
}

class SensorData {
  final double temperature;
  final double humidity;
  final DateTime time;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.time,
  });
}

// ================= MAP SCREEN =================

class MapScreen extends StatelessWidget {
  final List<Lote> lotes = [
    Lote(id: "1", nombre: "Lote A", position: Offset(100, 150)),
    Lote(id: "2", nombre: "Lote B", position: Offset(200, 300)),
    Lote(id: "3", nombre: "Lote C", position: Offset(300, 200)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mapa de Composta"),
        backgroundColor: Colors.green,
      ),
      body: InteractiveViewer(
        minScale: 1,
        maxScale: 4,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                "assets/mapa.png",
                fit: BoxFit.cover,
              ),
            ),

            // Marcadores
            ...lotes.map((lote) {
              return Positioned(
                left: lote.position.dx,
                top: lote.position.dy,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoteDetailScreen(lote: lote),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

// ================= DETALLE DEL LOTE =================

class LoteDetailScreen extends StatelessWidget {
  final Lote lote;

  LoteDetailScreen({required this.lote});

  List<SensorData> generateData() {
    final random = Random();
    return List.generate(10, (i) {
      return SensorData(
        temperature: 30 + random.nextDouble() * 20,
        humidity: 40 + random.nextDouble() * 40,
        time: DateTime.now().subtract(Duration(minutes: i * 10)),
      );
    });
  }

  String getEstado(double temp, double humidity) {
    if (temp > 60 || humidity < 30) return "Crítico";
    if (temp > 45 || humidity < 50) return "Alerta";
    return "Normal";
  }

  @override
  Widget build(BuildContext context) {
    final data = generateData();
    final latest = data.first;
    final estado = getEstado(latest.temperature, latest.humidity);

    return Scaffold(
      appBar: AppBar(
        title: Text(lote.nombre),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Datos actuales
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text("🌡 Temperatura: ${latest.temperature.toStringAsFixed(1)} °C",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(height: 10),
                    Text("💧 Humedad: ${latest.humidity.toStringAsFixed(1)} %",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(height: 10),
                    Text("Estado: $estado",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: estado == "Crítico"
                                ? Colors.red
                                : estado == "Alerta"
                                    ? Colors.orange
                                    : Colors.green)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // "Gráfica" simple
            Expanded(
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (_, i) {
                  final d = data[i];
                  return ListTile(
                    leading: Icon(Icons.show_chart),
                    title: Text(
                        "Temp: ${d.temperature.toStringAsFixed(1)}°C | Hum: ${d.humidity.toStringAsFixed(1)}%"),
                    subtitle: Text(d.time.toString()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}