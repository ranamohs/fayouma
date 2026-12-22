part of 'directory_map.dart';

class ListingDetailsPage extends StatefulWidget {
  final int id;
  final String language;
  final Future<Map<String, dynamic>> Function()? loader;
  const ListingDetailsPage(this.id, this.language, {super.key, this.loader});

  @override
  State<ListingDetailsPage> createState() => _ListingDetailsState();
}

class _ListingDetailsState extends State<ListingDetailsPage> {
  late Future<_Row> data = load();
  int rating = 0;
  bool saving = false;
  String comment = '', error = '';
  bool get ar => widget.language == 'ar';
  String get path => '/listings/${widget.id}';

  Future<_Row> load() async {
    if (widget.loader != null) return widget.loader!();
    final response = await NetworkHelper().get(
      endPoint: path,
      language: widget.language,
      withToken: false,
    );
    return response.data['listing'] as _Row;
  }

  Future<void> save() async {
    setState(() {
      saving = true;
      error = '';
    });
    try {
      final token = await Caching.instance?.readSecret(
        CachingKey.REFRESH_TOKEN,
      );
      if (!mounted) return;
      if (token == null || token.isEmpty) {
        setState(
          () => error = ar ? 'سجّل الدخول الأول عشان تقيّم' : 'Sign in to rate',
        );
        return;
      }
      final result = await NetworkHelper().post(
        endPoint: '$path/review',
        data: {'rating': rating, 'comment': comment.trim()},
      );
      if (!mounted) return;
      final visible = result.data['visible'] == true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            visible
                ? (ar ? 'تم حفظ تقييمك' : 'Rating saved')
                : (ar
                      ? 'تم الحفظ، تقييمك مخفي بواسطة الإدارة'
                      : 'Saved. Your review is hidden by moderation.'),
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted)
        setState(
          () => error = ar
              ? 'تعذر الحفظ، راجع تسجيل الدخول والاتصال'
              : 'Check your login and connection',
        );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget link(String label, String value) {
    final url = Uri.tryParse(value);
    if (url == null || !['https', 'http', 'tel'].contains(url.scheme))
      return Text(value);
    return TextButton.icon(
      icon: const Icon(Icons.open_in_new),
      label: Text(label),
      onPressed: () async {
        try {
          if (await launchUrl(url, mode: LaunchMode.externalApplication))
            return;
        } catch (_) {
          // Keep the address available to copy when no app handles it.
        }
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: SelectableText(value)));
      },
    );
  }

  String feature(dynamic f) {
    final value = f['value'];
    if (f['kind'] == 'boolean') {
      return [true, '1', 1].contains(value)
          ? (ar ? 'نعم' : 'Yes')
          : (ar ? 'لا' : 'No');
    }
    return value is List ? value.join(', ') : value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return TravelScaffold(
      appBar: AppBar(
        title: Text(ar ? 'تفاصيل النشاط والخدمة' : 'Listing details'),
      ),
      body: SafeArea(
        child: FutureBuilder<_Row>(
          future: data,
          builder: (_, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() {
                    data = load();
                  }),
                  child: Text(
                    ar ? 'تعذر عرض النشاط، حاول تاني' : 'Could not load. Retry',
                  ),
                ),
              );
            }
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final r = snapshot.data!;
            final provider = r['provider'];
            final schedule = r['schedule'];
            final days = ar
                ? {
                    'sat': 'السبت',
                    'sun': 'الأحد',
                    'mon': 'الإثنين',
                    'tue': 'الثلاثاء',
                    'wed': 'الأربعاء',
                    'thu': 'الخميس',
                    'fri': 'الجمعة',
                  }
                : {
                    'sat': 'Saturday',
                    'sun': 'Sunday',
                    'mon': 'Monday',
                    'tue': 'Tuesday',
                    'wed': 'Wednesday',
                    'thu': 'Thursday',
                    'fri': 'Friday',
                  };
            final photos = <String>{
              if (_present(r['cover'])) r['cover'],
              ...(r['photos'] as List? ?? []).whereType<String>().where(
                _present,
              ),
            }.toList();
            final menu = _rows(
              r['menu'],
            ).where((s) => _rows(s['items']).isNotEmpty).toList();
            final reviews = _rows(r['reviews']);
            final contacts = [
              'phone',
              'whatsapp',
              'website',
              'facebook',
              'instagram',
            ];
            final coordinates = r['latitude'] != null && r['longitude'] != null;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (photos.isNotEmpty) _Gallery(photos),
                _Panel([
                  Row(
                    children: [
                      ListingPin(r, size: 56),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r['name'],
                              style: _heading.copyWith(fontSize: 22),
                            ),
                            Text(
                              [
                                r['category'],
                                r['area'],
                                r['city'],
                              ].where(_present).join(' · '),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      Text(
                        _score(r, ar),
                        style: const TextStyle(
                          color: sea,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (r['is_open'] is bool)
                        Text(
                          r['is_open']
                              ? (ar ? 'مفتوح الآن' : 'Open now')
                              : (ar ? 'مغلق الآن' : 'Closed now'),
                          style: TextStyle(
                            color: r['is_open']
                                ? Colors.green
                                : Colors.deepOrange,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _SaveActions(r),
                  OrderActions(r),
                  if (menu.isNotEmpty)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: sea,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ListingMenu(sections: menu, name: r['name']),
                        ),
                      ),
                      icon: const Icon(Icons.restaurant_menu),
                      label: Text(ar ? 'عرض المنيو' : 'View menu'),
                    ),
                ]),
                if (_present(r['description']) ||
                    _rows(r['amenities']).isNotEmpty ||
                    _rows(r['features']).isNotEmpty)
                  _Panel(
                    [
                      if (_present(r['description']))
                        HtmlWidget(r['description']),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final a in _rows(r['amenities']))
                            Chip(
                              label: Text(
                                [
                                  a['icon'],
                                  a[widget.language] ?? a['ar'] ?? a['en'],
                                ].where(_present).join(' '),
                              ),
                            ),
                        ],
                      ),
                      for (final f in _rows(r['features']))
                        if (['file', 'url'].contains(f['kind']))
                          link(f['name'], feature(f))
                        else
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: Text(f['name'])),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    feature(f),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: sea,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                    ],
                    title: ar ? 'عن النشاط' : 'About',
                    icon: Icons.info_outline,
                  ),
                if (coordinates ||
                    contacts.any((k) => _present(r[k])) ||
                    _present(r['address']) ||
                    _present(r['hours']) ||
                    (r['coverage'] ?? []).isNotEmpty ||
                    (schedule is Map && schedule.isNotEmpty) ||
                    (r['holidays'] ?? []).isNotEmpty)
                  _Panel(
                    [
                      if (_present(r['address'])) SelectableText(r['address']),
                      if (_present(r['hours']))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(r['hours']),
                        ),
                      if (schedule is Map && schedule.isNotEmpty)
                        ExpansionTile(
                          title: Text(
                            ar
                                ? 'مواعيد العمل بتوقيت القاهرة'
                                : 'Opening hours · Cairo',
                          ),
                          children: [
                            for (final d in days.entries)
                              if (schedule[d.key] case final Map time)
                                ListTile(
                                  title: Text(d.value),
                                  trailing: Text(
                                    [1, true, '1'].contains(time['closed'])
                                        ? (ar ? 'مغلق' : 'Closed')
                                        : time['open'] == null
                                        ? '—'
                                        : "${time['open']} – ${time['close']}",
                                    textDirection: TextDirection.ltr,
                                  ),
                                ),
                          ],
                        ),
                      if (r['holidays'] is List && r['holidays'].isNotEmpty)
                        Text(
                          "${ar ? 'الإجازات' : 'Holidays'} · ${r['holidays'].join(' · ')}",
                        ),
                      if ((r['coverage'] ?? []).isNotEmpty)
                        Text(
                          "${ar ? 'مناطق الخدمة' : 'Service areas'} · ${r['coverage'].join(' · ')}",
                        ),
                      Wrap(
                        children: [
                          if (coordinates)
                            link(
                              ar ? 'الاتجاهات' : 'Directions',
                              "https://www.google.com/maps/dir/?api=1&destination=${r['latitude']},${r['longitude']}",
                            ),
                          if (_present(r['phone']))
                            link(r['phone'], "tel:${r['phone']}"),
                          if (_present(r['whatsapp']))
                            link(
                              'WhatsApp',
                              "https://wa.me/${r['whatsapp'].toString().replaceAll(RegExp('[^0-9]'), '')}",
                            ),
                          for (final key in [
                            'website',
                            'facebook',
                            'instagram',
                          ])
                            if (_present(r[key]))
                              link(
                                key == 'website'
                                    ? (ar ? 'الموقع الإلكتروني' : 'Website')
                                    : key == 'facebook'
                                    ? 'Facebook'
                                    : 'Instagram',
                                r[key],
                              ),
                        ],
                      ),
                    ],
                    title: ar ? 'الموقع والتواصل' : 'Location and contact',
                    icon: Icons.location_on_outlined,
                  ),
                if (provider is Map)
                  _Panel([
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipOval(child: _photo(provider['logo'], 46)),
                      title: Text(
                        provider['name'] ?? (ar ? 'مقدم الخدمة' : 'Provider'),
                      ),
                      subtitle: Text(
                        ar
                            ? 'بيانات مقدم الخدمة والخصوصية'
                            : 'Provider details and privacy',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => TravelScaffold(
                            appBar: AppBar(
                              title: Text(ar ? 'مقدم الخدمة' : 'Provider'),
                            ),
                            body: SafeArea(
                              child: ListView(
                                padding: const EdgeInsets.all(16),
                                children: [
                                  if (_present(provider['photo']))
                                    _Gallery([provider['photo']]),
                                  _Panel(
                                    [
                                      if (_present(provider['about']))
                                        HtmlWidget(provider['about']),
                                      if (provider['links'] is Map)
                                        for (final l
                                            in provider['links'].entries)
                                          if (_present(l.value))
                                            link(l.key, l.value),
                                    ],
                                    title:
                                        provider['name'] ??
                                        (ar ? 'مقدم الخدمة' : 'Provider'),
                                  ),
                                  if (_present(provider['privacy']) ||
                                      _present(provider['privacy_pdf']))
                                    _Panel(
                                      [
                                        if (_present(provider['privacy']))
                                          HtmlWidget(provider['privacy']),
                                        if (_present(provider['privacy_pdf']))
                                          link(
                                            ar
                                                ? 'سياسة الخصوصية PDF'
                                                : 'Privacy PDF',
                                            provider['privacy_pdf'],
                                          ),
                                      ],
                                      title: ar ? 'الخصوصية' : 'Privacy',
                                      icon: Icons.privacy_tip_outlined,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]),
                _Panel(
                  [
                    Text(
                      ar
                          ? 'أضف تقييمك أو استبدل تقييمك السابق'
                          : 'Add or replace your review',
                    ),
                    Wrap(
                      children: [
                        for (int i = 1; i <= 5; i++)
                          IconButton(
                            tooltip: '$i / 5',
                            icon: Icon(
                              i <= rating ? Icons.star : Icons.star_border,
                              color: Colors.amber.shade800,
                            ),
                            onPressed: saving
                                ? null
                                : () => setState(() => rating = i),
                          ),
                      ],
                    ),
                    TextField(
                      enabled: !saving,
                      maxLength: 1500,
                      onChanged: (value) => comment = value,
                      decoration: InputDecoration(
                        hintText: ar ? 'تعليق اختياري' : 'Optional comment',
                      ),
                    ),
                    if (error.isNotEmpty) SelectableText(error),
                    FilledButton(
                      onPressed: saving || rating == 0 ? null : save,
                      child: Text(ar ? 'حفظ التقييم' : 'Save review'),
                    ),
                  ],
                  title: ar ? 'تقييمك' : 'Your review',
                  icon: Icons.star_outline,
                ),
                _Panel(
                  [
                    if (reviews.isEmpty)
                      Text(
                        ar
                            ? 'كن أول من يقيّم هذا النشاط'
                            : 'Be the first to review',
                      ),
                    for (final review in reviews)
                      ListTile(
                        title: Text("★ ${review['rating']}"),
                        subtitle: Text(review['comment'] ?? ''),
                      ),
                  ],
                  title: ar ? 'تقييمات الزوار' : 'Visitor reviews',
                  icon: Icons.forum_outlined,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
