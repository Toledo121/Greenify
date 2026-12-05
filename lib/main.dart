import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ====================== Colors & shadow ======================
const Color kGreen = Color(0xFF2E9A0F);
const Color kLightGreen = Color(0xFFC4FF8F);
const Color kHalfGreen = Color(0x80C4FF8F);
const Color kRed = Color(0xFFFF6B6B);
const Color kField = Color(0xFFF3F3F3);
const Color kTileGray = Color(0xFFC9C5C5);
const Color kFieldGray = Color(0xFFDADADA);

const List<BoxShadow> kShadow = [
  BoxShadow(color: Color(0x40000000), blurRadius: 6, offset: Offset(0, 3)),
];

// ====================== Models ======================
class Plant {
  String name;
  String location;
  String sun;
  String notes;

  Plant({
    required this.name,
    required this.location,
    required this.sun,
    this.notes = '',
  });
}

class Reminder {
  String plant;
  String task;
  DateTime date;
  TimeOfDay time;
  String repeat;
  String notes;
  bool done;
  Reminder? spawned; // next copy created when a repeating reminder is done

  Reminder({
    required this.plant,
    required this.task,
    required this.date,
    required this.time,
    this.repeat = 'Does not repeat',
    this.notes = '',
    this.done = false,
  });
}

const List<String> kTasks = [
  'Watering',
  'Pruning',
  'Fertilizing',
  'Misting',
  'Repotting',
];
const List<String> kRepeats = [
  'Does not repeat',
  'Every day',
  'Every week',
  'Every month',
];
const List<String> kSunlight = [
  'Full sun',
  'Partial sun',
  'Indirect light',
  'Bright light',
  'Low light',
];
const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// ====================== Helpers ======================
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

String fmtTime(TimeOfDay t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final p = t.hour < 12 ? 'AM' : 'PM';
  return '$h:$m $p';
}

String whenText(Reminder r) {
  final today = dateOnly(DateTime.now());
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  String day;
  if (r.date == today) {
    day = 'Today';
  } else if (r.date == tomorrow) {
    day = 'Tomorrow';
  } else {
    day = fmtDate(r.date);
  }
  return '$day - ${fmtTime(r.time)}';
}

String greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning,';
  if (h < 18) return 'Good afternoon,';
  return 'Good evening,';
}

void go(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

void showMsg(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
  );
}

void showInfo(BuildContext context, String title, String text) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

// ====================== App state (no packages needed) ======================
class AppStore extends ChangeNotifier {
  String userName = 'Jacob';
  bool notificationsOn = true;

  final List<Plant> plants = [
    Plant(name: 'Sunflower', location: 'Balcony', sun: 'Full sun'),
    Plant(name: 'Monstera', location: 'Living room', sun: 'Indirect light'),
    Plant(name: 'Aloe vera', location: 'Bedroom', sun: 'Bright light'),
  ];

