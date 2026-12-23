part of 'directory_map.dart';

const _heading = TextStyle(
  color: sea,
  fontWeight: FontWeight.w800,
  fontSize: 19,
);
bool _present(dynamic value) =>
    value != null && value.toString().trim().isNotEmpty;
List<_Row> _rows(dynamic value) =>
    value is List ? value.whereType<_Row>().toList() : [];
String _money(dynamic value, bool ar) {
  final amount = num.tryParse('$value');
  if (amount == null) return ar ? 'السعر غير محدد' : 'Price unavailable';
  final formatted = amount
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'\.00$'), '');
  return '$formatted ${ar ? "ج.م" : "EGP"}';
}

class _Panel extends StatelessWidget {
  const _Panel(this.children, {this.title, this.icon});
  final List<Widget> children;
  final String? title;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .94),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: sea.withValues(alpha: .08)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: sea),
                  const SizedBox(width: 9),
                ],
                Expanded(child: Text(title!, style: _heading)),
              ],
            ),
          ),
        ...children,
      ],
    ),
  );
}

Widget _picture(String url, {BoxFit fit = BoxFit.cover}) {
  final uri = Uri.parse(Config.BASE_URL).resolve(url);
  return Image.network(
    uri.toString(),
    fit: fit,
    errorBuilder: (_, e, s) => const ColoredBox(
      color: cream,
      child: Center(
        child: Icon(Icons.image_not_supported_outlined, color: sea),
      ),
    ),
  );
}

class _Gallery extends StatefulWidget {
  const _Gallery(this.images);
  final List<String> images;
  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int index = 0;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: 1.55,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: widget.images.length,
              onPageChanged: (i) => setState(() => index = i),
              itemBuilder: (c, i) => InkWell(
                onTap: () => showDialog<void>(
                  context: c,
                  builder: (_) => Dialog.fullscreen(
                    backgroundColor: Colors.black,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        InteractiveViewer(
                          maxScale: 5,
                          child: _picture(
                            widget.images[i],
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SafeArea(
                          child: Align(
                            alignment: AlignmentDirectional.topEnd,
                            child: CloseButton(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                child: _picture(widget.images[i]),
              ),
            ),
            PositionedDirectional(
              bottom: 12,
              end: 12,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.zoom_out_map,
                          size: 17,
                          color: Colors.white,
                        ),
                        if (widget.images.length > 1) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${index + 1} / ${widget.images.length}',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ListingMenu extends StatefulWidget {
  const ListingMenu({super.key, required this.sections, required this.name, this.listing});
  final Map<String,dynamic>? listing;
  final List<Map<String, dynamic>> sections;
  final String name;
  @override
  State<ListingMenu> createState() => _ListingMenuState();
}

class _ListingMenuState extends State<ListingMenu> {
  int selected = 0;
  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    final sections = widget.sections;
    final items = sections.isEmpty
        ? <_Row>[]
        : _rows(sections[selected]['items']);
    return TravelScaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: SafeArea(
        child: Column(
          children: [
            if (sections.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (int i = 0; i < sections.length; i++)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(sections[i]['name']),
                          selected: i == selected,
                          showCheckmark: false,
                          selectedColor: sea,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: i == selected ? Colors.white : sea,
                          ),
                          onSelected: (_) => setState(() => selected = i),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(ar ? 'لا توجد أصناف حاليًا' : 'No items yet'),
                    )
                  : ListView.builder(
                      key: ValueKey(selected),
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (c, i) {
                        final item = items[i];
                        return _Panel([
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _present(item['image'])
                                  ? SizedBox.square(
                                      dimension: 54,
                                      child: _picture(item['image']),
                                    )
                                  : const Icon(
                                      Icons.restaurant_menu,
                                      color: sea,
                                    ),
                            ),
                            title: Text(
                              item['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: sea,
                              ),
                            ),
                            subtitle: Text(
                              item['available'] == false
                                  ? (ar ? 'غير متاح' : 'Unavailable')
                                  : _money(item['price'], ar),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                            onTap: () => Navigator.push(
                              c,
                              MaterialPageRoute(
                                builder: (_) => _MenuItemPage(item,widget.listing),
                              ),
                            ),
                          ),
                        ]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemPage extends StatefulWidget {
  const _MenuItemPage(this.item,this.listing);
  final _Row? listing;
  final _Row item;
  @override
  State<_MenuItemPage> createState() => _MenuItemPageState();
}

class _MenuItemPageState extends State<_MenuItemPage> {
  int? size;
  final extras = <int>{};
  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    final item = widget.item;
    final variants = _rows(item['variants']), additions = _rows(item['extras']);
    final available = item['available'] != false;
    String label(_Row entry) =>
        entry[ar ? 'ar' : 'en'] ?? entry['en'] ?? entry['ar'] ?? '';
    num? price(_Row entry) => num.tryParse(entry['price'].toString());
    final base = price(size == null ? item : variants[size!]);
    final total = base == null || extras.any((i) => price(additions[i]) == null)
        ? null
        : base + extras.fold<num>(0, (sum, i) => sum + price(additions[i])!);
    return TravelScaffold(
      appBar: AppBar(title: Text(item['name'])),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_present(item['image'])) _Gallery([item['image']]),
            _Panel([
              Text(_money(item['price'], ar), style: _heading),
              if (!available)
                Text(
                  ar ? 'غير متاح حاليًا' : 'Currently unavailable',
                  style: const TextStyle(color: Colors.deepOrange),
                ),
              if (_present(item['description']))
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: HtmlWidget(item['description']),
                ),
              if (_present(item['allergens']))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.deepOrange,
                  ),
                  title: Text(ar ? 'مسببات الحساسية' : 'Allergens'),
                  subtitle: Text(item['allergens']),
                ),
            ]),
            if (variants.isNotEmpty)
              _Panel([
                for (int i = 0; i < variants.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      size == i
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: sea,
                    ),
                    title: Text(label(variants[i])),
                    trailing: Text(_money(variants[i]['price'], ar)),
                    selected: size == i,
                    onTap: available
                        ? () => setState(() => size = size == i ? null : i)
                        : null,
                  ),
              ], title: ar ? 'الأحجام والخيارات' : 'Sizes and options'),
            if (additions.isNotEmpty)
              _Panel([
                for (int i = 0; i < additions.length; i++)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(label(additions[i])),
                    subtitle: Text('+ ${_money(additions[i]["price"], ar)}'),
                    value: extras.contains(i),
                    onChanged: available
                        ? (checked) => setState(() {
                            if (checked == true) {
                              extras.add(i);
                            } else {
                              extras.remove(i);
                            }
                          })
                        : null,
                  ),
              ], title: ar ? 'الإضافات' : 'Extras'),
            if (available && widget.listing!=null)
              OrderActions(widget.listing!,itemNotes:[
                item['name'],
                if(size!=null)label(variants[size!]),
                for(final i in extras) '+ ${label(additions[i])}',
                if(total!=null)_money(total,ar),
              ].join(' · ')),
            if (available && (variants.isNotEmpty || additions.isNotEmpty))
              _Panel(
                [Text(_money(total, ar), style: _heading)],
                title: ar ? 'السعر حسب اختيارك' : 'Price for your selection',
                icon: Icons.receipt_long_outlined,
              ),
          ],
        ),
      ),
    );
  }
}
