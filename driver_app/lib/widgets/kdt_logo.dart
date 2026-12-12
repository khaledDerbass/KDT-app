import 'package:material_ui/material_ui.dart';

class KdtBrandLanguage extends InheritedNotifier<ValueNotifier<String>> {
  const KdtBrandLanguage(
      {super.key,
      required ValueNotifier<String> language,
      required super.child})
      : super(notifier: language);
  static final ValueNotifier<String> _fallback = ValueNotifier<String>('en');
  static ValueNotifier<String> of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<KdtBrandLanguage>()
          ?.notifier ??
      _fallback;
}

class KdtLogo extends StatelessWidget {
  final double size;
  final Color? color;
  const KdtLogo({super.key, this.size = 30, this.color});
  @override
  Widget build(BuildContext context) {
    final language = KdtBrandLanguage.of(context);
    return ValueListenableBuilder<String>(
        valueListenable: language,
        builder: (context, arabic, child) {
          final ink = color ??
              DefaultTextStyle.of(context).style.color ??
              const Color(0xFF800020);
          return Semantics(
            label: arabic == 'ar' ? 'كدت' : 'KDT',
            child: ExcludeSemantics(
                child: Image.asset(
              arabic == 'ar'
                  ? 'assets/branding/ar.png'
                  : 'assets/branding/en.png',
              height: size,
              fit: BoxFit.contain,
              color: ink,
              colorBlendMode: BlendMode.srcIn,
              errorBuilder: (context, error, stack) => Text(
                  arabic == 'ar' ? 'كدت' : 'KDT',
                  style: TextStyle(
                      color: ink,
                      fontSize: size * 0.7,
                      fontWeight: FontWeight.w900)),
            )),
          );
        });
  }
}

class KdtLanguageButton extends StatelessWidget {
  final Color? color;
  const KdtLanguageButton({super.key, this.color});
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
      icon: Icon(Icons.language, color: color),
      onSelected: (v) => KdtBrandLanguage.of(context).value = v,
      itemBuilder: (_) => const [
            PopupMenuItem(value: 'en', child: Text('English')),
            PopupMenuItem(value: 'ar', child: Text('العربية')),
            PopupMenuItem(value: 'de', child: Text('Deutsch'))
          ]);
}

class LanguageItems extends StatelessWidget {
  const LanguageItems({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
        ListTile(
            leading: const Icon(Icons.language),
            title: Text(tr(context, 'Language'))),
        for (final entry in const {
          'en': 'English',
          'ar': 'العربية',
          'de': 'Deutsch'
        }.entries)
          ListTile(
              title: Text(entry.value),
              selected: KdtBrandLanguage.of(context).value == entry.key,
              onTap: () => KdtBrandLanguage.of(context).value = entry.key)
      ]);
}

class KdtDrawer extends StatelessWidget {
  const KdtDrawer({super.key});
  @override
  Widget build(BuildContext context) => Drawer(
          child: SafeArea(
              child: ListView(children: [
        const DrawerHeader(child: Center(child: KdtLogo(size: 48))),
        const LanguageItems(),
        if (Navigator.of(context).canPop())
          ListTile(
              leading: const Icon(Icons.arrow_back),
              title: const LText('Back'),
              onTap: () {
                final nav = Navigator.of(context);
                nav.pop();
                nav.maybePop();
              })
      ])));
}

Widget brandTitle(Widget page) =>
    Row(mainAxisSize: MainAxisSize.min, children: [
      const KdtLogo(color: Colors.white, size: 26),
      const SizedBox(width: 12),
      Flexible(child: page)
    ]);
String tr(BuildContext context, String value) {
  final lang = KdtBrandLanguage.of(context).value;
  if (lang == 'en') return value;
  final dict = lang == 'ar' ? _ar : _de;
  if (dict.containsKey(value)) return dict[value]!;
  var result = value;
  for (final key in _fragments) {
    result = result.replaceAll(key, dict[key]!);
  }
  if (value.contains(' → ')) {
    result = result.split(' → ').map((v) => dict[v] ?? v).join(' → ');
  }
  return result;
}

