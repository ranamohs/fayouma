import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../customer.dart';
import '../views/directory_map.dart';

class HomeRecommended extends StatelessWidget{final Future<List<Json>> data;final VoidCallback reload;const HomeRecommended({super.key,required this.data,required this.reload});
  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  ar ? 'الأنشطة والخدمات' : 'Activities & services',
                  style: TextStyle(
                    color: sea,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => browse(context),
                child: Text(
                  ar ? 'عرض الكل' : 'See All',
                  style: const TextStyle(color: Color(0xffb86b00)),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200.h,
          child: FutureBuilder<List<Json>>(
            future: data,
            builder: (_, s) {
              if (s.hasError)
                return Center(
                  child: TextButton(
                    onPressed: reload,
                    child: Text(ar ? 'إعادة المحاولة' : 'Retry'),
                  ),
                );
              if (!s.hasData)
                return const Center(child: CircularProgressIndicator());
              final rows = s.data!;
              if (rows.isEmpty)
                return Center(
                  child: Text(ar ? 'لا توجد أماكن' : 'No places yet'),
                );
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: rows.length,
                separatorBuilder: (_, i) => SizedBox(width: 12.w),
                itemBuilder: (_, i) {
                  final row = rows[i];
                  final url =
                      [row['cover'],row['logo'],row['area_image'],row['city_image']]
                          .whereType<String>()
                          .where((v) => v.startsWith('https://'))
                          .firstOrNull;
                  final name = row['name'].toString().toLowerCase();
                  final background =
                      name.contains('rayan') || name.contains('الريان')
                      ? 1
                      : name.contains('hitan') || name.contains('الحيتان')
                      ? 2
                      : 3;
                  final fallback = Image.asset(
                    'assets/png/onboarding$background.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    cacheWidth: 420,
                  );
                  return GestureDetector(
                    onTap: () => showPlace(context, row['id']),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: SizedBox(
                        width: 160.w,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (url == null)
                              fallback
                            else
                              Image.network(
                                url,
                                fit: BoxFit.cover,
                                errorBuilder: (_, e, s) => fallback,
                              ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Color(0xf5002025),
                                  ],
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              end: 6,
                              top: 6,
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                child: favoriteAction(row),
                              ),
                            ),
                            PositionedDirectional(
                              start: 12,
                              end: 12,
                              bottom: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    row['name'],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15.sp,
                                    ),
                                  ),
                                  if (row['rating'] != null)
                                    Text(
                                      "★ ${row['rating']} (${row['count']})",
                                      style: const TextStyle(color: gold),
                                    ),
                                  const Divider(color: Colors.white38),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.place_outlined,
                                        color: Colors.white,
                                        size: 15,
                                      ),
                                      Expanded(
                                        child: Text(
                                          row['area'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
