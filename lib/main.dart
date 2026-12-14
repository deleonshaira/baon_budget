import 'package:material_ui/material_ui.dart';

void main() => runApp(const PocketBudgetApp());

class ExpenseItem {
  final String id;
  String category;
  double amount;
  ExpenseItem({required this.id, required this.category, required this.amount});
  double pctOf(double budget) => budget > 0 ? (amount / budget) * 100 : 0.0;
}

class DayPlan {
  final String dayName, shortCode;
  final Color accentColor;
  final DateTime date;
  final List<ExpenseItem> expenses;
  DayPlan({
    required this.dayName,
    required this.shortCode,
    required this.accentColor,
    required this.date,
    List<ExpenseItem>? expenses,
  }) : expenses = expenses ?? [];

  double get totalSpent => expenses.fold(0.0, (s, e) => s + e.amount);
  double spentPct(double b) => b > 0 ? (totalSpent / b) * 100 : 0.0;
  double remaining(double b) => b - totalSpent;
}

class WeekBudget {
  final DateTime startDate;
  double weeklyBudget;
  int daysCount;
  List<DayPlan> days;
  WeekBudget({
    required this.startDate,
    required this.weeklyBudget,
    required this.daysCount,
    required this.days,
  });

  double get dailyBudget => daysCount > 0 ? weeklyBudget / daysCount : 0.0;
  double get totalSpent => days.fold(0.0, (s, d) => s + d.totalSpent);
  double get totalSavings => weeklyBudget - totalSpent;
}

class SpentRecord {
  final DayPlan day;
  final ExpenseItem item;
  final double pctShare;
  SpentRecord(this.day, this.item, this.pctShare);
}

const _mShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _mUpper = [
  'JANUARY',
  'FEBRUARY',
  'MARCH',
  'APRIL',
  'MAY',
  'JUNE',
  'JULY',
  'AUGUST',
  'SEPTEMBER',
  'OCTOBER',
  'NOVEMBER',
  'DECEMBER',
];
const _dayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _dayCodes = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

const _dayColors = [
  Color(0xFF34D399), 
  Color(0xFFFBBF24), 
  Color(0xFF38BDF8), 
  Color(0xFFF472B6), 
  Color(0xFFA78BFA), 
  Color(0xFFFB923C), 
  Color(0xFF94A3B8), 
];

String fmtDate(DateTime d) => '${_mShort[d.month - 1]} ${d.day}, ${d.year}';
String fmtShort(DateTime d) => '${_mShort[d.month - 1].toUpperCase()} ${d.day}';
String fmtRange(DateTime s, int n) {
  final e = s.add(Duration(days: n - 1));
  return '${fmtShort(s)} - ${fmtShort(e)}, ${e.year}';
}

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class PocketBudgetApp extends StatefulWidget {
  const PocketBudgetApp({super.key});
  @override
  State<PocketBudgetApp> createState() => _PocketBudgetAppState();
}

class _PocketBudgetAppState extends State<PocketBudgetApp> {
  bool isDarkMode = false;
  void toggleTheme() => setState(() => isDarkMode = !isDarkMode);

  ThemeData _buildTheme(Brightness b) {
    final dark = b == Brightness.dark;
    return ThemeData(
      brightness: b,
      useMaterial3: true,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF5F8F6),
      primaryColor: const Color(0xFF10B981),
      colorScheme: dark
          ? const ColorScheme.dark(
              primary: Color(0xFF34D399),
              secondary: Color(0xFF7CB342),
              surface: Color(0xFF1E293B),
            )
          : const ColorScheme.light(
              primary: Color(0xFF10B981),
              secondary: Color(0xFF7CB342),
              surface: Colors.white,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: dark ? Colors.white : const Color(0xFF1E293B),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Baon Budget',
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: WelcomeHomeScreen(
        isDarkMode: isDarkMode,
        onToggleTheme: toggleTheme,
      ),
    );
  }
}