  late final List<Reminder> reminders = [
    Reminder(
      plant: 'Sunflower',
      task: 'Watering',
      date: dateOnly(DateTime.now()),
      time: const TimeOfDay(hour: 11, minute: 0),
      repeat: 'Every day',
    ),
    Reminder(
      plant: 'Sunflower',
      task: 'Pruning',
      date: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day + 1,
      ),
      time: const TimeOfDay(hour: 11, minute: 0),
    ),
    Reminder(
      plant: 'Sunflower',
      task: 'Watering',
      date: DateTime.now().subtract(const Duration(days: 5)).let(dateOnly),
      time: const TimeOfDay(hour: 11, minute: 0),
      done: true,
    ),
  ];

  List<Reminder> _sorted(Iterable<Reminder> items) {
    final list = items.toList();
    list.sort((a, b) {
      final c = a.date.compareTo(b.date);
      if (c != 0) return c;
      return (a.time.hour * 60 + a.time.minute)
          .compareTo(b.time.hour * 60 + b.time.minute);
    });
    return list;
  }

  List<Reminder> get todayList {
    final today = dateOnly(DateTime.now());
    return _sorted(reminders.where((r) => !r.done && !r.date.isAfter(today)));
  }

  List<Reminder> get upcomingList {
    final today = dateOnly(DateTime.now());
    return _sorted(reminders.where((r) => !r.done && r.date.isAfter(today)));
  }

  List<Reminder> get doneList => _sorted(reminders.where((r) => r.done));

  int get activeReminders => reminders.where((r) => !r.done).length;

  String nextReminderText(String plantName) {
    final pending =
    _sorted(reminders.where((r) => r.plant == plantName && !r.done));
    if (pending.isEmpty) return 'No reminders set';
    return '${pending.first.task} - ${whenText(pending.first)}';
  }

  // ----- plants -----
  void addPlant(Plant p) {
    plants.add(p);
    notifyListeners();
  }

  void updatePlant(
      Plant p, {
        required String name,
        required String location,
        required String sun,
        required String notes,
      }) {
    final oldName = p.name;
    p.name = name;
    p.location = location;
    p.sun = sun;
    p.notes = notes;
    if (oldName != name) {
      for (final r in reminders) {
        if (r.plant == oldName) r.plant = name;
      }
    }
    notifyListeners();
  }

  void deletePlant(Plant p) {
    plants.remove(p);
    reminders.removeWhere((r) => r.plant == p.name);
    notifyListeners();
  }

  // ----- reminders -----
  void addReminder(Reminder r) {
    reminders.add(r);
    notifyListeners();
  }

  DateTime _next(DateTime d, String repeat) {
    if (repeat == 'Every day') return DateTime(d.year, d.month, d.day + 1);
    if (repeat == 'Every week') return DateTime(d.year, d.month, d.day + 7);
    return DateTime(d.year, d.month + 1, d.day);
  }

  void toggleDone(Reminder r) {
    if (!r.done) {
      r.done = true;
      if (r.repeat != 'Does not repeat') {
        final next = Reminder(
          plant: r.plant,
          task: r.task,
          date: _next(r.date, r.repeat),
          time: r.time,
          repeat: r.repeat,
          notes: r.notes,
        );
        r.spawned = next;
        reminders.add(next);
      }
    } else {
      r.done = false;
      if (r.spawned != null) {
        reminders.remove(r.spawned);
        r.spawned = null;
      }
    }
    notifyListeners();
  }

  void deleteReminder(Reminder r) {
    reminders.remove(r);
    notifyListeners();
  }

  // ----- profile -----
  void setUserName(String name) {
    userName = name;
    notifyListeners();
  }

  void toggleNotifications() {
    notificationsOn = !notificationsOn;
    notifyListeners();
  }
}

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

final AppStore store = AppStore();

// ====================== App root ======================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GreeniFy',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: kGreen)),
      home: const GreenifyLogin(),
    );
  }
}

// ====================== Shared widgets ======================
class LeafLogo extends StatelessWidget {
  final double size;
  const LeafLogo({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: kTileGray,
        borderRadius: BorderRadius.circular(size * 0.1),
        boxShadow: kShadow,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: kGreen,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(size * 0.24),
            bottomRight: Radius.circular(size * 0.24),
          ),
        ),
        child: Center(
          child: Transform.rotate(
            angle: 0.8,
            child: Container(
              width: 1.5,
              height: size * 0.5,
              color: Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  final String title;
  final bool close;
  final bool logo;
  const AppHeader({
    super.key,
    required this.title,
    this.close = false,
    this.logo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 16,
        20,
        16,
      ),
      decoration: const BoxDecoration(color: kLightGreen, boxShadow: kShadow),
      child: Row(
        children: [
          if (logo) ...[
            const LeafLogo(size: 34),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                shadows: [
                  Shadow(
                    color: Color(0x66000000),
                    blurRadius: 4,
                    offset: Offset(1, 2),
                  ),
                ],
              ),
            ),
          ),
          if (close)
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, size: 20),
            ),
        ],
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color color;
  final bool outlined;
  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.color = kGreen,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: outlined ? Colors.white : color,
          borderRadius: BorderRadius.circular(6),
          border: outlined ? Border.all(color: color) : null,
          boxShadow: outlined ? null : kShadow,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: outlined ? color : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: kShadow,
        ),
        child: child,
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class EmptyNote extends StatelessWidget {
  final String text;
  const EmptyNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.black45)),
    );
  }
}

