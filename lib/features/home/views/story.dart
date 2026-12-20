import 'package:flutter/material.dart';
import 'directory_map.dart';
import '../../customer.dart';

void stories(BuildContext context, List<Json> rows, String title) {
  final ar = arabic(context);
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (c) => Scaffold(
        backgroundColor: cream,
        appBar: AppBar(
          title: Text(
            ar
                ? ({
                        'Famous places': 'أماكن مشهورة',
                        'Trip collections': 'مجموعات الرحلات',
                        'Upcoming events': 'الفعاليات القادمة',
                      }[title] ??
                      title)
                : title,
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final row in rows)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        row['image'],
                        width: 70,
                        height: 66,
                        fit: BoxFit.cover,
                        errorBuilder: (_, e, s) => const Icon(Icons.landscape),
                      ),
                    ),
                    title: Text(row['title']),
                    subtitle: Text(
                      row['location'] ?? row['places'] ?? row['bestTime'] ?? '',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => story(
                      c,
                      row,
                      row['location'] ??
                          (row.containsKey('places') ? '' : row['title']),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

void story(BuildContext context, Json row, String search) {
  final ar = arabic(context);
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (c) => Scaffold(
        backgroundColor: cream,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              foregroundColor: Colors.white,
              backgroundColor: sea,
              flexibleSpace: FlexibleSpaceBar(
                background: Image.network(
                  row['image'],
                  fit: BoxFit.cover,
                  errorBuilder: (_, e, s) => Image.asset(
                    'assets/png/onboarding1.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(22),
              sliver: SliverList.list(
                children: [
                  Text(
                    row['title'],
                    style: Theme.of(c).textTheme.headlineMedium?.copyWith(
                      color: sea,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  for (final field in [
                    'location',
                    'date',
                    'places',
                    'bestTime',
                  ])
                    if (row[field] != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          field == 'date' || field == 'bestTime'
                              ? Icons.schedule
                              : Icons.place_outlined,
                          color: sea,
                        ),
                        title: Text(row[field]),
                      ),
                  if (row.containsKey('date'))
                    Text(
                      ar
                          ? 'فعالية مقترحة، الموعد غير مؤكد'
                          : 'Suggested event · date unconfirmed',
                    ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: sea,
                      minimumSize: const Size(0, 54),
                    ),
                    onPressed: () => browse(c, search),
                    icon: const Icon(Icons.travel_explore),
                    label: Text(ar ? 'استكشف الأماكن' : 'Explore places'),
                  ),
                  TextButton(
                    onPressed: () => browse(c),
                    child: Text(ar ? 'كل الأماكن' : 'All places'),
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
