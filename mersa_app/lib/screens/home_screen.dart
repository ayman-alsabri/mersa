import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/api_service.dart';
import '../core/auth_store.dart';
import '../widgets/app_card.dart';
import '../widgets/metric_pill.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.getHome();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = ApiService.getHome();
    });
    await _future;
  }

  Future<void> _bookExperience(String title) async {
    if (!AuthStore.isSignedIn) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('سجّل الدخول أولاً')));
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );

    if (picked == null) return;

    final formatted = DateFormat('yyyy-MM-dd').format(picked);

    try {
      await ApiService.createBooking(title: title, date: formatted);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم إنشاء الحجز بنجاح')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تعذر إنشاء الحجز')));
    }
  }

  void _openHighlightDetails(Map<String, dynamic> item) {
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
              item['title'],
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(item['subtitle']),
            const SizedBox(height: 12),
            Row(
              children: [
                MetricPill(label: '⭐ ${item['rating']}'),
                const SizedBox(width: 8),
                MetricPill(label: '${item['price']} ر.س'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _bookExperience(item['title']);
                },
                child: const Text('احجز التجربة'),
              ),
            ),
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
          return const Center(child: Text('تعذر تحميل البيانات'));
        }

        final data = snapshot.data!;
        final highlights = List<Map<String, dynamic>>.from(data['highlights']);
        final offers = List<Map<String, dynamic>>.from(data['offers']);
        final activities = List<String>.from(data['activities']);

        final onPrimary = Theme.of(context).colorScheme.onPrimary;

        return RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            child: Column(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  color: Theme.of(context).colorScheme.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرسى — رحلات بحرية ذكية',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        'اقتراحات فورية حسب ميزانيتك واهتماماتك مع بيانات بحرية حية.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: onPrimary.withOpacity(0.9),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MetricPill(
                            label: 'رحلات اليوم',
                            color: onPrimary.withOpacity(0.2),
                          ),
                          MetricPill(
                            label: 'طقس بحري مباشر',
                            color: onPrimary.withOpacity(0.2),
                          ),
                          MetricPill(
                            label: 'توصيات ذكية',
                            color: onPrimary.withOpacity(0.2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SectionHeader(title: 'الوجهات المميزة'),
                SizedBox(
                  height: 230,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: highlights.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final item = highlights[index];
                      return SizedBox(
                        width: 220,
                        child: AppCard(
                          onTap: () => _openHighlightDetails(item),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Image.network(
                                    item['imageUrl'],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                item['title'],
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['subtitle'],
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${item['price']} ر.س',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  MetricPill(label: '⭐ ${item['rating']}'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SectionHeader(title: 'عروض سريعة'),
                Column(
                  children: [
                    for (final offer in offers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: Image.network(
                                    offer['imageUrl'],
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
                                      offer['title'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      offer['subtitle'],
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                offer['price'],
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SectionHeader(title: 'أنشطة مقترحة'),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: activities
                      .map((activity) => MetricPill(label: activity))
                      .toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
