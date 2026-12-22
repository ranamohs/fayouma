part of 'directory_map.dart';

final _savedVersion = ValueNotifier<int>(0);

class _Library {
  final SharedPreferences prefs;
  final String user;
  _Library(this.prefs, this.user);

  static Future<_Library?> read() async {
    if (!signed) {
      final source = Uri.base.queryParameters['source'] ?? 'demo';
      return _Library(await SharedPreferences.getInstance(), 'preview-$source');
    }
    final user = await Caching.instance?.readSecret(CachingKey.USER_ID);
    final token = await Caching.instance?.readSecret(CachingKey.REFRESH_TOKEN);
    if (user == null || user.isEmpty || token == null || token.isEmpty)
      return null;
    return _Library(await SharedPreferences.getInstance(), user);
  }

  String prefix(bool plan) => "fayouma.$user.${plan ? 'plan' : 'heart'}.";
  String key(bool plan, int id) => '${prefix(plan)}$id';

  List<_Row> entries(bool plan) =>
      prefs
          .getKeys()
          .where((k) => k.startsWith(prefix(plan)))
          .map((k) => jsonDecode(prefs.getString(k)!) as _Row)
          .toList()
        ..sort(
          (a, b) => (a['date'] ?? a['name']).compareTo(b['date'] ?? b['name']),
        );

  Future<void> change(
    BuildContext context,
    bool plan,
    _Row row, {
    DateTime? date,
    bool remove = false,
  }) async {
    final k = key(plan, row['id']);
    final ok = remove
        ? await prefs.remove(k)
        : await prefs.setString(
            k,
            jsonEncode({
              'id': row['id'],
              'name': row['name'],
              'area': row['area'],
              if (date != null) 'date': date.toIso8601String().split('T').first,
            }),
          );
    if (ok) {
      _savedVersion.value++;
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Localizations.localeOf(context).languageCode == 'ar'
                ? 'تعذر الحفظ'
                : 'Could not save',
          ),
        ),
      );
    }
  }
}

Widget favoriteAction(_Row row) => _SaveActions(row, compact: true);

class _SaveActions extends StatefulWidget {
  final _Row row;
  final bool compact;
  const _SaveActions(this.row, {this.compact = false});
  @override
  State<_SaveActions> createState() => _SaveActionsState();
}

class _SaveActionsState extends State<_SaveActions> {
  final library = _Library.read();

  @override
  Widget build(BuildContext context) => FutureBuilder<_Library?>(
    future: library,
    builder: (_, snapshot) {
      final lib = snapshot.data;
      if (lib == null) return const SizedBox.shrink();
      final ar = Localizations.localeOf(context).languageCode == 'ar';
      final row = widget.row;
      return ValueListenableBuilder<int>(
        valueListenable: _savedVersion,
        builder: (_, version, child) {
          final liked = lib.prefs.containsKey(lib.key(false, row['id']));
          final planned = lib.prefs.containsKey(lib.key(true, row['id']));
          if (widget.compact)
            return IconButton(
              tooltip: ar ? 'المفضلة' : 'Favorites',
              icon: Icon(
                liked ? Icons.favorite : Icons.favorite_border,
                color: liked ? Colors.deepOrange : sea,
              ),
              onPressed: () => lib.change(context, false, row, remove: liked),
            );
          return Wrap(
            children: [
              TextButton.icon(
                icon: Icon(liked ? Icons.favorite : Icons.favorite_border),
                label: Text(ar ? 'المفضلة' : 'Favorites'),
                onPressed: () => lib.change(context, false, row, remove: liked),
              ),
              TextButton.icon(
                icon: const Icon(Icons.event),
                label: Text(
                  planned
                      ? (ar ? 'تغيير الموعد' : 'Reschedule')
                      : (ar ? 'خطّط للزيارة' : 'Plan visit'),
                ),
                onPressed: () async {
                  final now = DateTime.now();
                  final day = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: now,
                    lastDate: DateTime(now.year + 5, 12, 31),
                  );
                  if (day != null && mounted)
                    await lib.change(context, true, row, date: day);
                },
              ),
            ],
          );
        },
      );
    },
  );
}

class SavedListings extends StatefulWidget {
  final bool planner;
  const SavedListings({super.key, required this.planner});
  @override
  State<SavedListings> createState() => _SavedListingsState();
}

class _SavedListingsState extends State<SavedListings> {
  final library = _Library.read();

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    final ar = code == 'ar';
    final plan = widget.planner;
    return TravelScaffold(
      appBar: AppBar(
        title: Text(
          plan
              ? (ar ? 'خطة الزيارات' : 'Visit planner')
              : (ar ? 'المفضلة' : 'Favorites'),
        ),
      ),
      body: FutureBuilder<_Library?>(
        future: library,
        builder: (_, snapshot) {
          if (snapshot.connectionState != ConnectionState.done)
            return const Center(child: CircularProgressIndicator());
          final lib = snapshot.data;
          if (lib == null)
            return Center(
              child: FilledButton(
                onPressed: () => login(context),
                child: Text(ar ? 'تسجيل الدخول' : 'Sign in'),
              ),
            );
          return ValueListenableBuilder<int>(
            valueListenable: _savedVersion,
            builder: (_, version, child) {
              final rows = lib.entries(plan);
              if (rows.isEmpty)
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        plan ? Icons.event_outlined : Icons.favorite_outline,
                        size: 62,
                        color: sea,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          plan
                              ? (ar
                                    ? 'ابدأ تخطيط زيارتك'
                                    : 'Plan your first visit')
                              : (ar
                                    ? 'احفظ أماكنك المفضلة هنا'
                                    : 'Save your favorite places here'),
                        ),
                      ),
                      FilledButton(
                        onPressed: () => browse(context),
                        child: Text(ar ? 'استكشف الأماكن' : 'Explore places'),
                      ),
                    ],
                  ),
                );
              return ListView(
                children: [
                  for (final row in rows)
                    Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: sea,
                          child: Icon(
                            plan ? Icons.event : Icons.favorite,
                            color: gold,
                          ),
                        ),
                        title: Text(row['name']),
                        subtitle: Text(row['date'] ?? row['area']),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () =>
                              lib.change(context, plan, row, remove: true),
                        ),
                        onTap:()=>showPlace(context,row['id']),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
