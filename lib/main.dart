import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const tr = {
  'en': {
    'title': 'Driver Log', 'startDay': 'Start day', 'startDrive': 'Start driving',
    'endDrive': 'End driving', 'rest': 'Rest', 'avail': 'Availability', 'endDay': 'End day',
    'idle': 'Not working', 'noDay': 'Day not started', 'driving': 'Driving', 'resting': 'Resting',
    'availing': 'Available', 'shift': 'Shift time', 'dDrive': 'Driving today', 'dAvail': 'Availability today',
    'dRest': 'Rest today', 'left': 'Left', 'dLeft': 'Daily driving', 'wLeft': 'Weekly driving',
    'bLeft': 'Bi-weekly driving', 'settings': 'Settings', 'lang': 'Language', 'limits': 'Driving limits (hours)',
    'daily': 'Daily', 'weekly': 'Weekly', 'biweekly': 'Bi-weekly', 'save': 'Save', 'clear': 'Clear all data',
    'note': 'Defaults follow EU rules (9 / 56 / 90 h). Change them to match your region.'},
  'fr': {
    'title': 'Journal du conducteur', 'startDay': 'Début de journée', 'startDrive': 'Début de conduite',
    'endDrive': 'Fin de conduite', 'rest': 'Repos', 'avail': 'Disponibilité', 'endDay': 'Fin de journée',
    'idle': 'Inactif', 'noDay': 'Journée non commencée', 'driving': 'Conduite', 'resting': 'Repos',
    'availing': 'Disponible', 'shift': 'Durée de la journée', 'dDrive': "Conduite aujourd'hui",
    'dAvail': "Disponibilité aujourd'hui", 'dRest': "Repos aujourd'hui", 'left': 'Reste',
    'dLeft': 'Conduite journalière', 'wLeft': 'Conduite hebdomadaire', 'bLeft': 'Conduite bimensuelle',
    'settings': 'Paramètres', 'lang': 'Langue', 'limits': 'Limites de conduite (heures)',
    'daily': 'Jour', 'weekly': 'Semaine', 'biweekly': 'Deux semaines', 'save': 'Enregistrer',
    'clear': 'Effacer les données',
    'note': 'Valeurs par défaut selon la règle UE (9 / 56 / 90 h). Modifiez-les selon votre région.'},
  'es': {
    'title': 'Registro del conductor', 'startDay': 'Inicio de jornada', 'startDrive': 'Empezar a conducir',
    'endDrive': 'Fin de conducción', 'rest': 'Descanso', 'avail': 'Disponibilidad', 'endDay': 'Fin de jornada',
    'idle': 'Sin actividad', 'noDay': 'Jornada no iniciada', 'driving': 'Conduciendo', 'resting': 'Descansando',
    'availing': 'Disponible', 'shift': 'Tiempo de jornada', 'dDrive': 'Conducción hoy',
    'dAvail': 'Disponibilidad hoy', 'dRest': 'Descanso hoy', 'left': 'Restan',
    'dLeft': 'Conducción diaria', 'wLeft': 'Conducción semanal', 'bLeft': 'Conducción bisemanal',
    'settings': 'Ajustes', 'lang': 'Idioma', 'limits': 'Límites de conducción (horas)',
    'daily': 'Diario', 'weekly': 'Semanal', 'biweekly': 'Bisemanal', 'save': 'Guardar',
    'clear': 'Borrar todos los datos',
    'note': 'Valores por defecto según normas UE (9 / 56 / 90 h). Cámbialos según tu región.'},
  'ar': {
    'title': 'سجل السائق', 'startDay': 'بدء اليوم', 'startDrive': 'بدء القيادة',
    'endDrive': 'إنهاء القيادة', 'rest': 'راحة', 'avail': 'التوفّر', 'endDay': 'إنهاء اليوم',
    'idle': 'بدون نشاط', 'noDay': 'لم يبدأ اليوم', 'driving': 'قيادة', 'resting': 'راحة',
    'availing': 'متوفّر', 'shift': 'مدة الدوام', 'dDrive': 'قيادة اليوم', 'dAvail': 'توفّر اليوم',
    'dRest': 'راحة اليوم', 'left': 'المتبقي', 'dLeft': 'القيادة اليومية', 'wLeft': 'القيادة الأسبوعية',
    'bLeft': 'القيادة كل أسبوعين', 'settings': 'الإعدادات', 'lang': 'اللغة',
    'limits': 'حدود القيادة (ساعات)', 'daily': 'يومي', 'weekly': 'أسبوعي', 'biweekly': 'أسبوعان',
    'save': 'حفظ', 'clear': 'مسح كل البيانات',
    'note': 'القيم الافتراضية حسب قواعد الاتحاد الأوروبي (9 / 56 / 90 ساعة). عدّلها حسب منطقتك.'},
};
const langNames = {'en': 'English', 'fr': 'Français', 'es': 'Español', 'ar': 'العربية'};

