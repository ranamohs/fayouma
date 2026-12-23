import 'package:fayouma/core/widgets/travel_scaffold.dart';
import '../core/resources/app_colors.dart';
import '../core/resources/images.dart';
import '../l10n/app_localizations.dart';
import 'registration/data/country_model.dart';
import '../app/display.dart';
import '../app/bloc/app_bloc.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app/config/config.dart';
import '../core/caching/caching.dart';
import 'bottom_nav_bar/cubit/navigation_cubit.dart';
import 'home/views/directory_map.dart';
import 'welcome.dart';

const sea = Color(0xff003b42),
    gold = Color(0xffffac32),
    cream = Color(0xfffffaf3);
bool arabic(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';
final session = ValueNotifier<int>(0);
final orderVersion = ValueNotifier<int>(0);
Caching get cache => Caching.instance!;
bool get signed => cache.readBoolean(CachingKey.IS_LOGIN);
typedef Json = Map<String, dynamic>;
final _http = Dio(
  BaseOptions(
    baseUrl: Config.BASE_URL,
    connectTimeout: const Duration(seconds: 18),
    receiveTimeout: const Duration(seconds: 25),
  ),
);

Future<Json> api(
  String path, {
  String method = 'GET',
  Json? data,
  bool auth = true,
}) async {
  final token = auth ? await cache.readSecret(CachingKey.REFRESH_TOKEN) : null;
  final r = await _http.request(
    path,
    data: data,
    options: Options(
      method: method,
      headers: {
        'Accept': 'application/json',
        'Accept-Language': cache.readString(CachingKey.LANGUAGE),
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ),
  );
  return r.data == null || r.data == '' ? <String, dynamic>{} : r.data as Json;
}

String problem(Object e, bool ar) {
  if (e is DioException) {
    final r = e.response;
    final b = r?.data;
    if (r?.statusCode == 401)
      return ar ? 'سجّل الدخول مرة أخرى' : 'Please sign in again';
    if (r?.statusCode == 403)
      return ar
          ? 'الحجوزات متاحة لحسابات العملاء فقط'
          : 'A customer account is required';
    if (b is Map && b['errors'] is Map && (b['errors'] as Map).isNotEmpty)
      return (b['errors'] as Map).values.first.first.toString();
    if (r?.statusCode == 429)
      return ar ? 'حاول بعد قليل' : 'Please try again later';
  }
  return ar
      ? 'تعذر إتمام العملية. تحقق من الاتصال وحاول مرة أخرى'
      : 'Unable to complete the request. Check your connection and retry.';
}

Future<void> clearAccount() async {
  await cache.preferences.setBool(CachingKey.IS_LOGIN, false);
  for (final k in [
    CachingKey.REFRESH_TOKEN,
    CachingKey.USER_ID,
    CachingKey.USERNAME,
    CachingKey.EMAIL,
    CachingKey.PHONE,
    CachingKey.AVATAR,
  ]) {
    await cache.deleteSecret(k);
  }
  await cache.preferences.remove(CachingKey.USER_TYPE);
  session.value++;
}

Future<bool> login(BuildContext c, [bool register = false]) async =>
    await Navigator.push<bool>(
      c,
      MaterialPageRoute(builder: (_) => Access(register: register)),
    ) ??
    false;

class Access extends StatefulWidget {
  const Access({super.key, this.register = false});
  final bool register;
  @override
  State<Access> createState() => _AccessState();
}

class _AccessState extends State<Access> {
  late bool create = widget.register;
  bool busy = false, hidden = true;
  String error = '';
  final form = GlobalKey<FormState>();
  final fields = List.generate(5, (_) => TextEditingController());
  @override
  void dispose() {
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    final ar = arabic(context);
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final result = await api(
        create ? '/register' : '/login',
        method: 'POST',
        auth: false,
        data: {
          'phone': fields[2].text.trim(),
          'password': fields[3].text,
          if (create) ...{
            'name': fields[0].text.trim(),
            'email': fields[1].text.trim().toLowerCase(),
            'password_confirmation': fields[4].text,
          },
        },
      );
      final u = result['user'] as Json;
      final token = result['token'] as String;
      if (token.isEmpty || u['id'] == null) throw const FormatException();
      for (final kv in {
        CachingKey.USER_ID: u['id'],
        CachingKey.USERNAME: u['name'],
        CachingKey.PHONE: u['phone'],
        CachingKey.EMAIL: u['email'],
        CachingKey.AVATAR: u['avatar'],
        CachingKey.REFRESH_TOKEN: token,
      }.entries) {
        await cache.storage.write(key: kv.key, value: kv.value?.toString());
      }
      await cache.preferences.setBool(CachingKey.IS_LOGIN, true);
      session.value++;
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => error = problem(e, ar));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  bool confirmHidden = true;
  CountryModel country = countries.first;

  void changeForm() {
    FocusScope.of(context).unfocus();
    fields[3].clear();
    fields[4].clear();
    setState(() {
      create = !create;
      error = '';
      hidden = confirmHidden = true;
      if (create && fields[2].text.isEmpty) fields[2].text = country.code;
    });
  }

  @override
  void initState() {
    super.initState();
    if (create) fields[2].text = country.code;
  }

  Future<void> chooseCountry(bool ar) async {
    final result = await showModalBottomSheet<CountryModel>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final entry in countries.asMap().entries)
              ListTile(
                leading: Text(
                  entry.value.flag,
                  style: const TextStyle(fontSize: 23),
                ),
                title: Text(
                  ar
                      ? entry.value.name
                      : [
                          'Egypt',
                          'Saudi Arabia',
                          'Russia',
                          'United Kingdom',
                          'Türkiye',
                        ][entry.key],
                ),
                trailing: Text(
                  entry.value.code,
                  textDirection: TextDirection.ltr,
                ),
                selected: country == entry.value,
                onTap: () => Navigator.pop(c, entry.value),
              ),
          ],
        ),
      ),
    );
    if (!mounted || result == null) return;
    var digits = fields[2].text.trim();
    if (digits.startsWith(country.code))
      digits = digits.substring(country.code.length);
    if (!digits.startsWith('+')) fields[2].text = result.code + digits;
    setState(() => country = result);
  }

  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    final l = AppLocalizations.of(context)!;
    final labels = [
      l.full_name,
      l.email_address,
      l.phone_number,
      l.password,
      l.confirm_password_label,
    ];
    const primary = AppColors.primaryColor;
    final h = (MediaQuery.sizeOf(context).height / 812).clamp(.8, 1.12);
    return TravelScaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: SingleChildScrollView(
              key: ValueKey(create),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                24,
                create ? 0 : 40 * h,
                24,
                40 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 470),
                  child: Form(
                    key: form,
                    child: Column(
                      children: [
                        Image.asset(
                          AppImages.pngs.logo,
                          height: (create ? 120 : 150) * h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: (create ? 16 : 24) * h),
                        Text(
                          create ? l.create_your_account : l.login,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: create ? 22 : 20,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                        if (create)
                          Text(
                            l.join_sanctuary,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        SizedBox(height: 32 * h),
                        for (final i in [
                          if (create) ...[0, 1],
                          2,
                          3,
                          if (create) 4,
                        ])
                          Container(
                            margin: EdgeInsets.only(
                              bottom: (create ? 16 : 20) * h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .9),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0d000000),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextFormField(
                              key: ValueKey(i),
                              controller: fields[i],
                              enabled: !busy,
                              obscureText: i == 3
                                  ? hidden
                                  : i == 4 && confirmHidden,
                              autocorrect: false,
                              enableSuggestions: i < 3,
                              textDirection: i == 1 || i == 2
                                  ? TextDirection.ltr
                                  : null,
                              textInputAction: i == (create ? 4 : 3)
                                  ? TextInputAction.done
                                  : TextInputAction.next,
                              onFieldSubmitted: i == (create ? 4 : 3)
                                  ? (_) => submit()
                                  : null,
                              keyboardType: i == 2
                                  ? TextInputType.phone
                                  : i == 1
                                  ? TextInputType.emailAddress
                                  : TextInputType.text,
                              validator: (v) {
                                if (v == null ||
                                    v.trim().isEmpty ||
                                    (i == 2 &&
                                        (v.trim() == country.code ||
                                            !RegExp(r'\d').hasMatch(v))))
                                  return ar ? 'مطلوب' : 'Required';
                                if (i == 4 && v != fields[3].text)
                                  return ar
                                      ? 'كلمة المرور غير متطابقة'
                                      : 'Passwords do not match';
                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: labels[i],
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 17,
                                  horizontal: 14,
                                ),
                                prefixIcon: create && i == 2
                                    ? TextButton(
                                        onPressed: busy
                                            ? null
                                            : () => chooseCountry(ar),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              country.flag,
                                              style: const TextStyle(
                                                fontSize: 20,
                                              ),
                                            ),
                                            const Icon(
                                              Icons.keyboard_arrow_down,
                                              size: 18,
                                              color: Colors.grey,
                                            ),
                                            Container(
                                              width: 1,
                                              height: 24,
                                              color: Colors.black12,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : Icon(
                                        [
                                          Icons.person_outline,
                                          Icons.email_outlined,
                                          Icons.phone,
                                          Icons.lock_outline,
                                          Icons.lock_outline,
                                        ][i],
                                        color: Colors.grey,
                                        size: 22,
                                      ),
                                suffixIcon: i < 3
                                    ? null
                                    : IconButton(
                                        onPressed: () => setState(() {
                                          if (i == 3) {
                                            hidden = !hidden;
                                          } else {
                                            confirmHidden = !confirmHidden;
                                          }
                                        }),
                                        icon: Icon(
                                          (i == 3 ? hidden : confirmHidden)
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: Colors.grey,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        SizedBox(height: 20 * h),
                        if (error.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(10),
                            color: Colors.white,
                            child: Text(
                              error,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton(
                            onPressed: busy ? null : submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: busy
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : Text(
                                    create ? l.create_account : l.login,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        SizedBox(height: 12 * h),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              create
                                  ? l.already_have_account
                                  : l.dont_have_account,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                              ),
                            ),
                            TextButton(
                              onPressed: busy ? null : changeForm,
                              child: Text(
                                create ? l.log_in : l.create_account,
                                style: const TextStyle(
                                  color: primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            start: 4,
            child: SafeArea(child: BackButton(color: primary)),
          ),
        ],
      ),
    );
  }
}

class TravelDrawer extends StatelessWidget {
  const TravelDrawer({super.key});
  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);

    final owner = Navigator.of(context).overlay!.context;
    return Drawer(
      child: TravelBackdrop(child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              color: sea,
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset('assets/png/logo.png', height: 85),
                  FutureBuilder<String?>(
                    future: cache.readSecret(CachingKey.USERNAME),
                    builder: (_, s) => Text(
                      s.data ??
                          (ar ? 'أهلًا بك في فيومة' : 'Welcome to Fayouma'),
                      style: const TextStyle(color: Colors.white, fontSize: 21),
                    ),
                  ),
                ],
              ),
            ),
            if (!signed)
              for (final create in [false, true])
                ListTile(
                  leading: Icon(
                    create ? Icons.person_add_alt : Icons.login,
                    color: sea,
                  ),
                  title: Text(
                    create
                        ? (ar ? 'إنشاء حساب' : 'Create account')
                        : (ar ? 'تسجيل الدخول' : 'Sign in'),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    login(owner, create);
                  },
                ),
            if (signed)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(ar ? 'حسابي' : 'Profile'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    owner,
                    MaterialPageRoute(builder: (_) => const Profile()),
                  );
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings_outlined, color: sea),
              title: Text(ar ? 'الإعدادات' : 'Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  owner,
                  MaterialPageRoute(builder: (_) => const TravelSettings()),
                );
              },
            ),
            const LanguageChoice(),
            ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(ar ? 'جولة في فيومة' : 'Welcome tour'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  owner,
                  MaterialPageRoute(
                    builder: (_) => const Welcome(replay: true),
                  ),
                );
              },
            ),
            if (signed)
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(
                  ar ? 'تسجيل خروج من كل الأجهزة' : 'Sign out on all devices',
                ),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await api('/logout', method: 'POST');
                  } catch (e) {
                    if (owner.mounted)
                      ScaffoldMessenger.of(owner).showSnackBar(
                        SnackBar(
                          content: Text(
                            ar
                                ? 'تم الخروج محليًا فقط'
                                : 'Signed out locally only',
                          ),
                        ),
                      );
                  }
                  await clearAccount();
                },
              ),
          ],
        ),
      )),
    );
  }
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext context) => TravelScaffold(
    appBar: AppBar(title: Text(arabic(context) ? 'حسابي' : 'Profile')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CircleAvatar(
          radius: 48,
          backgroundColor: sea,
          child: Icon(Icons.person_outline, size: 52, color: gold),
        ),
        for (final entry in {
          CachingKey.USERNAME: Icons.person,
          CachingKey.PHONE: Icons.phone,
          CachingKey.EMAIL: Icons.mail,
        }.entries)
          FutureBuilder<String?>(
            future: cache.readSecret(entry.key),
            builder: (_, s) =>
                ListTile(leading: Icon(entry.value), title: Text(s.data ?? '')),
          ),
      ],
    ),
  );
}

