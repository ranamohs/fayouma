import 'package:fayouma/core/widgets/travel_scaffold.dart';
import '../../../app/config/config.dart';
import '../../customer.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/resources/app_colors.dart';

part 'listing_details.dart';
part 'fayoum_atlas.dart';
part 'detail_widgets.dart';
part 'saved_listings.dart';

typedef _Row = Map<String, dynamic>;

List<String> listingImages(Map<String,dynamic> row, {bool pin=false}) {
  final base=Uri.parse(Config.BASE_URL);
  final images=<String>{};
  for(final raw in [
    if(pin) row['logo'], row['cover'],
    if(row['photos'] is List) ...row['photos'],
    if(!pin) row['logo'],
  ].whereType<String>()){
    if(raw.trim().isEmpty) continue;
    final part=Uri.tryParse(raw.trim());
    if(part==null)continue;
    var url=base.resolveUri(part);
    if(url.host==base.host && base.scheme=='https' && url.scheme=='http'){
      url=url.replace(scheme:'https');
    }
    if(url.scheme=='https'||(url.scheme=='http'&&base.scheme=='http')) images.add(url.toString());
  }
  return images.toList();
}

final _legacyPhotos = Expando<Future<List<String>>>();

Future<List<String>> _loadPhotos(int id) async {
  try {
    final response = await NetworkHelper().get(
      endPoint: '/listings/$id', language: 'ar', withToken: false,
    );
    return listingImages(response.data['listing'] as _Row);
  } catch (_) {
    return const [];
  }
}

class ListingImage extends StatelessWidget {
  const ListingImage(this.row,{required this.fallback,this.pin=false,super.key});
  final Map<String,dynamic> row;
  final Widget fallback;
  final bool pin;
  @override
  Widget build(BuildContext context){
    final images=listingImages(row,pin:pin);
    Widget image(List<String> urls, int index) {
      if(index>=urls.length)return fallback;
      return Image.network(urls[index],fit:BoxFit.cover,cacheWidth:pin?160:480,
        errorBuilder:(_,e,s)=>image(urls,index+1));
    }
    // Older directory responses only include the logo.
    if (images.isEmpty && !row.containsKey('cover') &&
        !row.containsKey('photos') && row['id'] is int) {
      return FutureBuilder<List<String>>(
        future: _legacyPhotos[row] ??= _loadPhotos(row['id'] as int),
        builder: (_, snapshot) => image(snapshot.data ?? const [], 0),
      );
    }
    return image(images,0);
  }
}

class ListingPin extends StatelessWidget {
  const ListingPin(this.row,{super.key,this.size=30});
  final Map<String,dynamic> row;
  final double size;
  @override
  Widget build(BuildContext context){
    final name=(row['name'] as String?)?.trim()??'';
    final fallback=ColoredBox(color:sea,child:Center(child:name.isEmpty
      ?const Icon(Icons.place,color:gold,size:18)
      :Text(name.characters.first.toUpperCase(),style:TextStyle(fontSize:size*.46,color:Colors.white,fontWeight:FontWeight.bold))));
    return Container(width:size,height:size,padding:const EdgeInsets.all(2),
      decoration:const BoxDecoration(shape:BoxShape.circle,color:gold,boxShadow:[BoxShadow(color:Colors.black26,blurRadius:4,offset:Offset(0,2))]),
      child:ClipOval(child:ColoredBox(color:Colors.white,child:ListingImage(row,pin:true,fallback:fallback))));
  }
}

LatLng _position(_Row row) => LatLng(
  (row['latitude'] as num).toDouble(),
  (row['longitude'] as num).toDouble(),
);

String _score(_Row row, bool ar) => row['rating'] == null
    ? (ar ? 'لا توجد تقييمات' : 'No ratings')
    : "★ ${row['rating']} (${row['count']})";

Widget _photo(String? url, double size) {
  const fallback = Icon(Icons.place_outlined);
  return SizedBox.square(
    dimension: size,
    child: url == null || url.isEmpty
        ? fallback
        : Image.network(
            Uri.parse(Config.BASE_URL).resolve(url).toString(),
            fit: BoxFit.cover,
            errorBuilder: (_, e, s) => fallback,
          ),
  );
}

Future<bool?> showPlace(BuildContext context,int id){final lang=Localizations.localeOf(context).languageCode;return Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>ListingDetailsPage(id,lang)));}
void browseCategory(BuildContext context,int id,String name)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DirectoryMap(asList:true,categoryId:id,categoryTitle:name)));
void browse(BuildContext context, [String search = '']) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => DirectoryMap(initial: search, asList: true),
  ),
);

