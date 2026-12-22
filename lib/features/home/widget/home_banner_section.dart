import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/config/config.dart';
import '../../banners/data/banner_model.dart';
import '../../customer.dart';
import '../views/directory_map.dart';

class HomeBannerSection extends StatefulWidget {
  final List<BannerModel> banners;
  final Future<List<Json>> places;
  const HomeBannerSection({super.key, required this.banners,required this.places});
  @override
  State<HomeBannerSection> createState() => _HomeBannerSectionState();
}

class _HomeBannerSectionState extends State<HomeBannerSection>{
 int selected=0;

 Future<void> follow(BannerModel banner)async{
 final target=banner.url?.trim()??'';
 if(target.isEmpty){browse(context);return;}
 final uri=Uri.tryParse(target);
 if(uri!=null && uri.host==Uri.parse(Config.BASE_URL).host){
 final id=int.tryParse(RegExp(r'^/(?:api/)?listings/(\d+)/?$').firstMatch(uri.path)?.group(1)??'');
 if(id!=null){showPlace(context,id);return;}
 if(['/listings','/api/listings'].contains(uri.path)){
 final category=int.tryParse(uri.queryParameters['category_id']??'');
 if(category!=null){browseCategory(context,category,arabic(context)?banner.name.ar:banner.name.en);}else{browse(context);}
 return;
 }
 }
 try{
 if(uri!=null && ['https','http'].contains(uri.scheme)&&uri.host.isNotEmpty&&await launchUrl(uri,mode:LaunchMode.externalApplication))return;
 }catch(_){}
 if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(arabic(context)?'تعذر فتح الرابط':'Could not open link')));
 }

 @override Widget build(BuildContext context){
 final ar=arabic(context);
 return FutureBuilder<List<Json>>(future:widget.places,builder:(context,snapshot){
 final slides=<(String,String?,VoidCallback)>[];
 for(final b in widget.banners){
 final title=ar?b.name.ar:b.name.en;
 slides.add((title.isEmpty?(ar?b.name.en:b.name.ar):title,b.image,()=>follow(b)));
 }
 if(slides.isEmpty){
 final places=snapshot.data??[];
 final seen=<int>{};
 for(final row in [...places.where((r)=>r['featured']==true),...places]){
 if(!seen.add(row['category_id']))continue;
 slides.add((row['name'],row['cover'],()=>showPlace(context,row['id'])));
 if(slides.length==3)break;
 }
 }
 if(slides.isEmpty){
 for(final title in (ar?['اكتشف الفيوم','خطط لمغامرتك','استكشف المعالم']:['Discover Fayoum','Plan your adventure','Explore attractions'])){
 slides.add((title,null,()=>browse(context)));
 }
 }
 final many=slides.length>1;
 return Column(children:[
 CarouselSlider.builder(key:ValueKey(slides.map((s)=>s.$1).join('|')),itemCount:slides.length,options:CarouselOptions(height:160.h,viewportFraction:.92,enlargeCenterPage:true,enlargeFactor:.12,autoPlay:many&&!MediaQuery.disableAnimationsOf(context),autoPlayInterval:const Duration(seconds:5),enableInfiniteScroll:many,onPageChanged:(i,_)=>setState(()=>selected=i)),
 itemBuilder:(context,index,_){
 final slide=slides[index];
 final asset=Image.asset('assets/png/onboarding${[3,1,2][index%3]}.png',fit:BoxFit.cover,alignment:Alignment.center,cacheWidth:860);
 final src=slide.$2?.trim()??'';
 return GestureDetector(onTap:slide.$3,child:ClipRRect(borderRadius:BorderRadius.circular(20.r),child:Stack(fit:StackFit.expand,children:[
 if(src.isEmpty)asset else Image.network(Uri.parse(Config.BASE_URL).resolve(src).toString(),fit:BoxFit.cover,errorBuilder:(_,e,s)=>asset),
 const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Color(0xdf00282e)]))),
 PositionedDirectional(start:18,end:18,bottom:15,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(slide.$1,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontWeight:FontWeight.bold,fontSize:21.sp,color:Colors.white)),
 Row(children:[Text(ar?'استكشف الآن':'Explore now',style:const TextStyle(color:Colors.white)),const SizedBox(width:8),const Icon(Icons.arrow_forward,color:gold,size:18)])
 ]))
 ])));
 }),
 if(many)Padding(padding:const EdgeInsets.only(top:9),child:Wrap(spacing:5,children:[for(int i=0;i<slides.length;i++)Container(width:i==selected%slides.length?18:6,height:6,decoration:BoxDecoration(color:i==selected%slides.length?gold:sea.withValues(alpha:.25),borderRadius:BorderRadius.circular(10)))]))
 ]);
 });
 }
}
