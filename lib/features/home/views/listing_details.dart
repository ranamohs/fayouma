part of 'directory_map.dart';

class _Details extends StatefulWidget {
  final int id;
  final String language;
  const _Details(this.id, this.language);

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  late Future<_Row> data = load();
  int rating = 0;
  bool saving = false;
  String comment = '', error = '';
  bool get ar => widget.language == 'ar';
  String get path => '/listings/${widget.id}';

  Future<_Row> load() async {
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
        if (mounted) setState(() => error = value);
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
    final currency = ar ? 'ج.م' : 'EGP';
    return Scaffold(backgroundColor:cream,appBar:AppBar(backgroundColor:cream,title:Text(ar?'تفاصيل النشاط والخدمة':'Listing details')),body:SafeArea(child: FutureBuilder<_Row>(
        future: data,
        builder: (_, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() => data = load()),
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
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(children:[ListingPin(r,size:54),const SizedBox(width:12),Expanded(child:Text(r['name'],style:Theme.of(context).textTheme.headlineSmall))]),
              _SaveActions(r),
              OrderActions(r),
              if (r['is_open'] is bool)
                Text(
                  r['is_open']
                      ? (ar ? 'مفتوح الآن' : 'Open now')
                      : (ar ? 'مغلق الآن' : 'Closed now'),
                  style: TextStyle(
                    color: r['is_open'] ? Colors.green : Colors.deepOrange,
                  ),
                ),
              Wrap(
                spacing: 6,
                children: [
                  for (final a in r['amenities'] ?? [])
                    Chip(label: Text("${a['icon']} ${a[widget.language]}")),
                ],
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
              if (provider is Map)
                ExpansionTile(
                  leading: _photo(provider['logo'], 44),
                  title: Text(
                    provider['name']?.toString() ??
                        (ar ? 'مقدم الخدمة' : 'Provider'),
                  ),
                  children: [
                    if ((provider['photo'] ?? '').isNotEmpty)
                      _photo(provider['photo'], 96),
                    if ((provider['about'] ?? '').isNotEmpty)
                      HtmlWidget(provider['about']),
                    if (provider['links'] is Map)
                      for (final l in provider['links'].entries)
                        if (l.value != null) link(l.key, l.value),
                    if ((provider['privacy'] ?? '').isNotEmpty)
                      ExpansionTile(
                        title: Text(ar ? 'الخصوصية' : 'Privacy'),
                        children: [HtmlWidget(provider['privacy'])],
                      ),
                    if ((provider['privacy_pdf'] ?? '').isNotEmpty)
                      link(
                        ar ? 'سياسة الخصوصية PDF' : 'Privacy PDF',
                        provider['privacy_pdf'],
                      ),
                  ],
                ),
              Text("${r['category']} · ${r['area']} · ${_score(r, ar)}"),
              if (r['photos'].isNotEmpty)
                SizedBox(
                  height: 180,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final url in r['photos'])
                        InkWell(
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => Dialog.fullscreen(
                              backgroundColor: Colors.black,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  InteractiveViewer(child: Image.network(url)),
                                  const SafeArea(
                                    child: Align(
                                      alignment: Alignment.topRight,
                                      child: CloseButton(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          child: _photo(url, 180),
                        ),
                    ],
                  ),
                ),
              if ((r['description'] ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: HtmlWidget(r['description']),
                ),
              for (final key in ['address', 'hours'])
                if ((r[key] ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(r[key]),
                  ),
              if (r['coverage'].isNotEmpty) Text(r['coverage'].join(' · ')),
              Wrap(
                children: [
                  if (r['latitude'] != null && r['longitude'] != null)
                    link(
                      ar ? 'الاتجاهات' : 'Directions',
                      "https://www.google.com/maps/dir/?api=1&destination=${r['latitude']},${r['longitude']}",
                    ),
                  if (r['phone'] != null) link(r['phone'], "tel:${r['phone']}"),
                  if (r['whatsapp'] != null)
                    link(
                      'WhatsApp',
                      "https://wa.me/${r['whatsapp'].toString().replaceAll(RegExp('[^0-9]'), '')}",
                    ),
                  for (final key in ['website', 'facebook', 'instagram'])
                    if (r[key] != null) link(key, r[key]),
                ],
              ),
              for (final f in r['features'])
                if (['file', 'url'].contains(f['kind']))
                  link(f['name'], feature(f))
                else
                  Text("${f['name']}: ${feature(f)}"),
              for (final section in r['menu'])
                ExpansionTile(
                  title: Text(section['name']),
                  children: [
                    for (final item in section['items'])
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: _photo(item['image'], 44),
                        title: Text(
                          "${item['name']} · ${item['price']} $currency",
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!item['available'])
                              Text(ar ? 'غير متاح' : 'Unavailable'),
                            if ((item['description'] ?? '').isNotEmpty)
                              HtmlWidget(item['description']),
                            for (final key in ['variants', 'extras'])
                              for (final option in item[key] ?? [])
                                Text(
                                  "${key == 'extras' ? '+' : ''} ${option[widget.language]} · ${option['price']} $currency",
                                ),
                            if ((item['allergens'] ?? '').isNotEmpty)
                              Text(
                                "${ar ? 'مسببات الحساسية' : 'Allergens'}: ${item['allergens']}",
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              const Divider(),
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
              for (final review in r['reviews'])
                ListTile(
                  title: Text("★ ${review['rating']}"),
                  subtitle: Text(review['comment'] ?? ''),
                ),
              SizedBox(height: MediaQuery.viewInsetsOf(context).bottom + 24),
            ],
          );
        },
      )),
    );
  }
}
