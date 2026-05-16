import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../constants.dart';
import '../core/api_service.dart';
import '../core/auth_store.dart';
import '../core/offline_queue.dart';
import '../widgets/app_card.dart';
import '../widgets/metric_pill.dart';
import '../widgets/section_header.dart';

class SindbadScreen extends StatefulWidget {
  const SindbadScreen({super.key});

  @override
  State<SindbadScreen> createState() => _SindbadScreenState();
}

class _SindbadScreenState extends State<SindbadScreen> {
  late Future<Map<String, dynamic>> _future;

  String? _resolveImageUrl(dynamic raw) {
    if (raw == null) return null;
    final url = raw.toString();
    if (url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    // ensure leading slash
    final path = url.startsWith('/') ? url : '/$url';
    return apiBaseUrl + path;
  }

  @override
  void initState() {
    super.initState();
    _future = _loadData();
    // Try to flush any queued offline reports
    OfflineQueue.flush();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _loadData();
    });
    await _future;
  }

  Future<Map<String, dynamic>> _loadData() async {
    try {
      final feedResp = await ApiService.getSindbad();
      final fisherResp = await ApiService.getFisherReports();
      final seaResp = await ApiService.getSeaReports();

      // feedResp might be a map with keys or directly a list; handle both
      dynamic feedData = feedResp.containsKey('feed')
          ? feedResp['feed']
          : feedResp;
      final feedList = <Map<String, dynamic>>[];
      if (feedData is List) {
        try {
          feedList.addAll(List<Map<String, dynamic>>.from(feedData));
        } catch (_) {}
      }

      final challenges = <String>[];
      try {
        final rawChallenges = (feedResp['challenges'] != null)
            ? feedResp['challenges']
            : [];
        challenges.addAll(
          List<String>.from((rawChallenges as List).map((e) => e.toString())),
        );
      } catch (_) {}

      final fisherReports = <Map<String, dynamic>>[];
      try {
        final rawFisher = (fisherResp['reports'] != null)
            ? fisherResp['reports']
            : fisherResp;
        if (rawFisher is List) {
          fisherReports.addAll(List<Map<String, dynamic>>.from(rawFisher));
        }
      } catch (_) {}

      final seaReports = <Map<String, dynamic>>[];
      try {
        final rawSea = (seaResp['reports'] != null)
            ? seaResp['reports']
            : seaResp;
        if (rawSea is List) {
          seaReports.addAll(List<Map<String, dynamic>>.from(rawSea));
        }
      } catch (_) {}

      return {
        'feed': feedList,
        'challenges': challenges,
        'fisherReports': fisherReports,
        'seaReports': seaReports,
      };
    } catch (e, st) {
      debugPrint('Error loading Sindbad data: $e\n$st');
      return {
        'feed': <Map<String, dynamic>>[],
        'challenges': <String>[],
        'fisherReports': <Map<String, dynamic>>[],
        'seaReports': <Map<String, dynamic>>[],
      };
    }
  }

  Future<void> _openReportDialog() async {
    if (!AuthStore.isSignedIn) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('سجّل الدخول أولاً')));
      return;
    }

    final titleController = TextEditingController();
    final descController = TextEditingController();
    final tagController = TextEditingController(text: 'Citizen Science');

    File? pickedImage;
    String? pickedLocation;

    final submit = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('بلاغ سندباد'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'العنوان'),
                  ),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'الوصف'),
                  ),
                  TextField(
                    controller: tagController,
                    decoration: const InputDecoration(labelText: 'الوسم'),
                  ),
                  const SizedBox(height: 8),
                  if (pickedImage != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        pickedImage!,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final image = await ImagePicker().pickImage(
                            source: ImageSource.camera,
                            imageQuality: 75,
                          );
                          if (image != null) {
                            setState(() => pickedImage = File(image.path));
                          }
                        },
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('التقاط صورة'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final image = await ImagePicker().pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 75,
                          );
                          if (image != null) {
                            setState(() => pickedImage = File(image.path));
                          }
                        },
                        icon: const Icon(Icons.photo_library),
                        label: const Text('اختيار'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            final pos = await Geolocator.getCurrentPosition(
                              desiredAccuracy: LocationAccuracy.best,
                            );
                            setState(
                              () => pickedLocation =
                                  '${pos.latitude},${pos.longitude}',
                            );
                          } catch (_) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تعذر الحصول على الموقع'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.my_location),
                        label: const Text('الموقع'),
                      ),
                      const SizedBox(width: 8),
                      if (pickedLocation != null) Text(pickedLocation!),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('إرسال'),
              ),
            ],
          );
        },
      ),
    );

    if (submit != true) return;

    final payload = {
      'title': titleController.text.trim(),
      'description': descController.text.trim(),
      'tag': tagController.text.trim(),
    };

    try {
      if (pickedImage != null) {
        // try upload
        final upload = await ApiService.uploadImage(pickedImage!);
        if (upload.containsKey('url')) payload['imageUrl'] = upload['url'];
      }

      await ApiService.createSindbadReport(
        title: payload['title'] ?? '',
        description: payload['description'] ?? '',
        tag: payload['tag'] ?? '',
        imageUrl: payload['imageUrl'] ?? '',
      );
      await _refresh();
    } catch (_) {
      // enqueue for later
      await OfflineQueue.enqueue({
        'kind': 'sindbad',
        'payload': payload,
        'imagePath': pickedImage?.path ?? '',
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('البلاغ محفوظ وسيتم إرساله لاحقًا')),
      );
    }
  }

  Future<void> _openSeaReportDialog() async {
    if (!AuthStore.isSignedIn) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('سجّل الدخول أولاً')));
      return;
    }

    final typeController = TextEditingController(text: 'تلوث بلاستيكي');
    final locationController = TextEditingController();
    final severityController = TextEditingController(text: 'متوسط');

    File? pickedImage;
    String? pickedLocation;

    final submit = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('بلاغ عين البحر'),
            content: SingleChildScrollView(
              child: Column(
                spacing: 16,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: typeController,
                    decoration: const InputDecoration(labelText: 'نوع البلاغ'),
                  ),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'الموقع'),
                  ),
                  TextField(
                    controller: severityController,
                    decoration: const InputDecoration(labelText: 'الخطورة'),
                  ),
                  if (pickedImage != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        pickedImage!,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                    ),
                  Row(
                    spacing: 16,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final image = await ImagePicker().pickImage(
                            source: ImageSource.camera,
                            imageQuality: 75,
                          );
                          if (image != null) {
                            setState(() => pickedImage = File(image.path));
                          }
                        },
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('التقاط صورة'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final image = await ImagePicker().pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 75,
                          );
                          if (image != null) {
                            setState(() => pickedImage = File(image.path));
                          }
                        },
                        icon: const Icon(Icons.photo_library),
                        label: const Text('اختيار'),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            final pos = await Geolocator.getCurrentPosition(
                              desiredAccuracy: LocationAccuracy.best,
                            );
                            setState(() {
                              pickedLocation =
                                  '${pos.latitude},${pos.longitude}';
                              locationController.text = pickedLocation!;
                            });
                          } catch (_) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تعذر الحصول على الموقع'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.my_location),
                        label: const Text('الموقع'),
                      ),
                      if (pickedLocation != null) Text(pickedLocation!),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('إرسال'),
              ),
            ],
          );
        },
      ),
    );

    if (submit != true) return;

    final payload = {
      'type': typeController.text.trim(),
      'location': locationController.text.trim(),
      'severity': severityController.text.trim(),
    };

    try {
      if (pickedImage != null) {
        final upload = await ApiService.uploadImage(pickedImage!);
        if (upload.containsKey('url')) payload['imageUrl'] = upload['url'];
      }

      await ApiService.createSeaReport(
        type: payload['type'] ?? '',
        location: payload['location'] ?? '',
        severity: payload['severity'] ?? '',
        imageUrl: payload['imageUrl'] ?? '',
      );
      await _refresh();
    } catch (_) {
      await OfflineQueue.enqueue({
        'kind': 'sea',
        'payload': payload,
        'imagePath': pickedImage?.path ?? '',
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('البلاغ محفوظ وسيتم إرساله لاحقًا')),
      );
    }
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
          return const Center(child: Text('تعذر تحميل مجتمع سندباد'));
        }

        final data = snapshot.data!;
        final feed = List<Map<String, dynamic>>.from(data['feed']);
        final challenges = List<String>.from(data['challenges']);
        final fisherReports = List<Map<String, dynamic>>.from(
          data['fisherReports'],
        );
        final seaReports = List<Map<String, dynamic>>.from(data['seaReports']);
        final onSecondary = Theme.of(context).colorScheme.onSecondary;

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                child: Column(
                  spacing: 16,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      color: Theme.of(context).colorScheme.secondary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سندباد | مجتمع البحر',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: onSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'شارك في توثيق الحياة البحرية، واحصل على نقاط للاستدامة.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: onSecondary.withOpacity(0.9)),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: challenges
                                .map(
                                  (challenge) => MetricPill(
                                    label: challenge,
                                    color: onSecondary.withOpacity(0.2),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'بلاغات عين البحر',
                      action: TextButton(
                        onPressed: _openSeaReportDialog,
                        child: const Text('إضافة بلاغ'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Column(
                      children: seaReports
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_resolveImageUrl(item['imageUrl']) !=
                                        null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: AspectRatio(
                                          aspectRatio: 16 / 9,
                                          child: Image.network(
                                            _resolveImageUrl(item['imageUrl'])!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, err, st) =>
                                                Container(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .surfaceContainerHighest,
                                                  child: const Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item['type'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${item['location']} • ${item['severity']}',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'تقارير الصيادين'),
                    const SizedBox(height: 12),
                    Column(
                      children: fisherReports
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_resolveImageUrl(item['imageUrl']) !=
                                        null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: AspectRatio(
                                          aspectRatio: 16 / 9,
                                          child: Image.network(
                                            _resolveImageUrl(item['imageUrl'])!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, err, st) =>
                                                Container(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .surfaceContainerHighest,
                                                  child: const Center(
                                                    child: Icon(
                                                      Icons.broken_image,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item['area'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${item['fishType']} • ${item['quantity']} • ${item['seaState']}',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'التقارير البيئية الحديثة'),
                    const SizedBox(height: 12),
                    Column(
                      children: feed
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: AspectRatio(
                                        aspectRatio: 16 / 9,
                                        child: Builder(
                                          builder: (context) {
                                            final imageUrl = _resolveImageUrl(
                                              item['imageUrl'],
                                            );
                                            if (imageUrl == null) {
                                              return Container(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .surfaceContainerHighest,
                                                child: const Center(
                                                  child: Icon(
                                                    Icons.image_not_supported,
                                                  ),
                                                ),
                                              );
                                            }
                                            return Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    err,
                                                    st,
                                                  ) => Container(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .surfaceContainerHighest,
                                                    child: const Center(
                                                      child: Icon(
                                                        Icons.broken_image,
                                                      ),
                                                    ),
                                                  ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      item['title'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item['description'],
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        MetricPill(label: item['tag']),
                                        const SizedBox(width: 8),
                                        Text(
                                          item['time'],
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 24,
              child: FloatingActionButton(
                onPressed: _openReportDialog,
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }
}
