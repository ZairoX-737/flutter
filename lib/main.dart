import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screen2.dart';
import 'supabase_screen.dart';

Future<void> main() async {
  await Supabase.initialize(
    url: 'https://xtitftxalwsrvmsaxzws.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inh0aXRmdHhhbHdzcnZtc2F4endzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE2NDEzMzYsImV4cCI6MjA3NzIxNzMzNn0.biHY2EVCjO6MVvn4ms_ySXdIeNplb4wK74u7P9TBABk',
  );
  runApp(MyApp());
}


// Get a reference your Supabase client
final supabase = Supabase.instance.client;

// void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'Namer App',
    debugShowCheckedModeBanner: false,
    home: MyHomePage(),
  );
}

// ================== Константы оформления ==================
const _kBgColor = Color.fromARGB(
  255,
  13,
  97,
  52,
); // аналог Colors.green.shade900 (фиксированный)
const _kTitleTextStyle = TextStyle(
  fontSize: 16,
  color: Colors.white,
  fontWeight: FontWeight.w600,
  letterSpacing: 1.7,
);
const _kSectionTitleStyle = TextStyle(
  fontSize: 18,
  color: Colors.white,
  fontWeight: FontWeight.bold,
);
const _kNutrientValueStyle = TextStyle(
  fontSize: 14,
  color: Colors.white,
  fontWeight: FontWeight.w800,
  letterSpacing: 0.7,
);
const _kNutrientLabelStyle = TextStyle(fontSize: 12, color: Colors.white70);
const _kGridMaxWidth = 420.0;

// ================== Переиспользуемые виджеты ==================
class _ImageButton extends StatelessWidget {
  final String assetPath;
  final double width;
  final VoidCallback? onTap;
  const _ImageButton({
    required this.assetPath,
    required this.width,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Image.asset(assetPath, width: width, fit: BoxFit.contain),
      ),
    ),
  );
}

// ================== Данные бургеров ==================
class _BurgerData {
  final String title;
  final String asset;
  const _BurgerData(this.title, this.asset);
}

const List<_BurgerData> _burgers = [
  _BurgerData('Big Mac', 'assets/BigMac.png'),
  _BurgerData('Cheeseburger', 'assets/Cheeseburger.png'),
  _BurgerData('Big tasty', 'assets/BigTasty.png'),
];

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final PageController _pageController;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.75);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    if (_current != index) {
      setState(() => _current = index);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _kBgColor,
    body: Column(
      children: [
        const SizedBox(height: 7),
        const _TopBar(),
        const SizedBox(height: 10),
        _BurgerTitleDynamic(title: _burgers[_current].title),
        const SizedBox(height: 4),
        _BurgerCarousel(
          controller: _pageController,
          burgers: _burgers,
          onChanged: _onPageChanged,
          current: _current,
        ),
        const SizedBox(height: 8),
        _DotsIndicatorDynamic(count: _burgers.length, active: _current),
        const SizedBox(height: 8),
        const _SectionHeader(),
        const SizedBox(height: 10),
        const _NutritionalGrid(),
      ],
    ),
  );
}

// ================== Составные части экрана ==================
class _NutrientTile extends StatelessWidget {
  final String value;
  final String label;
  const _NutrientTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(value, style: _kNutrientValueStyle),
      Text(label, style: _kNutrientLabelStyle, textAlign: TextAlign.center),
    ],
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 7),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ImageButton(
          assetPath: 'assets/McLogo.png',
          width: 35,
          onTap: () {
            ScaffoldMessenger.of(context);
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const Screen2()));
          },
        ),
        _ImageButton(
          assetPath: 'assets/BurgerMenu.png',
          width: 30,
          onTap: () {
            Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SupabaseScreen()));
          },
        ),
      ],
    ),
  );
}

class _BurgerTitleDynamic extends StatelessWidget {
  final String title;
  const _BurgerTitleDynamic({required this.title});
  @override
  Widget build(BuildContext context) =>
      Text(title, textAlign: TextAlign.center, style: _kTitleTextStyle);
}

class _BurgerCarousel extends StatelessWidget {
  final PageController controller;
  final List<_BurgerData> burgers;
  final ValueChanged<int> onChanged;
  final int current;
  const _BurgerCarousel({
    required this.controller,
    required this.burgers,
    required this.onChanged,
    required this.current,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 260,
    child: PageView.builder(
      controller: controller,
      itemCount: burgers.length,
      onPageChanged: onChanged,
      itemBuilder: (context, index) {
        final data = burgers[index];
        final isActive = index == current;
        return AnimatedScale(
          scale: isActive ? 1.0 : 0.9,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: isActive ? 1 : 0.6,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Image.asset(data.asset, fit: BoxFit.contain),
            ),
          ),
        );
      },
    ),
  );
}

class _DotsIndicatorDynamic extends StatelessWidget {
  final int count;
  final int active;
  const _DotsIndicatorDynamic({required this.count, required this.active});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 20.0 * count),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final bool isActive = i == active;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 14 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? Colors.amber.shade800 : Colors.amber.shade600,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader();
  @override
  Widget build(BuildContext context) => Text(
    'NUTRITIONAL INFORMATION',
    textAlign: TextAlign.center,
    style: _kSectionTitleStyle,
  );
}

class _NutritionalGrid extends StatelessWidget {
  const _NutritionalGrid();
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _kGridMaxWidth),
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 1,
          crossAxisSpacing: 1,
          childAspectRatio: 3,
        ),
        children: const [
          _NutrientTile(value: '550 CAL.', label: 'Calories'),
          _NutrientTile(value: '30G', label: 'Total Fat\n(38% DV)'),
          _NutrientTile(value: '45G', label: 'Total Carbs\n(16% DV)'),
          _NutrientTile(value: '25G', label: 'Protein'),
        ],
      ),
    ),
  );
}
