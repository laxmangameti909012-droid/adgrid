import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// AdMob App ID (इसे AndroidManifest.xml और Info.plist में डालें):
// ca-app-pub-7303258735891364~6295544986
const String testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
const List<String> adUnitIds = [
  'ca-app-pub-7303258735891364/1919140105', // बटन 1
  'ca-app-pub-7303258735891364/4165176833', // बटन 2
  'ca-app-pub-7303258735891364/4600291107', // बटन 3
  'ca-app-pub-7303258735891364/2165699458', // बटन 4
  'ca-app-pub-7303258735891364/1814345669', // बटन 5
  'ca-app-pub-7303258735891364/6852562693', // बटन 6
  'ca-app-pub-7303258735891364/4272988046', // बटन 7
  'ca-app-pub-7303258735891364/2660523479', // बटन 8
  'ca-app-pub-7303258735891364/7912850158', // बटन 9
  'ca-app-pub-7303258735891364/1187659703', // बटन 10
  'ca-app-pub-7303258735891364/6044721363', // बटन 11
  'ca-app-pub-7303258735891364/7155815026', // बटन 12
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My App',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const WelcomeScreen(),
    );
  }
}

// ---------- 1. वेलकम स्क्रीन ----------
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _enterDashboard(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    ); // डेट पिकर में OK / Cancel बटन अपने आप होते हैं
    if (picked != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(date: picked)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Welcome',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => _enterDashboard(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text('Enter Dashboard', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 2. डैशबोर्ड (12 बटन) ----------
class DashboardScreen extends StatelessWidget {
  final DateTime date;
  const DashboardScreen({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final d = '${date.day}/${date.month}/${date.year}';
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard  •  $d')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 12,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemBuilder: (_, i) => AdButton(index: i, adUnitId: adUnitIds[i]),
      ),
    );
  }
}

class AdButton extends StatefulWidget {
  final int index;
  final String adUnitId;
  const AdButton({super.key, required this.index, required this.adUnitId});

  @override
  State<AdButton> createState() => _AdButtonState();
}

class _AdButtonState extends State<AdButton> {
  InterstitialAd? _ad;
  bool get _loaded => _ad != null;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    InterstitialAd.load(
      adUnitId: widget.adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _ad = ad); // लोड हुआ -> बटन पिंक
        },
        onAdFailedToLoad: (_) {
          if (mounted) setState(() => _ad = null); // फेल -> रंग वही रहेगा
        },
      ),
    );
  }

  void _showAd() {
    final ad = _ad;
    if (ad == null) return;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (mounted) setState(() => _ad = null);
        _loadAd(); // दोबारा लोड करो
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        if (mounted) setState(() => _ad = null);
        _loadAd();
      },
    );
    ad.show();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: _loaded ? Colors.pink : null, // null = पहले जैसा रंग
        foregroundColor: Colors.white,
      ),
      onPressed: _showAd,
      child: Text('${widget.index + 1}', style: const TextStyle(fontSize: 22)),
    );
  }
}
