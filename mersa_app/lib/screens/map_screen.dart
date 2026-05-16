import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../core/api_service.dart';
import '../widgets/app_card.dart';
import '../widgets/metric_pill.dart';
import '../widgets/section_header.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late Future<Map<String, dynamic>> _future;
  GoogleMapController? _mapController;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _future = ApiService.getMapPoints();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = ApiService.getMapPoints();
    });
    await _future;
  }

  Future<void> _focusPoint(Map<String, dynamic> point) async {
    final controller = _mapController;
    if (controller == null) return;

    setState(() {
      _selectedId = point['id'] as String?;
    });

    await controller.animateCamera(
      CameraUpdate.newLatLng(
        LatLng(
          (point['lat'] as num).toDouble(),
          (point['lng'] as num).toDouble(),
        ),
      ),
    );

    if (!mounted) return;
    _showPointDetails(point);
  }

  void _showPointDetails(Map<String, dynamic> point) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              point['title'],
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(point['description']),
            const SizedBox(height: 12),
            MetricPill(label: point['status']),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('تعذر تحميل الخريطة'));
        }

        final data = snapshot.data!;
        final points = List<Map<String, dynamic>>.from(data['points']);
        final markers = points
            .map(
              (point) => Marker(
                markerId: MarkerId(point['id']),
                position: LatLng(
                  (point['lat'] as num).toDouble(),
                  (point['lng'] as num).toDouble(),
                ),
                onTap: () => _focusPoint(point),
                infoWindow: InfoWindow(
                  title: point['title'],
                  snippet: point['description'],
                ),
              ),
            )
            .toSet();

        return RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            child: Column(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الخريطة الذكية',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      height: 240,
                      child: GoogleMap(
                        initialCameraPosition: const CameraPosition(
                          target: LatLng(12.7855, 45.0187),
                          zoom: 11,
                        ),
                        gestureRecognizers:
                            <Factory<OneSequenceGestureRecognizer>>{
                              Factory<OneSequenceGestureRecognizer>(
                                () => EagerGestureRecognizer(),
                              ),
                            },
                        onMapCreated: (controller) {
                          _mapController = controller;
                        },
                        markers: markers,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                      ),
                    ),
                  ),
                ),
                const SectionHeader(title: 'النقاط النشطة'),
                Column(
                  children: [
                    for (final point in points)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          onTap: () => _focusPoint(point),
                          color: _selectedId == point['id']
                              ? Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.08)
                              : null,
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: Image.network(
                                    point['imageUrl'],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      point['title'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      point['description'],
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              MetricPill(label: point['status']),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
