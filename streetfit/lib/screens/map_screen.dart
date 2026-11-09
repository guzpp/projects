import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../config.dart';
import '../models/playground.dart';
import '../services/playground_service.dart';
import '../theme/condition.dart';
import '../widgets/playground_panel.dart';
import 'playground_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late Future<List<Playground>> _future;
  final _mapController = MapController();

  // избраната площадка; null = нищо не е избрано (панелът е скрит)
  Playground? _selected;

  @override
  void initState() {
    super.initState();
    _future = fetchPlaygrounds();
  }

  void _select(Playground p) {
    setState(() => _selected = p);
    // центрира картата върху пина, без да променя мащаба
    _mapController.move(
      LatLng(p.latitude, p.longitude),
      _mapController.camera.zoom,
    );
  }

  void _openDetails(Playground p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlaygroundDetailScreen(playground: p),
      ),
    );
  }

  Widget _pin(Playground p) {
    final style = conditionStyle(p.condition);
    final selected = _selected?.id == p.id;

    return GestureDetector(
      onTap: () => _select(p),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: selected ? 56 : 40,
          height: selected ? 56 : 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // светъл "ореол" около избрания пин
            color: style.color.withValues(alpha: selected ? 0.3 : 0),
          ),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: style.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(blurRadius: 6, color: Colors.black26),
              ],
            ),
            child: Icon(style.icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Playground>>(
      future: _future,
      builder: (context, snapshot) {
        final playgrounds = snapshot.data ?? [];
        final loading = snapshot.connectionState != ConnectionState.done;
        final selected = _selected;

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(42.1354, 24.7453), // Пловдив
                initialZoom: 12,
                maxZoom: 18,
                // докосване на празно място = скрива панела
                onTap: (tapPosition, point) =>
                    setState(() => _selected = null),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://api.mapbox.com/styles/v1/mapbox/$mapboxStyle/tiles/512/{z}/{x}/{y}'
                      '?access_token=$mapboxPublicToken',
                  tileDimension: 512,
                  zoomOffset: -1,
                  userAgentPackageName: 'com.example.streetfit',
                ),
                MarkerLayer(
                  markers: playgrounds
                      .map((p) => Marker(
                            point: LatLng(p.latitude, p.longitude),
                            width: 56,
                            height: 56,
                            child: _pin(p),
                          ))
                      .toList(),
                ),
                const SimpleAttributionWidget(
                  source: Text('© Mapbox © OpenStreetMap'),
                ),
              ],
            ),

            if (loading) const Center(child: CircularProgressIndicator()),

            if (snapshot.hasError)
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Material(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Неуспешно зареждане на площадките: ${snapshot.error}',
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // панелът от долу, само когато има избрана площадка
            if (selected != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: PlaygroundPanel(
                  playground: selected,
                  onDetails: () => _openDetails(selected),
                ),
              ),
          ],
        );
      },
    );
  }
}