class DirectoryMap extends StatefulWidget {
  final int? categoryId; final String? categoryTitle;final String initial;
  final bool asList;
  const DirectoryMap({super.key,this.categoryId,this.categoryTitle, this.initial = '', this.asList = false});

  @override
  State<DirectoryMap> createState() => _DirectoryMapState();
}

class _DirectoryMapState extends State<DirectoryMap> {
  String? language, category;
  late String query = widget.initial.trim().toLowerCase();
  late bool list = widget.asList || cache.readBoolean('startList');
  late final search = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  late Future<List<_Row>> data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    if (language != code) {
      language = code;
      category = null;
      data = load(code);
    }
  }

  Future<List<_Row>> load(String code) async {
    final rows = <_Row>[];
    for (int page = 1; ; page++) {
      final response = await NetworkHelper().get(
        endPoint: '/listings',
        language: code,
        withToken: false,
        params: {'page': page,if(widget.categoryId!=null)'category_id':widget.categoryId},
      );
      rows.addAll((response.data['listings'] as List).cast<_Row>());
      if (response.data['more'] != true || !mounted) return rows;
    }
  }

  void refresh() => setState(() {
    category = null;
    data = load(language!);
  });

  Future<void> open(_Row row) async {
    final changed=await showPlace(context,row['id']);
    if (mounted && changed == true) refresh();
  }

  @override
  Widget build(BuildContext context) {
    final ar = language == 'ar';
    return TravelScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primaryColor,
        title: Text(widget.categoryTitle??(ar ? 'اكتشف الفيوم' : 'Explore Fayoum')),
        actions: [
          IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
          IconButton(
            onPressed: () => setState(() => list = !list),
            icon: Icon(list ? Icons.map_outlined : Icons.view_list_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SearchBar(
                controller: search,
                elevation: const WidgetStatePropertyAll(1),
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                leading: const Icon(
                  Icons.search,
                  color: AppColors.secondaryColor,
                ),
                hintText: ar ? 'اسم النشاط أو المنطقة' : 'Name or area',
                onChanged: (value) =>
                    setState(() => query = value.trim().toLowerCase()),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<_Row>>(
                future: data,
                builder: (_, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: FilledButton(
                        onPressed: refresh,
                        child: Text(
                          ar
                              ? 'تعذر التحميل، حاول تاني'
                              : 'Loading failed. Retry',
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData)
                    return const Center(child: CircularProgressIndicator());
                  final all = snapshot.data!;
                  final rows = all
                      .where(
                        (r) =>
                            (category == null || category == r['category']) &&
                            [
                              r['name'],
                              r['area'],
                              r['category'],
                              r['city'],
                              ...r['coverage'],
                            ].join(' ').toLowerCase().contains(query),
                      )
                      .toList();
                  final points = rows
                      .where(
                        (r) => r['latitude'] != null && r['longitude'] != null,
                      )
                      .toList();
                  return Column(
                    children: [
                      SizedBox(
                        height: 52,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: [
                            for (final label in <String?>{
                              null,
                              ...all.map((r) => r['category'] as String),
                            })
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: ChoiceChip(
                                  selectedColor: AppColors.primaryColor,
                                  showCheckmark: false,
                                  shape: const StadiumBorder(),
                                  labelStyle: TextStyle(
                                    color: category == label
                                        ? Colors.white
                                        : AppColors.primaryColor,
                                  ),
                                  label: Text(label ?? (ar ? 'الكل' : 'All')),
                                  selected: category == label,
                                  onSelected: (_) =>
                                      setState(() => category = label),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (rows.isEmpty)
                        Expanded(
                          child: Center(
                            child: Text(ar ? 'لا توجد نتائج' : 'No results'),
                          ),
                        )
                      else if (list || points.isEmpty)
                        Expanded(
                          child: ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (_, i) {
                              final r = rows[i];
                              return ListTile(
                                onTap: () => open(r),
                                leading: ListingPin(r,size:46),
                                trailing: _SaveActions(r, compact: true),
                                title: Text(r['name']),
                                subtitle: Text(
                                  "${r['category']} · ${r['area']}\n${_score(r, ar)}",
                                ),
                              );
                            },
                          ),
                        )
                      else
                        Expanded(child: FayoumAtlas(points, onOpen: open,
                          overview: category == null && query.isEmpty && widget.categoryId == null)),
                    ],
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