class AmbientBackdrop extends StatelessWidget {
  final Widget child;
  const AmbientBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [
                      const Color(0xFF0B131E),
                      const Color(0xFF111827),
                      const Color(0xFF0F172A),
                    ]
                  : [
                      const Color(0xFFEAF7F0),
                      const Color(0xFFF8FAFC),
                      const Color(0xFFF2FBF6),
                    ],
            ),
          ),
        ),
        // Top-left soft mint/teal glow
        Positioned(
          top: -70,
          left: -60,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  (dark ? const Color(0xFF10B981) : const Color(0xFF34D399))
                      .withValues(alpha: dark ? 0.18 : 0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        
        Positioned(
          top: 260,
          right: -80,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  (dark ? const Color(0xFF059669) : const Color(0xFF6EE7B7))
                      .withValues(alpha: dark ? 0.12 : 0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        Positioned(
          bottom: -60,
          left: -40,
          child: Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  (dark ? const Color(0xFF6366F1) : const Color(0xFFA7F3D0))
                      .withValues(alpha: dark ? 0.12 : 0.30),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding, margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final Border? border;

  const SoftCard({
    super.key,
    required this.child,
    this.color,
    this.gradient,
    this.padding,
    this.margin,
    this.borderRadius = 22,
    this.onTap,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: gradient == null
              ? (color ??
                    (dark
                        ? const Color(0xFF1E293B).withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.94)))
              : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadius),
          border:
              border ??
              Border.all(
                color: dark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.04),
                width: 1,
              ),
          boxShadow: [
            BoxShadow(
              color: dark
                  ? Colors.black.withValues(alpha: 0.35)
                  : const Color(0xFF0F172A).withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class PesoLogoBadge extends StatelessWidget {
  final double size;
  final double fontSize;
  final double radius;
  const PesoLogoBadge({
    super.key,
    this.size = 84,
    this.fontSize = 44,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF34D399), Color(0xFF0D9488)],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '₱',
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class WelcomeHomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  const WelcomeHomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });
  @override
  State<WelcomeHomeScreen> createState() => _WelcomeHomeScreenState();
}

class _WelcomeHomeScreenState extends State<WelcomeHomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _enterBudget() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BudgetDashboardScreen(
            userName: _nameCtrl.text.trim(),
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode
                  ? Icons.wb_sunny_rounded
                  : Icons.nightlight_round,
              color: dark ? Colors.amberAccent : const Color(0xFF1E293B),
            ),
            onPressed: widget.onToggleTheme,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AmbientBackdrop(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Hero(
                  tag: 'brand_logo',
                  child: Material(
                    color: Colors.transparent,
                    child: PesoLogoBadge(size: 86, fontSize: 44, radius: 22),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'BAON BUDGET',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: dark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: dark
                        ? Colors.white.withValues(alpha: 0.08)
                        : const Color(0xFFE2E8F0).withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Smart Student Allowance Tracker',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white70 : const Color(0xFF475569),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                SoftCard(
                  padding: const EdgeInsets.all(22),
                  borderRadius: 24,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'STEP 1 • PROFILE',
                              style: TextStyle(
                                color: Color(0xFF065F46),
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'What should we call you?',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: dark
                                ? Colors.white
                                : const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          onFieldSubmitted: (_) => _enterBudget(),
                          decoration: InputDecoration(
                            hintText: 'e.g. Shaira, Jb, Kyle',
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              color: dark
                                  ? Colors.white60
                                  : const Color(0xFF64748B),
                            ),
                            filled: true,
                            fillColor: dark
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: dark
                                    ? Colors.white12
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: dark
                                    ? Colors.white12
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFF10B981),
                                width: 1.8,
                              ),
                            ),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Please enter your name'
                              : null,
                        ),
                        const SizedBox(height: 18),
                        GestureDetector(
                          onTap: _enterBudget,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF7CB342,
                                  ).withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'OPEN MY BAON BUDGET',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _tag(
                      Icons.pie_chart_rounded,
                      'Auto Split',
                      const Color(0xFFFEF3C7),
                      const Color(0xFF92400E),
                    ),
                    _tag(
                      Icons.calendar_month_rounded,
                      'Spent Calendar',
                      const Color(0xFFE0F2FE),
                      const Color(0xFF075985),
                    ),
                    _tag(
                      Icons.next_week_rounded,
                      'Next Week',
                      const Color(0xFFEDE9FE),
                      const Color(0xFF5B21B6),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(IconData icon, String label, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}

class BudgetDashboardScreen extends StatefulWidget {
  final String userName;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  const BudgetDashboardScreen({
    super.key,
    required this.userName,
    required this.isDarkMode,
    required this.onToggleTheme,
  });
  @override
  State<BudgetDashboardScreen> createState() => _BudgetDashboardScreenState();
}

class _BudgetDashboardScreenState extends State<BudgetDashboardScreen> {
  bool isLoading = true, isExpanded = false;
  late String currentName;
  int weekIdx = 0;
  final List<WeekBudget> _weeks = [];

  @override
  void initState() {
    super.initState();
    currentName = widget.userName;
    _weeks.add(_newWeek(DateTime(2026, 11, 23), 0.0, 5));
    _load();
  }

  WeekBudget _newWeek(DateTime start, double budget, int count) => WeekBudget(
    startDate: start,
    weeklyBudget: budget,
    daysCount: count,
    days: List.generate(
      count,
      (i) => DayPlan(
        dayName: _dayNames[i],
        shortCode: _dayCodes[i],
        accentColor: _dayColors[i],
        date: start.add(Duration(days: i)),
      ),
    ),
  );

  WeekBudget get week => _weeks[weekIdx];

  Future<void> _load() async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => isLoading = false);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _switchWeek(int delta) {
    if (delta < 0 && weekIdx == 0) return;
    setState(() {
      if (delta > 0 && weekIdx + 1 == _weeks.length) {
        _weeks.add(
          _newWeek(
            week.startDate.add(const Duration(days: 7)),
            week.weeklyBudget,
            week.daysCount,
          ),
        );
      }
      weekIdx += delta;
    });
    _snack('Week ${weekIdx + 1}: ${fmtRange(week.startDate, week.daysCount)}');
  }

  List<SpentRecord> get allSpent => [
    for (final w in _weeks)
      for (final d in w.days)
        for (final e in d.expenses) SpentRecord(d, e, e.pctOf(w.dailyBudget)),
  ];

  Future<void> _editNameDialog() async {
    final ctrl = TextEditingController(text: currentName);
    final key = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Edit Your Name',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Your Name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Name required' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7CB342),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              if (key.currentState!.validate()) {
                setState(() => currentName = ctrl.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _budgetDialog() async {
    final ctrl = TextEditingController(
      text: week.weeklyBudget > 0 ? week.weeklyBudget.toStringAsFixed(0) : '',
    );
    int tempDays = week.daysCount;
    final key = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) {
          final daily = (double.tryParse(ctrl.text) ?? 0) / tempDays;
          // FIX: computed at runtime, so it can't live inside a `const` widget
          final allowanceColor = Theme.of(ctx).brightness == Brightness.dark
              ? const Color(0xFF6EE7B7)
              : const Color(0xFF065F46);
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              'Week ${weekIdx + 1} Allowance',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            content: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: ctrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setS(() {}),
                    decoration: InputDecoration(
                      labelText: 'Weekly Budget (₱)',
                      hintText: 'e.g. 1000',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      prefixIcon: const Icon(Icons.payments_outlined),
                    ),
                    validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0
                        ? 'Enter valid amount'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: tempDays,
                    decoration: InputDecoration(
                      labelText: 'Split Days',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: [5, 6, 7]
                        .map(
                          (d) => DropdownMenuItem(
                            value: d,
                            child: Text(
                              '$d Days (${fmtRange(week.startDate, d)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setS(() => tempDays = v!),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(ctx).brightness == Brightness.dark
                          ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                          : const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // FIX: removed `const` (was error #1)
                        Text(
                          'DAILY ALLOWANCE:',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: allowanceColor,
                          ),
                        ),
                        // FIX: removed `const` from TextStyle (was error #2)
                        Text(
                          '₱${daily.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: allowanceColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF7CB342),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (key.currentState!.validate()) {
                    setState(() {
                      week.weeklyBudget = double.parse(ctrl.text);
                      if (tempDays != week.daysCount) {
                        final old = List<DayPlan>.from(week.days);
                        week.daysCount = tempDays;
                        week.days = List.generate(
                          tempDays,
                          (i) => i < old.length
                              ? old[i]
                              : DayPlan(
                                  dayName: _dayNames[i],
                                  shortCode: _dayCodes[i],
                                  accentColor: _dayColors[i],
                                  date: week.startDate.add(Duration(days: i)),
                                ),
                        );
                      }
                    });
                    Navigator.pop(context);
                    _snack(
                      'Budget set to ₱${week.weeklyBudget.toStringAsFixed(2)}',
                    );
                  }
                },
                child: const Text(
                  'Apply Budget',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rangeStr = fmtRange(week.startDate, week.daysCount);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: GestureDetector(
          onTap: _editNameDialog,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Hero(
                tag: 'brand_logo',
                child: Material(
                  color: Colors.transparent,
                  child: PesoLogoBadge(size: 30, fontSize: 16, radius: 9),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  "${currentName.toUpperCase()}'S BAON",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.edit_rounded, size: 15),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Spent History Calendar',
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SpentHistoryScreen(
                  activeStart: week.startDate,
                  activeDays: week.daysCount,
                  records: allSpent,
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              widget.isDarkMode
                  ? Icons.wb_sunny_rounded
                  : Icons.nightlight_round,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: AmbientBackdrop(
        child: SafeArea(
          child: isLoading
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(
                        color: Color(0xFF10B981),
                        strokeWidth: 4,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'LOADING ${currentName.toUpperCase()}\'S BUDGET...',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Hero Weekly Summary Card
                    GestureDetector(
                      onTap: () => setState(() => isExpanded = !isExpanded),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                        padding: const EdgeInsets.all(20),
                        height: isExpanded ? 215 : 165,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: dark
                                ? [
                                    const Color(0xFF0F2922),
                                    const Color(0xFF1E293B),
                                  ]
                                : [
                                    const Color(0xFFD1FAE5),
                                    const Color(0xFFF0FDF4),
                                    Colors.white,
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: dark
                                ? const Color(0xFF34D399).withValues(alpha: 0.3)
                                : Colors.white,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: dark
                                  ? Colors.black.withValues(alpha: 0.35)
                                  : const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.14),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6EE7B7),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'WEEK ${weekIdx + 1} • $rangeStr',
                                      style: const TextStyle(
                                        color: Color(0xFF064E3B),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '₱${week.weeklyBudget.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: dark
                                              ? Colors.white
                                              : const Color(0xFF1E293B),
                                          fontSize: 30,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          '₱${week.dailyBudget.toStringAsFixed(2)}/day',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: dark
                                                ? const Color(0xFF6EE7B7)
                                                : const Color(0xFF475569),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isExpanded)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: dark
                                            ? Colors.white.withValues(
                                                alpha: 0.08,
                                              )
                                            : const Color(
                                                0xFF10B981,
                                              ).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Spent: ₱${week.totalSpent.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              color: dark
                                                  ? Colors.white70
                                                  : const Color(0xFF334155),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            'Savings: ₱${week.totalSavings.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              color: week.totalSavings >= 0
                                                  ? (dark
                                                        ? const Color(
                                                            0xFF34D399,
                                                          )
                                                        : const Color(
                                                            0xFF047857,
                                                          ))
                                                  : const Color(0xFFEF4444),
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Text(
                                      'Tap card to view weekly savings summary',
                                      style: TextStyle(
                                        color: dark
                                            ? Colors.white60
                                            : const Color(0xFF64748B),
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: _budgetDialog,
                                      child: Icon(
                                        Icons.tune_rounded,
                                        color: dark
                                            ? Colors.white
                                            : const Color(0xFF334155),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      isExpanded
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      color: dark
                                          ? Colors.white70
                                          : const Color(0xFF475569),
                                    ),
                                  ],
                                ),
                                const PesoLogoBadge(
                                  size: 62,
                                  fontSize: 32,
                                  radius: 18,
                                ),
                                const SizedBox(height: 4),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Week Switcher Pill Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: SoftCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        borderRadius: 20,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: weekIdx > 0 ? () => _switchWeek(-1) : null,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: dark
                                        ? Colors.white12
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.chevron_left_rounded,
                                      size: 16,
                                      color: weekIdx > 0
                                          ? null
                                          : Colors.grey.withValues(alpha: 0.4),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      'PREV',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                        color: weekIdx > 0
                                            ? null
                                            : Colors.grey.withValues(
                                                alpha: 0.4,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  'WEEK ${weekIdx + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 10.5,
                                    color: dark
                                        ? Colors.white60
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                                Text(
                                  rangeStr.toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => _switchWeek(1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF4ADE80),
                                      Color(0xFF22C55E),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Row(
                                  children: [
                                    Text(
                                      'NEXT WEEK',
                                      style: TextStyle(
                                        color: Color(0xFF064E3B),
                                        fontWeight: FontWeight.w900,
                                        fontSize: 11,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: Color(0xFF064E3B),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Daily Cards List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: week.days.length,
                        itemBuilder: (_, i) {
                          final day = week.days[i];
                          final spent = day.totalSpent;
                          final pct = day.spentPct(week.dailyBudget);
                          final rem = day.remaining(week.dailyBudget);
                          final over =
                              spent > week.dailyBudget && week.dailyBudget > 0;
                          final ringColor = over
                              ? const Color(0xFFEF4444)
                              : day.accentColor;

                          return SoftCard(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            borderRadius: 20,
                            onTap: () async {
                              if (week.weeklyBudget <= 0) {
                                _snack(
                                  'Hi $currentName! Set your weekly allowance first.',
                                );
                                _budgetDialog();
                                return;
                              }
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DayExpensesScreen(
                                    dayPlan: day,
                                    dailyBudget: week.dailyBudget,
                                  ),
                                ),
                              );
                              setState(() {});
                            },
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    // Circular Ring Badge
                                    Container(
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: ringColor.withValues(
                                          alpha: dark ? 0.14 : 0.10,
                                        ),
                                        border: Border.all(
                                          color: ringColor,
                                          width: 3.2,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            fmtShort(day.date),
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 9.5,
                                              color: dark
                                                  ? Colors.white70
                                                  : const Color(0xFF475569),
                                            ),
                                          ),
                                          Text(
                                            '${pct.toStringAsFixed(0)}%',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13.5,
                                              color: dark
                                                  ? Colors.white
                                                  : const Color(0xFF1E293B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${day.dayName} • ${fmtDate(day.date)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            day.expenses.isEmpty
                                                ? 'No expenses logged yet'
                                                : day.expenses
                                                      .map(
                                                        (e) =>
                                                            '${e.category} (₱${e.amount.toStringAsFixed(0)})',
                                                      )
                                                      .join(' • '),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: dark
                                                  ? Colors.white60
                                                  : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₱${spent.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14.5,
                                            color: over
                                                ? const Color(0xFFEF4444)
                                                : (dark
                                                      ? Colors.white
                                                      : const Color(
                                                          0xFF1E293B,
                                                        )),
                                          ),
                                        ),
                                        Text(
                                          'of ₱${week.dailyBudget.toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: dark
                                                ? Colors.white54
                                                : const Color(0xFF94A3B8),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: dark
                                          ? Colors.white54
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ],
                                ),
                                if (week.dailyBudget > 0) ...[
                                  const SizedBox(height: 11),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      minHeight: 6,
                                      value: (spent / week.dailyBudget).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      backgroundColor: dark
                                          ? Colors.white10
                                          : const Color(0xFFF1F5F9),
                                      color: ringColor,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${day.expenses.length} item(s)',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: dark
                                              ? Colors.white54
                                              : const Color(0xFF64748B),
                                        ),
                                      ),
                                      Text(
                                        rem >= 0
                                            ? 'Left to save: ₱${rem.toStringAsFixed(2)}'
                                            : 'Over by: ₱${rem.abs().toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: rem >= 0
                                              ? (dark
                                                    ? const Color(0xFF34D399)
                                                    : const Color(0xFF059669))
                                              : const Color(0xFFEF4444),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
      floatingActionButton: GestureDetector(
        onTap: _budgetDialog,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7CB342).withValues(alpha: 0.4),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                week.weeklyBudget > 0 ? 'EDIT ALLOWANCE' : 'SET WEEKLY BUDGET',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DayExpensesScreen extends StatefulWidget {
  final DayPlan dayPlan;
  final double dailyBudget;
  const DayExpensesScreen({
    super.key,
    required this.dayPlan,
    required this.dailyBudget,
  });
  @override
  State<DayExpensesScreen> createState() => _DayExpensesScreenState();
}

class _DayExpensesScreenState extends State<DayExpensesScreen> {
  Future<void> _expenseDialog({ExpenseItem? existing, int? idx}) async {
    final catCtrl = TextEditingController(text: existing?.category ?? '');
    final amtCtrl = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(2) : '',
    );
    final key = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) {
          final pct = widget.dailyBudget > 0
              ? ((double.tryParse(amtCtrl.text) ?? 0) / widget.dailyBudget) *
                    100
              : 0.0;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              existing == null
                  ? 'Add Expense • ${fmtShort(widget.dayPlan.date)}'
                  : 'Edit Expense',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            content: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: catCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Where to spend?',
                      hintText: 'e.g. Lunch, Fare, Coffee',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setS(() {}),
                    decoration: InputDecoration(
                      labelText: 'Amount (₱)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0
                        ? 'Enter valid amount'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: widget.dayPlan.accentColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'DAILY BUDGET SHARE:',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          '${pct.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF7CB342),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (key.currentState!.validate()) {
                    setState(() {
                      final item = ExpenseItem(
                        id:
                            existing?.id ??
                            DateTime.now().millisecondsSinceEpoch.toString(),
                        category: catCtrl.text.trim(),
                        amount: double.parse(amtCtrl.text),
                      );
                      // FIX: plain if/else instead of a ternary used as a statement
                      if (existing != null && idx != null) {
                        widget.dayPlan.expenses[idx] = item;
                      } else {
                        widget.dayPlan.expenses.add(item);
                      }
                    });
                    Navigator.pop(context);
                  }
                },
                child: Text(
                  existing == null ? 'Add' : 'Save',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final spent = widget.dayPlan.totalSpent;
    final pct = widget.dayPlan.spentPct(widget.dailyBudget);
    final rem = widget.dayPlan.remaining(widget.dailyBudget);
    final over = spent > widget.dailyBudget && widget.dailyBudget > 0;
    final dateStr = fmtDate(widget.dayPlan.date);
    final ringColor = over
        ? const Color(0xFFEF4444)
        : widget.dayPlan.accentColor;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          '${widget.dayPlan.shortCode} • $dateStr',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: AmbientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              SoftCard(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                borderRadius: 22,
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ringColor.withValues(alpha: dark ? 0.15 : 0.12),
                        border: Border.all(color: ringColor, width: 3.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            fmtShort(widget.dayPlan.date),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                              color: dark
                                  ? Colors.white70
                                  : const Color(0xFF475569),
                            ),
                          ),
                          Text(
                            '${pct.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Allowance: ₱${widget.dailyBudget.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Total Spend: ₱${spent.toStringAsFixed(2)} (${pct.toStringAsFixed(0)}%)',
                            style: TextStyle(
                              fontSize: 13,
                              color: dark
                                  ? Colors.white70
                                  : const Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            rem >= 0
                                ? 'Daily Savings: ₱${rem.toStringAsFixed(2)}'
                                : 'Over Budget: ₱${rem.abs().toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: rem >= 0
                                  ? (dark
                                        ? const Color(0xFF34D399)
                                        : const Color(0xFF059669))
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: widget.dayPlan.expenses.isEmpty
                    ? Center(
                        child: Text(
                          'No expenses for $dateStr',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: dark
                                ? Colors.white54
                                : const Color(0xFF64748B),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: widget.dayPlan.expenses.length,
                        itemBuilder: (_, i) {
                          final item = widget.dayPlan.expenses[i];
                          final share = item.pctOf(widget.dailyBudget);
                          return Dismissible(
                            key: Key(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.delete_rounded,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => setState(
                              () => widget.dayPlan.expenses.removeAt(i),
                            ),
                            child: SoftCard(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              borderRadius: 18,
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: widget.dayPlan.accentColor
                                          .withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${share.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                        color: dark
                                            ? Colors.white
                                            : const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.category,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          '$dateStr • ${share.toStringAsFixed(1)}% of budget',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: dark
                                                ? Colors.white60
                                                : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '₱${item.amount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                    ),
                                    onPressed: () =>
                                        _expenseDialog(existing: item, idx: i),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: GestureDetector(
        onTap: () => _expenseDialog(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7CB342).withValues(alpha: 0.4),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, color: Colors.white),
              SizedBox(width: 6),
              Text(
                'ADD EXPENSE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SpentHistoryScreen extends StatefulWidget {
  final DateTime activeStart;
  final int activeDays;
  final List<SpentRecord> records;
  const SpentHistoryScreen({
    super.key,
    required this.activeStart,
    required this.activeDays,
    required this.records,
  });
  @override
  State<SpentHistoryScreen> createState() => _SpentHistoryScreenState();
}

class _SpentHistoryScreenState extends State<SpentHistoryScreen> {
  DateTime? selectedDate;
  late DateTime month;

  @override
  void initState() {
    super.initState();
    month = DateTime(widget.activeStart.year, widget.activeStart.month, 1);
  }

  List<SpentRecord> get filtered => selectedDate == null
      ? widget.records
      : widget.records
            .where((r) => sameDay(r.day.date, selectedDate!))
            .toList();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final lead = month.weekday - 1;
    final totalDays = DateTime(month.year, month.month + 1, 0).day;
    final total = filtered.fold(0.0, (s, r) => s + r.item.amount);
    final endWeek = widget.activeStart.add(
      Duration(days: widget.activeDays - 1),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'SPENT HISTORY',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8),
        ),
      ),
      body: AmbientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              SoftCard(
                margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                padding: const EdgeInsets.all(16),
                borderRadius: 22,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () => setState(
                                () => month = DateTime(
                                  month.year,
                                  month.month - 1,
                                  1,
                                ),
                              ),
                              child: const Icon(
                                Icons.chevron_left_rounded,
                                size: 22,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                '${_mUpper[month.month - 1]} ${month.year}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(
                                () => month = DateTime(
                                  month.year,
                                  month.month + 1,
                                  1,
                                ),
                              ),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => setState(() => selectedDate = null),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: selectedDate == null
                                  ? const Color(0xFF7CB342)
                                  : (dark
                                        ? Colors.white10
                                        : const Color(0xFFF1F5F9)),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'SHOW ALL',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 10.5,
                                color: selectedDate == null
                                    ? Colors.white
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                          .map(
                            (d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                    color: dark
                                        ? Colors.white60
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 6),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: lead + totalDays,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                            childAspectRatio: 1.15,
                          ),
                      itemBuilder: (_, i) {
                        if (i < lead) return const SizedBox.shrink();
                        final cell = DateTime(
                          month.year,
                          month.month,
                          i - lead + 1,
                        );
                        final sel =
                            selectedDate != null &&
                            sameDay(selectedDate!, cell);
                        final inWeek =
                            !cell.isBefore(widget.activeStart) &&
                            !cell.isAfter(endWeek);
                        final hasSpent = widget.records.any(
                          (r) => sameDay(r.day.date, cell),
                        );

                        return GestureDetector(
                          onTap: () =>
                              setState(() => selectedDate = sel ? null : cell),
                          child: Container(
                            decoration: BoxDecoration(
                              color: sel
                                  ? const Color(0xFF10B981)
                                  : (inWeek
                                        ? (dark
                                              ? const Color(
                                                  0xFF10B981,
                                                ).withValues(alpha: 0.2)
                                              : const Color(0xFFD1FAE5))
                                        : Colors.transparent),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${cell.day}',
                                  style: TextStyle(
                                    fontWeight: (inWeek || sel || hasSpent)
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    fontSize: 12,
                                    color: sel
                                        ? Colors.white
                                        : ((inWeek || hasSpent)
                                              ? (dark
                                                    ? Colors.white
                                                    : const Color(0xFF065F46))
                                              : (dark
                                                    ? Colors.white38
                                                    : const Color(0xFF94A3B8))),
                                  ),
                                ),
                                if (hasSpent)
                                  Container(
                                    margin: const EdgeInsets.only(top: 2),
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: sel
                                          ? Colors.white
                                          : const Color(0xFF059669),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SoftCard(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
                borderRadius: 20,
                gradient: LinearGradient(
                  colors: dark
                      ? [const Color(0xFF0F2922), const Color(0xFF1E293B)]
                      : [const Color(0xFFD1FAE5), Colors.white],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedDate == null
                              ? 'ALL SPENT ACROSS WEEKS'
                              : 'SPENT ON ${fmtDate(selectedDate!).toUpperCase()}',
                          style: TextStyle(
                            color: dark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF059669),
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₱${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6EE7B7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${filtered.length} ITEM(S)',
                        style: const TextStyle(
                          color: Color(0xFF064E3B),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          selectedDate == null
                              ? 'No spent history yet'
                              : 'No spending on ${fmtDate(selectedDate!)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: dark
                                ? Colors.white54
                                : const Color(0xFF64748B),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final r = filtered[i];
                          return SoftCard(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            borderRadius: 18,
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: r.day.accentColor.withValues(
                                      alpha: 0.14,
                                    ),
                                    border: Border.all(
                                      color: r.day.accentColor,
                                      width: 2.8,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        r.day.shortCode,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 10,
                                        ),
                                      ),
                                      Text(
                                        '${r.pctShare.toStringAsFixed(0)}%',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.item.category,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${r.day.dayName}, ${fmtDate(r.day.date)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: dark
                                              ? Colors.white60
                                              : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '₱${r.item.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15.5,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}