// ----- form fields -----
class FieldBox extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback? onTap;
  final double minHeight;
  const FieldBox({
    super.key,
    required this.label,
    required this.child,
    this.onTap,
    this.minHeight = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: kField,
                borderRadius: BorderRadius.circular(6),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int lines;
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = '',
    this.lines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: kField,
              borderRadius: BorderRadius.circular(6),
            ),
            child: TextField(
              controller: controller,
              minLines: lines,
              maxLines: lines,
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 11, color: Colors.black45),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final String hint;
  final ValueChanged<String?> onChanged;
  const DropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint = '',
  });

  @override
  Widget build(BuildContext context) {
    return FieldBox(
      label: label,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          isDense: true,
          value: value,
          hint: Text(hint, style: const TextStyle(fontSize: 11)),
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          style: const TextStyle(fontSize: 11, color: Colors.black87),
          items: items
              .map((v) => DropdownMenuItem<String>(value: v, child: Text(v)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class PickerField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FieldBox(
      label: label,
      onTap: onTap,
      child: Text(value, style: const TextStyle(fontSize: 11)),
    );
  }
}

class ReadField extends StatelessWidget {
  final String label;
  final String value;
  final bool tall;
  const ReadField({
    super.key,
    required this.label,
    required this.value,
    this.tall = false,
  });

  @override
  Widget build(BuildContext context) {
    return FieldBox(
      label: label,
      minHeight: tall ? 60 : 36,
      child: Align(
        alignment: tall ? Alignment.topLeft : Alignment.centerLeft,
        child: Text(
          value.isEmpty ? '-' : value,
          style: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }
}

Widget formPage(String title, List<Widget> children) {
  return Scaffold(
    backgroundColor: Colors.white,
    body: Column(
      children: [
        AppHeader(title: title, close: true),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    ),
  );
}

// ----- list items -----
class ReminderCard extends StatelessWidget {
  final Reminder r;
  const ReminderCard({super.key, required this.r});

  Future<void> _confirmDelete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete reminder?'),
        content: Text('${r.plant} - ${r.task}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) store.deleteReminder(r);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onLongPress: () => _confirmDelete(context),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => store.toggleDone(r),
            child: r.done
                ? const Icon(Icons.check_circle, color: kGreen, size: 30)
                : Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kGreen, width: 2),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r.plant} - ${r.task}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    decoration: r.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 10),
                    const SizedBox(width: 4),
                    Text(whenText(r), style: const TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PlantTile extends StatelessWidget {
  final Plant plant;
  const PlantTile({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => go(context, ViewPlantScreen(plant: plant)),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: kHalfGreen,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.eco, color: kGreen, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.name,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${plant.location} · ${plant.sun}',
                  style: const TextStyle(fontSize: 9),
                ),
                Text(
                  store.nextReminderText(plant.name),
                  style: const TextStyle(fontSize: 9, color: kGreen),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
    );
  }
}

// ====================== Login ======================
class GreenifyLogin extends StatefulWidget {
  const GreenifyLogin({super.key});

  @override
  State<GreenifyLogin> createState() => _GreenifyLoginState();
}

class _GreenifyLoginState extends State<GreenifyLogin> {
  final _user = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _login() {
    final name = _user.text.trim();
    if (name.isEmpty || _pass.text.isEmpty) {
      showMsg(context, 'Please enter your username and password');
      return;
    }
    store.setUserName(name[0].toUpperCase() + name.substring(1));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  Widget _field(String hint, TextEditingController c, {bool hide = false}) {
    return Container(
      width: 240,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: kFieldGray,
        borderRadius: BorderRadius.circular(10),
        boxShadow: kShadow,
      ),
      child: TextField(
        controller: c,
        obscureText: hide,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF6B6B6B), fontSize: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 90, bottom: 30),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      LeafLogo(),
                      SizedBox(width: 14),
                      Text(
                        'GreeniFy',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(
                              color: Color(0x66000000),
                              blurRadius: 6,
                              offset: Offset(2, 3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  const Text('Welcome to GreeniFy',
                      style: TextStyle(fontSize: 24)),
                  const SizedBox(height: 8),
                  const Text('Lets grow some plants!',
                      style: TextStyle(fontSize: 15)),
                  const SizedBox(height: 40),
                  _field('Username', _user),
                  const SizedBox(height: 20),
                  _field('Password', _pass, hide: true),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 240,
                    child: AppButton(text: 'Login', onTap: _login),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => showInfo(
                      context,
                      'Forgot password?',
                      'Password recovery is not available in this version.',
                    ),
                    child: const Text('Forgot password?',
                        style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ====================== Main shell (bottom navigation) ======================
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    RemindersScreen(),
    MyPlantsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: kGreen,
        unselectedItemColor: Colors.black54,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined), label: 'Reminders'),
          BottomNavigationBarItem(
              icon: Icon(Icons.local_florist_outlined), label: 'My Plants'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

// ====================== Home ======================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tasks = store.todayList;
        final first = tasks.isEmpty ? null : tasks.first;
        return Column(
          children: [
            const AppHeader(title: 'GreeniFy', logo: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(greeting(), style: const TextStyle(fontSize: 12)),
                    Text(
                      '${store.userName}!',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: kLightGreen,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: kShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.eco, color: kGreen),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Today's Plant",
                                    style: TextStyle(fontSize: 9)),
                                Text(
                                  first?.plant ?? 'All caught up!',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  first == null
                                      ? 'No tasks due today'
                                      : 'Due ${fmtTime(first.time)}',
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const SectionTitle(title: 'My Tasks'),
                    if (tasks.isEmpty) const EmptyNote('No tasks due today.'),
                    for (final r in tasks) ReminderCard(r: r),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ====================== Reminders ======================
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = store.todayList;
        final upcoming = store.upcomingList;
        final done = store.doneList;
        return Column(
          children: [
            const AppHeader(title: 'Reminders'),
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle(title: 'Today'),
                        if (today.isEmpty)
                          const EmptyNote('Nothing due today.'),
                        for (final r in today) ReminderCard(r: r),
                        const SectionTitle(title: 'Upcoming'),
                        if (upcoming.isEmpty)
                          const EmptyNote('No upcoming reminders.'),
                        for (final r in upcoming) ReminderCard(r: r),
                        const SectionTitle(title: 'Done'),
                        if (done.isEmpty)
                          const EmptyNote('No completed tasks yet.'),
                        for (final r in done) ReminderCard(r: r),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap the circle to mark done. Long-press a reminder to delete it.',
                          style: TextStyle(fontSize: 9, color: Colors.black45),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: 20,
                    child: GestureDetector(
                      onTap: () => go(context, const AddReminderScreen()),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: kGreen,
                          shape: BoxShape.circle,
                          boxShadow: kShadow,
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _notes = TextEditingController();
  String? _plant = store.plants.isEmpty ? null : store.plants.first.name;
  String _task = kTasks.first;
  String _repeat = kRepeats.first;
  DateTime _date = dateOnly(DateTime.now());
  TimeOfDay _time = TimeOfDay.now();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(now) ? now : _date,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    if (_plant == null) {
      showMsg(context, 'Add a plant first');
      return;
    }
    store.addReminder(
      Reminder(
        plant: _plant!,
        task: _task,
        date: _date,
        time: _time,
        repeat: _repeat,
        notes: _notes.text.trim(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final plantNames = store.plants.map((p) => p.name).toSet().toList();
    return formPage('Add reminder', [
      DropdownField(
        label: 'Plant',
        value: _plant,
        items: plantNames,
        hint: 'No plants yet',
        onChanged: (v) => setState(() => _plant = v),
      ),
      DropdownField(
        label: 'Task',
        value: _task,
        items: kTasks,
        onChanged: (v) => setState(() => _task = v ?? _task),
      ),
      Row(
        children: [
          Expanded(
            child: PickerField(
              label: 'Date',
              value: fmtDate(_date),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PickerField(
              label: 'Time',
              value: fmtTime(_time),
              onTap: _pickTime,
            ),
          ),
        ],
      ),
      DropdownField(
        label: 'Repeat',
        value: _repeat,
        items: kRepeats,
        onChanged: (v) => setState(() => _repeat = v ?? _repeat),
      ),
      LabeledTextField(
        label: 'Notes (optional)',
        controller: _notes,
        hint: 'Add care instructions...',
        lines: 3,
      ),
      const SizedBox(height: 6),
      AppButton(text: 'Save reminder', onTap: _save),
    ]);
  }
}

// ====================== My Plants ======================
class MyPlantsScreen extends StatelessWidget {
  const MyPlantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final n = store.plants.length;
        return Column(
          children: [
            const AppHeader(title: 'My Plants'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your garden',
                      style:
                      TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '$n ${n == 1 ? 'plant' : 'plants'} growing with you',
                      style: const TextStyle(fontSize: 9),
                    ),
                    const SizedBox(height: 12),
                    if (n == 0) const EmptyNote('No plants yet. Add your first one!'),
                    for (final p in store.plants) PlantTile(plant: p),
                    const SizedBox(height: 4),
                    AppButton(
                      text: '+  Add plant',
                      onTap: () => go(context, const PlantFormScreen()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One form used for both Add plant (plant == null) and Edit plant.
class PlantFormScreen extends StatefulWidget {
  final Plant? plant;
  const PlantFormScreen({super.key, this.plant});

  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _location;
  late final TextEditingController _notes;
  late String _sun;

  bool get _editing => widget.plant != null;

  @override
  void initState() {
    super.initState();
    final p = widget.plant;
    _name = TextEditingController(text: p?.name ?? '');
    _location = TextEditingController(text: p?.location ?? '');
    _notes = TextEditingController(text: p?.notes ?? '');
    _sun = p?.sun ?? kSunlight.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      showMsg(context, 'Please enter a plant name');
      return;
    }
    final location =
    _location.text.trim().isEmpty ? 'Not set' : _location.text.trim();
    final notes = _notes.text.trim();

    if (_editing) {
      store.updatePlant(
        widget.plant!,
        name: name,
        location: location,
        sun: _sun,
        notes: notes,
      );
    } else {
      store.addPlant(
        Plant(name: name, location: location, sun: _sun, notes: notes),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final suns = kSunlight.contains(_sun) ? kSunlight : [...kSunlight, _sun];
    return formPage(_editing ? 'Edit plant' : 'Add plant', [
      LabeledTextField(label: 'Plant', controller: _name, hint: 'e.g. Sunflower'),
      LabeledTextField(
          label: 'Location', controller: _location, hint: 'e.g. Balcony'),
      DropdownField(
        label: 'Sunlight requirement',
        value: _sun,
        items: suns,
        onChanged: (v) => setState(() => _sun = v ?? _sun),
      ),
      LabeledTextField(
        label: 'Notes (optional)',
        controller: _notes,
        hint: 'Add care instructions...',
        lines: 3,
      ),
      const SizedBox(height: 6),
      AppButton(text: _editing ? 'Save' : 'Add', onTap: _save),
    ]);
  }
}

class ViewPlantScreen extends StatelessWidget {
  final Plant plant;
  const ViewPlantScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return formPage(plant.name, [
          ReadField(label: 'Plant', value: plant.name),
          ReadField(label: 'Location', value: plant.location),
          ReadField(label: 'Sunlight requirement', value: plant.sun),
          ReadField(label: 'Notes', value: plant.notes, tall: true),
          const SizedBox(height: 6),
          AppButton(
            text: 'Edit',
            onTap: () => go(context, PlantFormScreen(plant: plant)),
          ),
          const SizedBox(height: 10),
          AppButton(
            text: 'Delete',
            color: kRed,
            onTap: () => go(context, DeletePlantScreen(plant: plant)),
          ),
        ]);
      },
    );
  }
}

class DeletePlantScreen extends StatelessWidget {
  final Plant plant;
  const DeletePlantScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AppHeader(title: 'Delete plant', close: true),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 160,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Are you sure you want to delete ${plant.name}?',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 18),
                    AppButton(text: 'No', onTap: () => Navigator.pop(context)),
                    const SizedBox(height: 10),
                    AppButton(
                      text: 'Yes',
                      color: kRed,
                      onTap: () {
                        store.deletePlant(plant);
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ====================== Profile ======================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _stat(String number, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: kShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(number,
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget _setting(String title, VoidCallback onTap, {String? trailing}) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style:
              const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
          if (trailing != null)
            Text(trailing, style: const TextStyle(fontSize: 9, color: kGreen)),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, size: 16),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context) {
    final c = TextEditingController(text: store.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit profile'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (c.text.trim().isNotEmpty) store.setUserName(c.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Column(
          children: [
            const AppHeader(title: 'Profile'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: kLightGreen,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: kShadow,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                store.userName,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                              const Text('Plant parent',
                                  style: TextStyle(fontSize: 9)),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => _editProfile(context),
                            child: const Text(
                              'Edit profile',
                              style: TextStyle(fontSize: 9, color: kGreen),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _stat('${store.plants.length}', 'My plants'),
                        const SizedBox(width: 10),
                        _stat('${store.activeReminders}', 'Active reminders'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Settings',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _setting(
                      'Notifications',
                      store.toggleNotifications,
                      trailing: store.notificationsOn ? 'On' : 'Off',
                    ),
                    _setting(
                      'Help & support',
                          () => showInfo(
                        context,
                        'Help & support',
                        'Add plants in My Plants and schedule care tasks in Reminders. '
                            'Tap the circle on a reminder to mark it done.',
                      ),
                    ),
                    _setting(
                      'Privacy policy',
                          () => showInfo(
                        context,
                        'Privacy policy',
                        'GreeniFy keeps your plants and reminders on this device only '
                            'while the app is open. No data is sent anywhere.',
                      ),
                    ),
                    const SizedBox(height: 6),
                    AppButton(
                      text: 'Log out',
                      outlined: true,
                      onTap: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const GreenifyLogin()),
                            (route) => false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}