class LText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  const LText(this.data,
      {super.key, this.style, this.textAlign, this.maxLines, this.overflow});
  @override
  Widget build(BuildContext context) => Text(tr(context, data),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow);
}

const _ar = <String, String>{
  "Email address": "البريد الإلكتروني",
  "Enter a valid email": "أدخل بريداً إلكترونياً صالحاً",
  "Password": "كلمة المرور",
  "Enter a valid password (12 characters for registration)":
      "أدخل كلمة مرور صالحة (12 حرفاً للتسجيل)",
  "Register": "تسجيل",
  "Sign in": "تسجيل الدخول",
  "Invalid credentials or expired session": "بيانات غير صحيحة أو انتهت الجلسة",
  "Access denied": "الوصول مرفوض",
  "Account already exists": "الحساب موجود بالفعل",
  "Check your account details": "تحقق من بيانات الحساب",
  "Server request failed": "فشل طلب الخادم",
  "Wrong account type": "نوع الحساب غير صحيح",
  "Connection or session storage failed": "فشل الاتصال أو تخزين الجلسة",
  "Retry": "إعادة المحاولة",
  "Back": "رجوع",
  "Could not get location. Check permissions and retry.":
      "تعذر تحديد الموقع. تحقق من الأذونات وأعد المحاولة.",
  "Language": "اللغة",
  "Home": "الرئيسية",
  "History": "السجل",
  "Earnings": "الأرباح",
  "Internal Ride": "رحلة داخلية",
  "Governorates": "المحافظات",
  "University Rides": "رحلات الجامعة",
  "Shared ride history": "سجل الرحلات المشتركة",
  "No demo bookings yet": "لا حجوزات تجريبية بعد",
  "Sign out": "تسجيل الخروج",
  "Welcome, ": "مرحباً، ",
  "Choose your transportation service": "اختر خدمة النقل",
  "مشاوير داخل المحافظة • Local private rides": "رحلات خاصة داخل المحافظة",
  "بين المحافظات • Shared seats or private car": "مقاعد مشتركة أو سيارة خاصة",
  "مشاوير الجامعات • JUST transportation":
      "النقل إلى جامعة العلوم والتكنولوجيا",
  "Other services": "خدمات أخرى",
  "Gift delivery": "توصيل الهدايا",
  "Parcel delivery": "توصيل الطرود",
  "Coming soon. Delivery pricing and dispatch are not configured.":
      "قريباً. أسعار التوصيل والإرسال غير محددة.",
  "Coming soon": "قريباً",
  "Demo mode • No real reservations or payments":
      "وضع تجريبي • لا حجوزات أو مدفوعات حقيقية",
  "Create your account": "أنشئ حسابك",
  "Welcome back": "مرحباً بعودتك",
  "Demo access — no SMS or account is created.":
      "دخول تجريبي دون رسالة أو إنشاء حساب.",
  "Full name": "الاسم الكامل",
  "Enter your name": "أدخل اسمك",
  "Phone number": "رقم الهاتف",
  "Enter 9 digits starting with 7": "أدخل ٩ أرقام تبدأ بـ٧",
  "Continue in demo": "متابعة تجريبية",
  "Already registered? Sign in": "مسجل مسبقاً؟ سجل الدخول",
  "Create an account": "إنشاء حساب",
  "Your ride. Your Jordan.": "رحلتك. أردنك.",
  "Get started": "ابدأ",
  "Plan your journey": "خطط لرحلتك",
  "Fixed fares per passenger. Only configured routes are shown.":
      "أسعار ثابتة لكل راكب. تظهر المسارات المحددة فقط.",
  "Detecting location...": "جارٍ تحديد الموقع...",
  "Location unavailable": "الموقع غير متاح",
  "Departure campus": "حرم الانطلاق",
  "Current governorate • automatic GPS": "المحافظة الحالية • تحديد تلقائي",
  "Unable to detect your governorate. Allow location access and retry.":
      "تعذر تحديد المحافظة. اسمح بالوصول للموقع وأعد المحاولة.",
  "No configured routes from your governorate yet.":
      "لا مسارات محددة من محافظتك بعد.",
  "Where would you like to go?": "إلى أين تريد الذهاب؟",
  "Available trips only": "الرحلات المتاحة فقط",
  "Private — entire car": "خاص — السيارة كاملة",
  "Shared seats are unavailable in private mode":
      "المقاعد المشتركة غير متاحة في الوضع الخاص",
  "Cancel private selection and start again":
      "إلغاء الاختيار الخاص والبدء مجدداً",
  "Example drivers and departure times — demo only":
      "سائقون ومواعيد افتراضية — للتجربة فقط",
  "Choose a destination to see trips.": "اختر وجهة لعرض الرحلات.",
  "No matching trips. Try changing your filters.":
      "لا رحلات مطابقة. غيّر عوامل التصفية.",
  "Departed": "انطلقت",
  "Private reservation": "حجز خاص",
  "View booking options": "عرض خيارات الحجز",
  "Unavailable — car not fully available": "غير متاح — السيارة ليست فارغة",
  "Entire car • Price pending confirmation":
      "السيارة كاملة • السعر بانتظار التأكيد",
  "Seats needed": "المقاعد المطلوبة",
  "Reserved": "محجوز",
  "Selected": "مختار",
  "Available": "متاح",
  "Total: Price pending confirmation": "المجموع: السعر بانتظار التأكيد",
  "Entire vehicle reserved exclusively for you.": "السيارة محجوزة لك وحدك.",
  "Shared fares do not increase if the driver departs with empty seats.":
      "لا تزيد أجرة المشاركة عند الانطلاق بمقاعد فارغة.",
  "Booking unavailable": "الحجز غير متاح",
  "Reserve entire car (demo)": "احجز السيارة كاملة (تجريبي)",
  "Reserve seats (demo)": "احجز المقاعد (تجريبي)",
  "Demo only — bookings reset when you reload or sign out.":
      "تجريبي فقط — تُمسح الحجوزات عند إعادة التحميل أو الخروج.",
  "Select your destination": "اختر وجهتك",
  "No addresses found. Try another search.": "لم توجد عناوين. جرّب بحثاً آخر.",
  "Address search or map unavailable. Please retry.":
      "البحث أو الخريطة غير متاحين. أعد المحاولة.",
  "Search and select a destination first": "ابحث واختر وجهة أولاً",
  "Select a pickup location first": "اختر موقع الانطلاق أولاً",
  "Confirm demo ride": "تأكيد الرحلة التجريبية",
  "Cancel": "إلغاء",
  "Open demo trip meter": "فتح عداد الرحلة التجريبي",
  "Ride history": "سجل الرحلات",
  "No demo rides yet": "لا رحلات تجريبية بعد",
  "Demo ride": "رحلة تجريبية",
  "Where are you going?": "إلى أين تذهب؟",
  "Pickup not selected": "لم يُحدد موقع الانطلاق",
  "Finding pickup address...": "جارٍ البحث عن عنوان الانطلاق...",
  "Use my current location": "استخدم موقعي الحالي",
  "Retry pickup address": "إعادة محاولة عنوان الانطلاق",
  "Set pickup on map": "حدد الانطلاق على الخريطة",
  "Set destination on map": "حدد الوجهة على الخريطة",
  "Selected map location": "الموقع المحدد على الخريطة",
  "Finding destination address...": "جارٍ البحث عن عنوان الوجهة...",
  "Find destination address": "ابحث عن عنوان الوجهة",
  "Calculating route...": "جارٍ حساب المسار...",
  "Choose a ride": "اختر رحلة",
  "Demo mode": "وضع تجريبي",
  "Demo trip meter": "عداد الرحلة التجريبي",
  "Simulation only: distance and waiting are controlled manually. No real charges.":
      "محاكاة فقط: المسافة والانتظار يدويان. لا رسوم حقيقية.",
  "Night waiting rate": "تعرفة الانتظار الليلية",
  "Start demo trip": "بدء الرحلة التجريبية",
  "Stop waiting": "إيقاف الانتظار",
  "Start chargeable waiting": "بدء الانتظار المدفوع",
  "Complete demo trip": "إنهاء الرحلة التجريبية",
  "Create trip": "إنشاء رحلة",
  "Publish demo trip": "نشر رحلة تجريبية",
  "Simulate passenger booking": "محاكاة حجز راكب",
  "Passenger name": "اسم الراكب",
  "Entire car": "السيارة كاملة",
  "Confirm demo booking": "تأكيد الحجز التجريبي",
  "Remove demo reservation": "حذف الحجز التجريبي",
  "Demo booking": "حجز تجريبي",
  "Close bookings": "إغلاق الحجوزات",
  "Start trip": "بدء الرحلة",
  "Complete trip": "إنهاء الرحلة",
  "Cancel trip": "إلغاء الرحلة",
  "DEMO MODE • Local data only": "وضع تجريبي • بيانات محلية فقط",
  "Online (demo)": "متصل (تجريبي)",
  "Offline": "غير متصل",
  "Availability is not broadcast yet": "لا يتم بث التوفر بعد",
  "Completed trip gross fares": "إجمالي أجور الرحلات المكتملة",
  "Create shared / private trip": "إنشاء رحلة مشتركة / خاصة",
  "Active trips": "الرحلات النشطة",
  "No active trips": "لا رحلات نشطة",
  "Internal ride requests": "طلبات الرحلات الداخلية",
  "Requires passenger backend connection": "يتطلب اتصالاً بخادم الركاب",
  "Gift and parcel requests": "طلبات الهدايا والطرود",
  "Coming later": "لاحقاً",
  "Trip history": "سجل الرحلات",
  "No past trips": "لا رحلات سابقة",
  "Demo totals before commission, expenses or payouts.":
      "إجماليات تجريبية قبل العمولة والمصاريف والمدفوعات.",
  "Allow location access in browser or device settings.":
      "اسمح بالوصول للموقع في إعدادات المتصفح أو الجهاز.",
  "Enable location services and try again.": "فعّل خدمات الموقع وأعد المحاولة.",
  "Driving route unavailable. Retry.": "مسار القيادة غير متاح. أعد المحاولة.",
  "Map drawing failed. Retry.": "تعذر رسم الخريطة. أعد المحاولة.",
  "Location found, but map centering failed.":
      "تم تحديد الموقع لكن تعذر توسيط الخريطة.",
  "Amman": "عمّان",
  "Irbid": "إربد",
  "Zarqa": "الزرقاء",
  "JUST": "جامعة العلوم والتكنولوجيا",
  "Shared": "مشترك",
  "Private": "خاص",
  "Not configured": "غير محدد",
  "price pending confirmation": "السعر بانتظار التأكيد",
  "per seat": "لكل مقعد",
  "per passenger": "لكل راكب",
  " / seat": " / مقعد",
  " for entire car": " للسيارة كاملة",
  "From ": "من ",
  "Total: ": "المجموع: ",
  "Pickup: ": "الانطلاق: ",
  "Destination: ": "الوجهة: ",
  "Elapsed trip: ": "مدة الرحلة: ",
  "Chargeable waiting: ": "الانتظار المدفوع: ",
  "Simulated distance: ": "المسافة المحاكاة: ",
  "Gross fare: ": "الأجرة الإجمالية: ",
  "Gross completed fares: ": "إجمالي الأجور المكتملة: ",
  " passenger(s)": " راكب",
  " passengers": " ركاب",
  " bookable seats": " مقاعد قابلة للحجز",
  " reserved": " محجوز",
  " available": " متاح",
  " trips": " رحلات",
  "Private car": "سيارة خاصة",
  "(estimate, excludes waiting)": "(تقديري، دون الانتظار)",
  "open": "مفتوح",
  "closed": "مغلق",
  "driving": "جارية",
  "completed": "مكتملة",
  "cancelled": "ملغاة",
};
const _de = <String, String>{
  "Email address": "E-Mail-Adresse",
  "Enter a valid email": "Gültige E-Mail eingeben",
  "Password": "Passwort",
  "Enter a valid password (12 characters for registration)":
      "Gültiges Passwort eingeben (12 Zeichen bei Registrierung)",
  "Register": "Registrieren",
  "Sign in": "Anmelden",
  "Invalid credentials or expired session":
      "Ungültige Daten oder Sitzung abgelaufen",
  "Access denied": "Zugriff verweigert",
  "Account already exists": "Konto existiert bereits",
  "Check your account details": "Kontodaten prüfen",
  "Server request failed": "Serveranfrage fehlgeschlagen",
  "Wrong account type": "Falscher Kontotyp",
  "Connection or session storage failed":
      "Verbindung oder Sitzungsspeicher fehlgeschlagen",
  "Retry": "Erneut versuchen",
  "Back": "Zurück",
  "Could not get location. Check permissions and retry.":
      "Standort nicht verfügbar. Berechtigungen prüfen und erneut versuchen.",
  "Language": "Sprache",
  "Home": "Startseite",
  "History": "Verlauf",
  "Earnings": "Einnahmen",
  "Internal Ride": "Stadtfahrt",
  "Governorates": "Gouvernements",
  "University Rides": "Universitätsfahrten",
  "Shared ride history": "Verlauf gemeinsamer Fahrten",
  "No demo bookings yet": "Noch keine Testbuchungen",
  "Sign out": "Abmelden",
  "Welcome, ": "Willkommen, ",
  "Choose your transportation service": "Wählen Sie Ihren Fahrdienst",
  "مشاوير داخل المحافظة • Local private rides":
      "Private Fahrten innerhalb des Gouvernements",
  "بين المحافظات • Shared seats or private car":
      "Gemeinsame Sitzplätze oder Privatwagen",
  "مشاوير الجامعات • JUST transportation": "Fahrten zur JUST",
  "Other services": "Weitere Dienste",
  "Gift delivery": "Geschenkzustellung",
  "Parcel delivery": "Paketzustellung",
  "Coming soon. Delivery pricing and dispatch are not configured.":
      "Demnächst. Lieferpreise und Disposition sind nicht eingerichtet.",
  "Coming soon": "Demnächst",
  "Demo mode • No real reservations or payments":
      "Testmodus • Keine echten Buchungen oder Zahlungen",
  "Create your account": "Konto erstellen",
  "Welcome back": "Willkommen zurück",
  "Demo access — no SMS or account is created.":
      "Testzugang ohne SMS oder Kontoerstellung.",
  "Full name": "Vollständiger Name",
  "Enter your name": "Namen eingeben",
  "Phone number": "Telefonnummer",
  "Enter 9 digits starting with 7": "9 Ziffern beginnend mit 7 eingeben",
  "Continue in demo": "Im Testmodus fortfahren",
  "Already registered? Sign in": "Bereits registriert? Anmelden",
  "Create an account": "Konto erstellen",
  "Your ride. Your Jordan.": "Deine Fahrt. Dein Jordanien.",
  "Get started": "Loslegen",
  "Plan your journey": "Fahrt planen",
  "Fixed fares per passenger. Only configured routes are shown.":
      "Festpreise pro Fahrgast. Nur eingerichtete Strecken werden angezeigt.",
  "Detecting location...": "Standort wird ermittelt...",
  "Location unavailable": "Standort nicht verfügbar",
  "Departure campus": "Abfahrtscampus",
  "Current governorate • automatic GPS":
      "Aktuelles Gouvernement • GPS automatisch",
  "Unable to detect your governorate. Allow location access and retry.":
      "Gouvernement nicht erkannt. Standortzugriff erlauben und erneut versuchen.",
  "No configured routes from your governorate yet.":
      "Noch keine Strecken aus Ihrem Gouvernement.",
  "Where would you like to go?": "Wohin möchten Sie fahren?",
  "Available trips only": "Nur verfügbare Fahrten",
  "Private — entire car": "Privat — ganzes Fahrzeug",
  "Shared seats are unavailable in private mode":
      "Im Privatmodus sind keine geteilten Plätze verfügbar",
  "Cancel private selection and start again":
      "Privatauswahl abbrechen und neu beginnen",
  "Example drivers and departure times — demo only":
      "Beispielfahrer und Abfahrtszeiten — nur Test",
  "Choose a destination to see trips.":
      "Ziel auswählen, um Fahrten anzuzeigen.",
  "No matching trips. Try changing your filters.":
      "Keine passenden Fahrten. Filter ändern.",
  "Departed": "Abgefahren",
  "Private reservation": "Privatbuchung",
  "View booking options": "Buchungsoptionen anzeigen",
  "Unavailable — car not fully available":
      "Nicht verfügbar — Fahrzeug nicht vollständig frei",
  "Entire car • Price pending confirmation":
      "Ganzes Fahrzeug • Preis noch offen",
  "Seats needed": "Benötigte Plätze",
  "Reserved": "Reserviert",
  "Selected": "Ausgewählt",
  "Available": "Verfügbar",
  "Total: Price pending confirmation": "Gesamt: Preis noch offen",
  "Entire vehicle reserved exclusively for you.":
      "Das gesamte Fahrzeug ist exklusiv für Sie reserviert.",
  "Shared fares do not increase if the driver departs with empty seats.":
      "Der geteilte Fahrpreis steigt bei freien Plätzen nicht.",
  "Booking unavailable": "Buchung nicht verfügbar",
  "Reserve entire car (demo)": "Ganzes Fahrzeug buchen (Test)",
  "Reserve seats (demo)": "Plätze buchen (Test)",
  "Demo only — bookings reset when you reload or sign out.":
      "Nur Test — Buchungen werden beim Neuladen oder Abmelden zurückgesetzt.",
  "Select your destination": "Ziel auswählen",
  "No addresses found. Try another search.":
      "Keine Adressen gefunden. Andere Suche versuchen.",
  "Address search or map unavailable. Please retry.":
      "Adresssuche oder Karte nicht verfügbar. Erneut versuchen.",
  "Search and select a destination first":
      "Zuerst ein Ziel suchen und auswählen",
  "Select a pickup location first": "Zuerst Abholort auswählen",
  "Confirm demo ride": "Testfahrt bestätigen",
  "Cancel": "Abbrechen",
  "Open demo trip meter": "Testtaxameter öffnen",
  "Ride history": "Fahrtenverlauf",
  "No demo rides yet": "Noch keine Testfahrten",
  "Demo ride": "Testfahrt",
  "Where are you going?": "Wohin fahren Sie?",
  "Pickup not selected": "Abholort nicht ausgewählt",
  "Finding pickup address...": "Abholadresse wird gesucht...",
  "Use my current location": "Aktuellen Standort verwenden",
  "Retry pickup address": "Abholadresse erneut suchen",
  "Set pickup on map": "Abholort auf Karte setzen",
  "Set destination on map": "Ziel auf Karte setzen",
  "Selected map location": "Ausgewählter Kartenort",
  "Finding destination address...": "Zieladresse wird gesucht...",
  "Find destination address": "Zieladresse suchen",
  "Calculating route...": "Route wird berechnet...",
  "Choose a ride": "Fahrt auswählen",
  "Demo mode": "Testmodus",
  "Demo trip meter": "Testtaxameter",
  "Simulation only: distance and waiting are controlled manually. No real charges.":
      "Nur Simulation: Strecke und Wartezeit werden manuell gesteuert. Keine echten Kosten.",
  "Night waiting rate": "Nachtwartetarif",
  "Start demo trip": "Testfahrt starten",
  "Stop waiting": "Warten beenden",
  "Start chargeable waiting": "Kostenpflichtiges Warten starten",
  "Complete demo trip": "Testfahrt abschließen",
  "Create trip": "Fahrt erstellen",
  "Publish demo trip": "Testfahrt veröffentlichen",
  "Simulate passenger booking": "Fahrgastbuchung simulieren",
  "Passenger name": "Name des Fahrgasts",
  "Entire car": "Ganzes Fahrzeug",
  "Confirm demo booking": "Testbuchung bestätigen",
  "Remove demo reservation": "Testbuchung entfernen",
  "Demo booking": "Testbuchung",
  "Close bookings": "Buchungen schließen",
  "Start trip": "Fahrt starten",
  "Complete trip": "Fahrt abschließen",
  "Cancel trip": "Fahrt abbrechen",
  "DEMO MODE • Local data only": "TESTMODUS • Nur lokale Daten",
  "Online (demo)": "Online (Test)",
  "Offline": "Offline",
  "Availability is not broadcast yet":
      "Verfügbarkeit wird noch nicht übertragen",
  "Completed trip gross fares": "Bruttofahrpreise abgeschlossener Fahrten",
  "Create shared / private trip": "Gemeinsame / private Fahrt erstellen",
  "Active trips": "Aktive Fahrten",
  "No active trips": "Keine aktiven Fahrten",
  "Internal ride requests": "Stadtfahrtanfragen",
  "Requires passenger backend connection":
      "Benötigt Verbindung zum Fahrgast-Backend",
  "Gift and parcel requests": "Geschenk- und Paketanfragen",
  "Coming later": "Später",
  "Trip history": "Fahrtenverlauf",
  "No past trips": "Keine vergangenen Fahrten",
  "Demo totals before commission, expenses or payouts.":
      "Testsummen vor Provision, Ausgaben oder Auszahlungen.",
  "Allow location access in browser or device settings.":
      "Standortzugriff in Browser- oder Geräteeinstellungen erlauben.",
  "Enable location services and try again.":
      "Standortdienste aktivieren und erneut versuchen.",
  "Driving route unavailable. Retry.":
      "Fahrroute nicht verfügbar. Erneut versuchen.",
  "Map drawing failed. Retry.":
      "Kartendarstellung fehlgeschlagen. Erneut versuchen.",
  "Location found, but map centering failed.":
      "Standort gefunden, Karte konnte nicht zentriert werden.",
  "Amman": "Amman",
  "Irbid": "Irbid",
  "Zarqa": "Zarqa",
  "JUST": "JUST",
  "Shared": "Geteilt",
  "Private": "Privat",
  "Not configured": "Nicht eingerichtet",
  "price pending confirmation": "Preis noch offen",
  "per seat": "pro Platz",
  "per passenger": "pro Fahrgast",
  " / seat": " / Platz",
  " for entire car": " für das ganze Fahrzeug",
  "From ": "Von ",
  "Total: ": "Gesamt: ",
  "Pickup: ": "Abholung: ",
  "Destination: ": "Ziel: ",
  "Elapsed trip: ": "Fahrtdauer: ",
  "Chargeable waiting: ": "Kostenpflichtige Wartezeit: ",
  "Simulated distance: ": "Simulierte Strecke: ",
  "Gross fare: ": "Bruttofahrpreis: ",
  "Gross completed fares: ": "Abgeschlossene Bruttofahrpreise: ",
  " passenger(s)": " Fahrgast/Fahrgäste",
  " passengers": " Fahrgäste",
  " bookable seats": " buchbare Plätze",
  " reserved": " reserviert",
  " available": " verfügbar",
  " trips": " Fahrten",
  "Private car": "Privatwagen",
  "(estimate, excludes waiting)": "(Schätzung, ohne Wartezeit)",
  "open": "Offen",
  "closed": "Geschlossen",
  "driving": "Unterwegs",
  "completed": "Abgeschlossen",
  "cancelled": "Storniert",
};
const _fragments = <String>[
  "(estimate, excludes waiting)",
  "price pending confirmation",
  "Gross completed fares: ",
  "Chargeable waiting: ",
  "Simulated distance: ",
  " for entire car",
  " bookable seats",
  "Not configured",
  "Elapsed trip: ",
  "per passenger",
  "Destination: ",
  " passenger(s)",
  "Gross fare: ",
  " passengers",
  "Private car",
  " available",
  "Welcome, ",
  " reserved",
  "per seat",
  "Pickup: ",
  " / seat",
  "Total: ",
  " trips",
  "From "
];