class Seg {
  String t;
  DateTime s;
  DateTime? e;
  Seg(this.t, this.s, [this.e]);
  Map<String, dynamic> toJson() =>
      {'t': t, 's': s.millisecondsSinceEpoch, 'e': e?.millisecondsSinceEpoch};
  static Seg from(Map m) => Seg(
      m['t'] as String,
      DateTime.fromMillisecondsSinceEpoch(m['s'] as int),
      m['e'] == null ? null : DateTime.fromMillisecondsSinceEpoch(m['e'] as int));
}

void main() => runApp(const App());

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  String lang = 'en';
  List<Seg> segs = [];
  DateTime? shift;
  List<double> lim = [9, 56, 90];
  Timer? timer;
  bool loaded = false;

  String t(String k) => tr[lang]![k]!;

  @override
  void initState() {
    super.initState();
    _load();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final dev = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    lang = p.getString('lang') ?? (tr.containsKey(dev) ? dev : 'en');
    try {
      final d = jsonDecode(p.getString('data') ?? '{}') as Map;
      segs = ((d['segs'] ?? []) as List).map((e) => Seg.from(e as Map)).toList();
      shift = d['shift'] == null ? null : DateTime.fromMillisecondsSinceEpoch(d['shift'] as int);
      lim = ((d['lim'] ?? [9, 56, 90]) as List).map((e) => (e as num).toDouble()).toList();
    } catch (_) {}
    setState(() => loaded = true);
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', lang);
    await p.setString('data', jsonEncode({
      'segs': segs.map((e) => e.toJson()).toList(),
      'shift': shift?.millisecondsSinceEpoch,
      'lim': lim,
    }));
  }

  Seg? get cur => segs.isNotEmpty && segs.last.e == null ? segs.last : null;

  void _close() {
    if (cur != null) cur!.e = DateTime.now();
  }

  void _act(String a) {
    setState(() {
      final n = DateTime.now();
      switch (a) {
        case 'startDay':
          shift = n;
          break;
        case 'endDay':
          _close();
          shift = null;
          break;
        case 'endDrive':
          _close();
          break;
        default:
          _close();
          segs.add(Seg(a, n));
      }
      final cut = n.subtract(const Duration(days: 30));
      segs.removeWhere((g) => g.e != null && g.e!.isBefore(cut));
    });
    _save();
  }

  Duration _sum(String ty, DateTime from) {
    final n = DateTime.now();
    var d = Duration.zero;
    for (final g in segs) {
      if (g.t != ty) continue;
      final s = g.s.isAfter(from) ? g.s : from;
      final e = g.e ?? n;
      if (e.isAfter(s)) d += e.difference(s);
    }
    return d;
  }

  String _f(Duration d) {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${d.inHours}:${p(d.inMinutes % 60)}:${p(d.inSeconds % 60)}';
  }

  Widget _bar(String label, Duration used, double limH) {
    final total = (limH * 3600).round();
    final left = Duration(seconds: max(0, total - used.inSeconds));
    final v = total == 0 ? 1.0 : (used.inSeconds / total).clamp(0.0, 1.0);
    final c = v >= 0.9 ? Colors.red : (v >= 0.75 ? Colors.orange : Colors.teal);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${t('left')}: ${_f(left)}',
                style: TextStyle(color: c, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: v, minHeight: 8, color: c, backgroundColor: Colors.black12),
        ]),
      ),
    );
  }

  Widget _stat(String label, Duration d, IconData i) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Icon(i, color: Colors.teal),
              const SizedBox(height: 4),
              Text(_f(d), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
      );

  Widget _btn(String key, String act, IconData i, bool on, Color c) => FilledButton.icon(
        onPressed: on ? () => _act(act) : null,
        icon: Icon(i),
        label: Text(t(key), textAlign: TextAlign.center),
        style: FilledButton.styleFrom(
            backgroundColor: c, minimumSize: const Size(0, 54), padding: const EdgeInsets.symmetric(horizontal: 8)),
      );

  Widget _page(BuildContext ctx) {
    final n = DateTime.now();
    final mid = DateTime(n.year, n.month, n.day);
    final from = shift ?? mid;
    final wk = DateTime(n.year, n.month, n.day - (n.weekday - 1));
    final bw = DateTime(wk.year, wk.month, wk.day - 7);
    final c = cur;
    final day = shift != null;
    final status = !day
        ? t('noDay')
        : c == null
            ? t('idle')
            : {'drive': t('driving'), 'rest': t('resting'), 'avail': t('availing')}[c.t]!;
    final sc = !day
        ? Colors.grey
        : c == null
            ? Colors.blueGrey
            : {'drive': Colors.red, 'rest': Colors.green, 'avail': Colors.orange}[c.t]!;
    return Scaffold(
      appBar: AppBar(title: Text(t('title')), actions: [
        IconButton(icon: const Icon(Icons.settings), onPressed: () => _settings(ctx)),
      ]),
      body: !loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(12), children: [
              Card(
                color: sc.withOpacity(0.12),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    Text(status, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: sc)),
                    const SizedBox(height: 6),
                    Text(c == null ? '--:--:--' : _f(n.difference(c.s)),
                        style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w300)),
                    const SizedBox(height: 4),
                    Text('${t('shift')}: ${day ? _f(n.difference(shift!)) : '--:--:--'}'),
                  ]),
                ),
              ),
              Row(children: [
                _stat(t('dDrive'), _sum('drive', from), Icons.local_shipping),
                _stat(t('dAvail'), _sum('avail', from), Icons.hourglass_bottom),
                _stat(t('dRest'), _sum('rest', from), Icons.hotel),
              ]),
              _bar(t('dLeft'), _sum('drive', from), lim[0]),
              _bar(t('wLeft'), _sum('drive', wk), lim[1]),
              _bar(t('bLeft'), _sum('drive', bw), lim[2]),
              const SizedBox(height: 6),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.4,
                children: [
                  _btn('startDay', 'startDay', Icons.login, !day, Colors.teal),
                  _btn('endDay', 'endDay', Icons.logout, day, Colors.blueGrey),
                  _btn('startDrive', 'drive', Icons.play_arrow, day && c?.t != 'drive', Colors.red),
                  _btn('endDrive', 'endDrive', Icons.stop, day && c?.t == 'drive', Colors.red.shade900),
                  _btn('rest', 'rest', Icons.hotel, day && c?.t != 'rest', Colors.green),
                  _btn('avail', 'avail', Icons.hourglass_bottom, day && c?.t != 'avail', Colors.orange),
                ],
              ),
            ]),
    );
  }

  void _settings(BuildContext ctx) {
    final ctl = lim.map((v) => TextEditingController(text: v.toString())).toList();
    var l = lang;
    showDialog(
      context: ctx,
      builder: (dc) => StatefulBuilder(
        builder: (dc, setD) => AlertDialog(
          title: Text(t('settings')),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('lang')),
              DropdownButton<String>(
                value: l,
                isExpanded: true,
                items: langNames.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (v) => setD(() => l = v!),
              ),
              const SizedBox(height: 10),
              Text(t('limits')),
              for (var i = 0; i < 3; i++)
                TextField(
                  controller: ctl[i],
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: t(['daily', 'weekly', 'biweekly'][i])),
                ),
              const SizedBox(height: 10),
              Text(t('note'), style: const TextStyle(fontSize: 12)),
              TextButton(
                onPressed: () {
                  setState(() {
                    segs = [];
                    shift = null;
                  });
                  _save();
                  Navigator.pop(dc);
                },
                child: Text(t('clear'), style: const TextStyle(color: Colors.red)),
              ),
            ]),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                setState(() {
                  lang = l;
                  for (var i = 0; i < 3; i++) {
                    final v = double.tryParse(ctl[i].text.replaceAll(',', '.'));
                    if (v != null && v > 0) lim[i] = v;
                  }
                });
                _save();
                Navigator.pop(dc);
              },
              child: Text(t('save')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(lang),
        supportedLocales: const [Locale('en'), Locale('fr'), Locale('es'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        home: Builder(builder: _page),
      );
}
