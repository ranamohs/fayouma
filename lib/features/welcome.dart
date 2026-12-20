import 'package:flutter/material.dart';
import '../core/caching/caching.dart';
import 'bottom_nav_bar/bottom_nav_bar.dart';
import 'customer.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key, this.replay = false});
  final bool replay;
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final controller = PageController();
  int page = 0;
  bool finished = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void finish() {
    if (widget.replay) {
      Navigator.pop(context);
      return;
    }
    Caching.instance!.writeData('introSeen', true);
    setState(() => finished = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.replay &&
        (finished || Caching.instance!.readBoolean('introSeen')))
      return const BottomNavBarView();
    final ar = arabic(context);
    final slides = ar
        ? [
            [
              'اكتشف الفيوم',
              'وأسرار جمالها',
              'شلالات وبحيرات ومناظر طبيعية مستنية زيارتك.',
            ],
            [
              'مغامرة جديدة',
              'في انتظارك',
              'جرّب السفاري والتخييم والتزلج على الرمال.',
            ],
            [
              'اكتشف',
              'التاريخ والثقافة',
              'زور المعالم الأثرية واتعرف على الحرف اليدوية وتقاليد الفيوم.',
            ],
          ]
        : [
            [
              "Explore Fayoum’s",
              "Hidden Wonders",
              "Discover breathtaking waterfalls, lakes, and landscapes waiting for you.",
            ],
            [
              "Adventure",
              "Awaits",
              "Experience desert safaris, camping, sandboarding, and unforgettable moments.",
            ],
            [
              "Discover",
              "History & Culture",
              "Explore ancient landmarks, local crafts, and authentic Fayoum traditions.",
            ],
          ];
    return Scaffold(
      backgroundColor: sea,
      body: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight;
          return Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: controller,
                itemCount: 3,
                onPageChanged: (v) => setState(() => page = v),
                itemBuilder: (_, i) {
                  final t = slides[i];
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/png/onboarding${i + 1}.png',
                        fit: BoxFit.fill,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color(0xc9001318),
                              Colors.transparent,
                            ],
                            stops: [.38, .79, .87],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        end: 0,
                        bottom: h * .093,
                        width: box.maxWidth * .58,
                        child: IgnorePointer(
                          child: Image.asset(
                            'assets/png/route_glow.png',
                            matchTextDirection: true,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 28,
                        end: 24,
                        bottom: h * .215,
                        child: SizedBox(
                          height: h * .34,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.bottomStart,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int j = 0; j < 2; j++)
                                  Text(
                                    t[j],
                                    style: TextStyle(
                                      fontFamily: ar ? null : 'serif',
                                      fontWeight: FontWeight.bold,
                                      height: 1.16,
                                      fontSize: 34,
                                      color: j == 0 ? Colors.white : gold,
                                    ),
                                  ),
                                Container(
                                  width: 38,
                                  height: 3,
                                  color: gold,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                ),
                                SizedBox(
                                  width: 219,
                                  child: Text(
                                    t[2],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 21,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/png/logo.png',
                            height: h * .15,
                            width: 115,
                            fit: BoxFit.contain,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: finish,
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white70,
                              foregroundColor: sea,
                            ),
                            child: Text(ar ? 'تخطي' : 'Skip'),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          for (int i = 0; i < 3; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 13,
                              height: 13,
                              margin: const EdgeInsetsDirectional.only(end: 10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == page ? gold : null,
                                border: Border.all(
                                  color: i == page ? gold : Colors.white,
                                ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: FilledButton(
                                onPressed: page == 2
                                    ? finish
                                    : () =>
                                          MediaQuery.disableAnimationsOf(
                                            context,
                                          )
                                          ? controller.jumpToPage(page + 1)
                                          : controller.nextPage(
                                              duration: const Duration(
                                                milliseconds: 350,
                                              ),
                                              curve: Curves.easeOut,
                                            ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xffcf7908),
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(56, 54),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (page == 2)
                                      Flexible(
                                        child: Text(
                                          ar
                                              ? 'ابدأ اكتشاف الفيوم'
                                              : 'Start Exploring Fayoum',
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    const Icon(Icons.arrow_forward),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: h * .014),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