class Bookings extends StatefulWidget {
  const Bookings({super.key});
  @override
  State<Bookings> createState() => _BookingsState();
}

class _BookingsState extends State<Bookings> {
  int page = 1;
  bool cancelling = false;
  late Future<Json> data;
  @override
  void initState() {
    super.initState();
    orderVersion.addListener(reload);
    if (signed) data = load();
  }

  @override
  void dispose() {
    orderVersion.removeListener(reload);
    super.dispose();
  }

  Future<Json> load() async =>
      (await api('/orders?page=$page'))['orders'] as Json;
  void reload() {
    if (signed) {
      setState(() {
        data = load();
      });
    }
  }

  Future<void> cancel(Json row, bool ar) async {
    if (cancelling) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(ar ? 'تأكيد إلغاء الطلب؟' : 'Cancel this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(ar ? 'رجوع' : 'Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(ar ? 'تأكيد الإلغاء' : 'Confirm cancellation'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => cancelling = true);
    try {
      await api("/orders/${row['id']}/cancel", method: 'PATCH');
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(problem(e, ar))));
    } finally {
      if (mounted) {
        setState(() => cancelling = false);
        reload();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    final statuses = {
      'pending': ar ? 'قيد المراجعة' : 'Pending',
      'accepted': ar ? 'مقبول' : 'Accepted',
      'cancelled': ar ? 'ملغي' : 'Cancelled',
      'completed': ar ? 'مكتمل' : 'Completed',
      'rejected': ar ? 'مرفوض' : 'Rejected',
    };
    Widget empty(String text, String action, VoidCallback tap) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.confirmation_number_outlined, color: sea, size: 58),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(text, textAlign: TextAlign.center),
          ),
          FilledButton(onPressed: tap, child: Text(action)),
        ],
      ),
    );
    return TravelScaffold(
      appBar: AppBar(
        title: Text(ar ? 'حجوزاتي وطلباتي' : 'My bookings & requests'),
        actions: [
          if (signed)
            IconButton(onPressed: reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: !signed
          ? empty(
              ar
                  ? 'سجّل الدخول لمتابعة حجوزاتك'
                  : 'Sign in to track your bookings',
              ar ? 'تسجيل الدخول' : 'Sign in',
              () => login(context),
            )
          : FutureBuilder<Json>(
              future: data,
              builder: (context, s) {
                if (s.connectionState != ConnectionState.done)
                  return const Center(child: CircularProgressIndicator());
                if (s.hasError) {
                  final e = s.error!;
                  final expired =
                      e is DioException && e.response?.statusCode == 401;
                  return empty(
                    problem(e, ar),
                    expired
                        ? (ar ? 'تسجيل الدخول' : 'Sign in')
                        : (ar ? 'إعادة المحاولة' : 'Retry'),
                    () {
                      if (expired) {
                        login(context);
                      } else {
                        reload();
                      }
                    },
                  );
                }
                final rows = (s.data!['data'] as List).cast<Json>();
                if (rows.isEmpty)
                  return empty(
                    ar
                        ? 'لسه ما عندكش حجوزات أو طلبات'
                        : 'No bookings or requests yet',
                    ar ? 'استكشف الأماكن' : 'Explore places',
                    () => context.read<NavigationCubit>().updateIndex(1),
                  );
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final r in rows)
                      Card(
                        color: Colors.white,
                        child: ExpansionTile(
                          leading: const Icon(
                            Icons.confirmation_number_outlined,
                            color: sea,
                          ),
                          title: Text(
                            "${r['kind'] == 'booking' ? (ar ? 'حجز' : 'Booking') : (ar ? 'طلب خدمة' : 'Service')} #${r['id']}",
                          ),
                          subtitle: Text(
                            [
                              statuses[r['status']] ?? r['status'],
                              r['appointment'],
                            ].whereType<String>().join(' · '),
                          ),
                          children: [
                            if (r['guests'] != null)
                              Text(
                                "${ar ? 'عدد الأفراد' : 'Guests'}  ${r['guests']}",
                              ),
                            if(r['check_out']!=null)
                              Text("${ar?'المغادرة':'Check-out'} ${r['check_out']} · ${ar?'الغرف':'Rooms'} ${r['rooms']}"),
                            if (r['notes'] != null)
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(r['notes']),
                              ),
                            Wrap(
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      showPlace(context, r['listing_id']),
                                  child: Text(ar ? 'عرض المكان' : 'View place'),
                                ),
                                if ([
                                  'pending',
                                  'accepted',
                                ].contains(r['status']))
                                  TextButton(
                                    onPressed: cancelling
                                        ? null
                                        : () => cancel(r, ar),
                                    child: Text(
                                      ar ? 'إلغاء الطلب' : 'Cancel request',
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (page > 1)
                          TextButton(
                            onPressed: () {
                              page--;
                              reload();
                            },
                            child: Text(ar ? 'السابق' : 'Previous'),
                          ),
                        if (page < s.data!['last_page'])
                          TextButton(
                            onPressed: () {
                              page++;
                              reload();
                            },
                            child: Text(ar ? 'التالي' : 'Next'),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
    );
  }
}

bool isStay(Json row) => row['stay_booking'] as bool? ??
    RegExp(r'فنادق|فندق|منتجع|شاليه|فيلا|فيلات|إقامة|اقامة|hotel|resort|chalet|villa|accommodation',caseSensitive:false)
        .hasMatch(row['category']?.toString() ?? '');

class OrderForm extends StatefulWidget {
  const OrderForm(this.row, this.booking, {super.key,this.initialNotes=''});
  final String initialNotes;
  final Json row;
  final bool booking;
  @override
  State<OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<OrderForm> {
  String? appointment;
  late String notes = widget.initialNotes;
  String guests = '1', rooms='1', error = '';
  String? departure;
  bool get stay => widget.booking && isStay(widget.row);
  Future<void> pickDeparture() async {
    if(appointment==null)return;
    final day=DateTime.parse(appointment!);
    final next=DateTime(day.year,day.month,day.day+1);
    final date=await showDatePicker(context:context,firstDate:next,lastDate:next.add(const Duration(days:364)));
    if(date!=null && mounted)setState((){departure=date.toIso8601String().substring(0,10);});
  }
  bool busy = false;
  Future<void> pick() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 3),
    );
    if (date == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (t != null && mounted) {
      if (departure != null && !DateTime.parse(departure!).isAfter(date)) departure=null;
      setState(
        () => appointment =
            "${date.toIso8601String().substring(0, 10)} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}",
      );
    }
  }

  Future<void> send(bool ar) async {
    if (busy) return;
    final count = int.tryParse(guests);
    final roomCount=int.tryParse(rooms);
    if(stay && (departure==null||roomCount==null||roomCount<1||roomCount>(count??0))){
      setState(()=>error=ar?'اختار موعد الوصول والمغادرة وراجع عدد الغرف والأفراد':'Check arrival, departure, rooms and guests');
      return;
    }
    if (widget.booking
        ? (appointment == null || count == null || count < 1 || count > 1000)
        : notes.trim().isEmpty) {
      setState(
        () => error = ar ? 'راجع البيانات المطلوبة' : 'Check required fields',
      );
      return;
    }
    setState(() => busy = true);
    try {
      await api(
        "/listings/${widget.row['id']}/orders",
        method: 'POST',
        data: {
          'kind': widget.booking ? 'booking' : 'service',
          if (widget.booking) ...{'appointment': appointment, 'guests': count},
          if(stay && widget.row['stay_booking']==true)...{'check_out':departure,'rooms':roomCount},
          'notes': stay && widget.row['stay_booking']!=true
              ? 'المغادرة: $departure | عدد الغرف: $roomCount\n${notes.trim()}'
              : notes.trim(),
        },
      );
      orderVersion.value++;
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) setState(() => error = problem(e, ar));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    return TravelScaffold(
      appBar: AppBar(
        title: Text(
          widget.booking
              ? stay ? (ar?'طلب حجز إقامة':'Request a stay') : (ar ? 'حجز موعد' : 'Book a visit')
              : (ar ? 'طلب خدمة' : 'Request service'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              widget.row['name'],
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (widget.booking) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month),
                title: Text(
                  stay ? (ar?'الوصول بتوقيت القاهرة':'Check-in · Cairo time') : ar
                      ? 'التاريخ والوقت بتوقيت القاهرة'
                      : 'Date and time in Cairo',
                ),
                subtitle: Text(
                  appointment ?? (ar ? 'اختار الموعد' : 'Select appointment'),
                ),
                onTap: pick,
              ),
              if(stay)...[
                ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.hotel_outlined),
                  title:Text(ar?'تاريخ المغادرة':'Check-out'),
                  subtitle:Text(departure??(ar?'اختر الوصول أولًا':'Select arrival first')),
                  onTap:appointment==null?null:pickDeparture),
                TextFormField(initialValue:rooms,keyboardType:TextInputType.number,
                  decoration:InputDecoration(labelText:ar?'عدد الغرف':'Rooms'),onChanged:(v)=>rooms=v),
              ],
              TextFormField(
                initialValue: guests,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: ar ? 'عدد الأفراد' : 'Guests',
                ),
                onChanged: (v) => guests = v,
              ),
            ],
            TextFormField(
              initialValue:notes,
              maxLines: 4,
              maxLength: stay?1900:2000,
              onChanged: (v) => notes = v,
              decoration: InputDecoration(
                labelText: widget.booking
                    ? (ar ? 'ملاحظات اختيارية' : 'Optional notes')
                    : (ar
                          ? 'تفاصيل الخدمة المطلوبة'
                          : 'Required service details'),
              ),
            ),
            Text(ar?'طلبك بانتظار مراجعة الإدارة. تواصل مع مقدم الخدمة لتأكيد السعر والتوافر.':'Requests require review. Confirm rates and availability with the provider.'),
            if (error.isNotEmpty)
              Text(error, style: const TextStyle(color: Colors.red)),
            FilledButton(
              onPressed: busy ? null : () => send(ar),
              child: Text(
                busy ? '…' : (ar ? 'إرسال الطلب للمراجعة' : 'Submit request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderActions extends StatelessWidget {
  const OrderActions(this.row, {super.key,this.itemNotes});
  final String? itemNotes;
  final Json row;
  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    return Wrap(
      spacing: 8,
      children: [
        for (final kind in ['booking', 'service'])
          if ((itemNotes==null||kind=='service') && [kind, 'both'].contains(row['order_mode']))
            FilledButton(
              onPressed: () async {
                if (!signed && !await login(context)) return;
                if (!context.mounted) return;
                final ok = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderForm(row, kind == 'booking',initialNotes:itemNotes??''),
                  ),
                );
                if (ok == true && context.mounted)
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ar
                            ? 'تم إرسال طلبك للمراجعة'
                            : 'Request submitted for review',
                      ),
                    ),
                  );
              },
              child: Text(
                kind == 'booking'
                    ? isStay(row)?(ar?'احجز إقامة':'Book a stay'):(ar ? 'احجز الآن' : 'Book now')
                    : itemNotes!=null?(ar?'اطلب الصنف':'Request item'):(ar ? 'اطلب الخدمة' : 'Request service'),
              ),
            ),
      ],
    );
  }
}

class TravelSettings extends StatefulWidget {
  const TravelSettings({super.key});
  @override
  State<TravelSettings> createState() => _TravelSettingsState();
}

class _TravelSettingsState extends State<TravelSettings> {
  bool startList = cache.readBoolean('startList');
  void page(String slug, String title) {
    final future = api('/general/default-pages/$slug', auth: false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (c) => TravelScaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(
            child: FutureBuilder<Json>(
              future: future,
              builder: (_, s) {
                if (s.connectionState != ConnectionState.done)
                  return const Center(child: CircularProgressIndicator());
                final row = s.data?['data'] ?? s.data;
                final body = row is Map ? row['body'] : null;
                final content = body is Map
                    ? body[arabic(c) ? 'ar' : 'en']
                    : body;
                if (content == null || content.toString().trim().isEmpty)
                  return Center(
                    child: Text(
                      arabic(c)
                          ? 'المحتوى غير متاح حاليا'
                          : 'Content unavailable',
                    ),
                  );
                return ListView(
                  padding: const EdgeInsets.all(22),
                  children: [HtmlWidget(content.toString())],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    return TravelScaffold(
      appBar: AppBar(title: Text(ar ? 'الإعدادات' : 'Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (signed)
              for (final password in [false, true])
                ListTile(
                  leading: Icon(
                    password ? Icons.lock_outline : Icons.person_outline,
                  ),
                  title: Text(
                    password
                        ? (ar ? 'تغيير كلمة المرور' : 'Change password')
                        : (ar ? 'تعديل الاسم' : 'Edit name'),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AccountEdit(password)),
                  ),
                ),
            Card(
              color: Colors.white,
              child: Column(
                children: [
                  const LanguageChoice(),
                  const SizedBox(height: 16),

                  ListTile(
                    leading: const Icon(Icons.format_size),
                    title: Text(ar ? 'حجم الخط' : 'Text size'),
                  ),
                  SegmentedButton<double>(
                    segments: [
                      ButtonSegment(
                        value: 1.0,
                        label: Text(ar ? 'عادي' : 'Default'),
                      ),
                      ButtonSegment(
                        value: 1.1,
                        label: Text(ar ? 'كبير' : 'Large'),
                      ),
                      ButtonSegment(
                        value: 1.2,
                        label: Text(ar ? 'أكبر' : 'Larger'),
                      ),
                    ],
                    selected: {textFactor},
                    onSelectionChanged: (v) async {
                      await cache.preferences.setDouble('readingSize', v.first);
                      displayRevision.value++;
                      if (mounted) setState(() {});
                    },
                  ),
                  CheckboxListTile(
                    title: Text(ar ? 'تقليل الحركة' : 'Reduce motion'),
                    value: reducedMotion,
                    onChanged: (v) async {
                      await cache.preferences.setBool(
                        'reduceMotion',
                        v == true,
                      );
                      displayRevision.value++;
                      if (mounted) setState(() {});
                    },
                  ),
                  SwitchListTile(
                    value: startList,
                    title: Text(
                      ar
                          ? 'عرض القائمة أولًا في استكشف'
                          : 'Open Explore in list view',
                    ),
                    onChanged: (v) async {
                      await cache.preferences.setBool('startList', v);
                      if (mounted) {
                        setState(() => startList = v);
                        session.value++;
                      }
                    },
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(ar ? 'شاشات الترحيب' : 'Welcome tour'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const Welcome(replay: true)),
              ),
            ),
            for (final p in {
              'privacy-policy': ar ? 'سياسة الخصوصية' : 'Privacy policy',
              'about-us': ar ? 'عن فيومة' : 'About Fayouma',
            }.entries)
              ListTile(
                leading: Icon(
                  p.key == 'about-us'
                      ? Icons.info_outline
                      : Icons.privacy_tip_outlined,
                ),
                title: Text(p.value),
                onTap: () => page(p.key, p.value),
              ),
            const SizedBox(height: 18),
            const Center(child: Text('Fayouma · ${Config.APP_VERSION}')),
          ],
        ),
      ),
    );
  }
}

class AccountEdit extends StatefulWidget {
  const AccountEdit(this.password, {super.key});
  final bool password;
  @override
  State<AccountEdit> createState() => _AccountEditState();
}

class _AccountEditState extends State<AccountEdit> {
  String value = '', confirm = '', error = '';
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final ar = arabic(context), pw = widget.password;
    return TravelScaffold(
      appBar: AppBar(
        title: Text(
          pw
              ? (ar ? 'تغيير كلمة المرور' : 'Change password')
              : (ar ? 'تعديل الاسم' : 'Edit name'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            TextField(
              obscureText: pw,
              enabled: !busy,
              onChanged: (v) => value = v,
              decoration: InputDecoration(
                labelText: pw
                    ? (ar ? 'كلمة المرور الجديدة' : 'New password')
                    : (ar ? 'الاسم الجديد' : 'New name'),
              ),
            ),
            if (pw)
              TextField(
                obscureText: true,
                enabled: !busy,
                onChanged: (v) => confirm = v,
                decoration: InputDecoration(
                  labelText: ar ? 'تأكيد كلمة المرور' : 'Confirm password',
                ),
              ),
            Text(error, style: const TextStyle(color: Colors.red)),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (value.trim().isEmpty || (pw && confirm != value)) {
                        setState(
                          () =>
                              error = ar ? 'راجع البيانات' : 'Check your input',
                        );
                        return;
                      }
                      setState(() => busy = true);
                      try {
                        if (pw) {
                          await api(
                            '/profile/update-password',
                            method: 'PUT',
                            data: {
                              'password': value,
                              'password_confirmation': confirm,
                            },
                          );
                        } else {
                          await api(
                            '/profile/update',
                            method: 'POST',
                            data: {'name': value.trim()},
                          );
                          await cache.storage.write(
                            key: CachingKey.USERNAME,
                            value: value.trim(),
                          );
                          session.value++;
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(ar ? 'تم الحفظ' : 'Saved')),
                          );
                          Navigator.pop(context);
                        }
                      } catch (e) {
                        if (mounted) setState(() => error = problem(e, ar));
                      } finally {
                        if (mounted) setState(() => busy = false);
                      }
                    },
              child: Text(ar ? 'حفظ' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class LanguageChoice extends StatelessWidget {
  const LanguageChoice({super.key});
  @override
  Widget build(BuildContext context) {
    final ar = arabic(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.translate, color: sea),
            title: Text(ar ? 'اللغة' : 'Language'),
          ),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ar', label: Text('العربية')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {ar ? 'ar' : 'en'},
            onSelectionChanged: (values) => context.read<AppBloc>().add(
              LocalizationChanged(Locale(values.first)),
            ),
          ),
        ],
      ),
    );
  }
}
