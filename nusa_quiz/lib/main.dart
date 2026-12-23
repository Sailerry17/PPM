import 'package:flutter/material.dart';

void main() {
  runApp(const NusaKuisApp());
}

// ============================================================================
// MOTION (Durasi & Kurva Terpusat + Disable Animations Support)
// ============================================================================

class AppMotion {
  AppMotion._();

  static const Duration quizTimerDuration = Duration(seconds: 15);
  static const Duration answerFeedbackDuration = Duration(milliseconds: 350);
  static const Duration scoreSwitchDuration = Duration(milliseconds: 280);
  static const Duration scoreCountUpDuration = Duration(milliseconds: 900);

  static const Curve standardCurve = Curves.easeInOutCubic;
  static const Curve countUpCurve = Curves.easeOutCubic;

  static Duration duration(BuildContext context, Duration base) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
  }
}

// ============================================================================
// DOMAIN & REPOSITORY
// ============================================================================

class Soal {
  final String id;
  final String kategori;
  final String pertanyaan;
  final List<String> pilihan;
  final int jawabanBenar;

  const Soal({
    required this.id,
    required this.kategori,
    required this.pertanyaan,
    required this.pilihan,
    required this.jawabanBenar,
  });
}

class KategoriInfo {
  final String nama;
  final String deskripsi;
  final String heroTag;

  const KategoriInfo({
    required this.nama,
    required this.deskripsi,
    required this.heroTag,
  });
}

class SoalRepository {
  static const List<KategoriInfo> kategoriList = [
    KategoriInfo(
      nama: 'Fakultas',
      deskripsi: 'Program studi & fakultas di Universitas Nusa Putra',
      heroTag: 'hero_kategori_Fakultas',
    ),
    KategoriInfo(
      nama: 'Fasilitas',
      deskripsi: 'Laboratorium, perpustakaan & sarana kampus',
      heroTag: 'hero_kategori_Fasilitas',
    ),
    KategoriInfo(
      nama: 'Sejarah',
      deskripsi: 'Perjalanan & identitas Universitas Nusa Putra',
      heroTag: 'hero_kategori_Sejarah',
    ),
  ];

  static const List<Soal> _semuaSoal = [
    Soal(
      id: 'fak-1',
      kategori: 'Fakultas',
      pertanyaan:
          'Manakah yang termasuk bidang keilmuan teknik di Universitas Nusa Putra?',
      pilihan: [
        'Teknik Informatika',
        'Kedokteran Gigi',
        'Sastra Rusia',
        'Ilmu Kelautan',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 'fak-2',
      kategori: 'Fakultas',
      pertanyaan:
          'Program studi mana yang berfokus pada pengelolaan bisnis dan keuangan?',
      pilihan: [
        'Teknik Mesin',
        'Manajemen',
        'Arsitektur Lanskap',
        'Fisika Medis',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 'fas-1',
      kategori: 'Fasilitas',
      pertanyaan:
          'Fasilitas kampus apa yang mendukung praktikum pemrograman dan jaringan?',
      pilihan: [
        'Laboratorium Komputer',
        'Observatorium Bintang',
        'Taman Safari',
        'Hanggar Pesawat',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 'fas-2',
      kategori: 'Fasilitas',
      pertanyaan:
          'Sarana utama untuk mengakses referensi ilmiah dan jurnal mahasiswa adalah?',
      pilihan: [
        'Stadion Atletik',
        'Perpustakaan Kampus',
        'Kantin Umum',
        'Parkiran VIP',
      ],
      jawabanBenar: 1,
    ),
    Soal(
      id: 'sej-1',
      kategori: 'Sejarah',
      pertanyaan: 'Universitas Nusa Putra berlokasi di daerah mana?',
      pilihan: [
        'Sukabumi, Jawa Barat',
        'Yogyakarta, DI Yogyakarta',
        'Denpasar, Bali',
        'Medan, Sumatera Utara',
      ],
      jawabanBenar: 0,
    ),
    Soal(
      id: 'sej-2',
      kategori: 'Sejarah',
      pertanyaan:
          'Identitas utama kuis ini mengangkat pengetahuan kampus mana?',
      pilihan: [
        'Universitas Nusa Putra',
        'Institut Teknologi Bandung',
        'Universitas Gadjah Mada',
        'Universitas Airlangga',
      ],
      jawabanBenar: 0,
    ),
  ];

  List<Soal> ambilSoalByKategori(String kategori) {
    return _semuaSoal.where((s) => s.kategori == kategori).toList();
  }
}

IconData ikonKategori(String nama) {
  switch (nama) {
    case 'Fakultas':
      return Icons.school;
    case 'Fasilitas':
      return Icons.apartment;
    case 'Sejarah':
      return Icons.history_edu;
    default:
      return Icons.quiz;
  }
}

// ============================================================================
// VIEW MODEL
// ============================================================================

class KuisViewModel {
  final List<Soal> soalList;
  int indeksSekarang = 0;
  int skor = 0;
  int? jawabanTerpilih;
  bool waktuHabis = false;

  KuisViewModel(this.soalList);

  Soal get soalAktif => soalList[indeksSekarang];
  bool get sudahMenjawab => jawabanTerpilih != null || waktuHabis;
  bool get isSoalTerakhir => indeksSekarang >= soalList.length - 1;
  int get skorMaksimal => soalList.length * 100;

  void pilihJawaban(int index) {
    if (sudahMenjawab) return;
    jawabanTerpilih = index;
    if (index == soalAktif.jawabanBenar) {
      skor += 100;
    }
  }

  void tandaiWaktuHabis() {
    if (sudahMenjawab) return;
    waktuHabis = true;
  }

  bool lanjut() {
    if (isSoalTerakhir) return false;
    indeksSekarang++;
    jawabanTerpilih = null;
    waktuHabis = false;
    return true;
  }
}

// ============================================================================
// APP ROOT
// ============================================================================

class NusaKuisApp extends StatelessWidget {
  const NusaKuisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaKuis',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const KategoriScreen(),
    );
  }
}

// ============================================================================
// 1. KATEGORI SCREEN
// ============================================================================

class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const daftar = SoalRepository.kategoriList;

    return Scaffold(
      appBar: AppBar(title: const Text('NusaKuis — Kategori')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: daftar.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = daftar[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: Hero(
                tag: item.heroTag,
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(ikonKategori(item.nama), size: 28),
                ),
              ),
              title: Text(
                item.nama,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(item.deskripsi),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => KuisScreen(kategoriInfo: item),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// 2. KUIS SCREEN + WIDGETS
// ============================================================================

class BarWaktu extends StatelessWidget {
  final Animation<double> animation;

  const BarWaktu({super.key, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final sisaRatio = (1.0 - animation.value).clamp(0.0, 1.0);
        final sisaDetik = (sisaRatio * 15).ceil();
        final warna = sisaRatio > 0.5
            ? Colors.teal
            : sisaRatio > 0.25
                ? Colors.orange
                : Colors.red;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sisa Waktu',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '$sisaDetik dtk',
                  style: TextStyle(color: warna, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: sisaRatio,
                minHeight: 10,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(warna),
              ),
            ),
          ],
        );
      },
    );
  }
}

class PilihanJawaban extends StatelessWidget {
  final String teks;
  final int index;
  final int? jawabanTerpilih;
  final int jawabanBenar;
  final bool sudahMenjawab;
  final VoidCallback onTap;

  const PilihanJawaban({
    super.key,
    required this.teks,
    required this.index,
    required this.jawabanTerpilih,
    required this.jawabanBenar,
    required this.sudahMenjawab,
    required this.onTap,
  });

  Color _warnaLatar(BuildContext context) {
    if (!sudahMenjawab) {
      return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
    if (index == jawabanBenar) {
      return Colors.green.shade600;
    }
    if (index == jawabanTerpilih) {
      return Colors.red.shade600;
    }
    return Colors.grey.shade200;
  }

  Color _warnaTeks(BuildContext context) {
    if (!sudahMenjawab) {
      return Theme.of(context).colorScheme.onSurface;
    }
    if (index == jawabanBenar || index == jawabanTerpilih) {
      return Colors.white;
    }
    return Colors.grey.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final durasi = AppMotion.duration(
      context,
      AppMotion.answerFeedbackDuration,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: sudahMenjawab ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: durasi,
          curve: AppMotion.standardCurve,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _warnaLatar(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: sudahMenjawab && index == jawabanBenar
                  ? Colors.green.shade800
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Colors.black12,
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(color: _warnaTeks(context), fontSize: 13),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  teks,
                  style: TextStyle(
                    color: _warnaTeks(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KuisScreen extends StatefulWidget {
  final KategoriInfo kategoriInfo;

  const KuisScreen({super.key, required this.kategoriInfo});

  @override
  State<KuisScreen> createState() => _KuisScreenState();
}

class _KuisScreenState extends State<KuisScreen>
    with SingleTickerProviderStateMixin {
  late final KuisViewModel _vm;
  late final AnimationController _timerController;

  @override
  void initState() {
    super.initState();
    final soal = SoalRepository().ambilSoalByKategori(widget.kategoriInfo.nama);
    _vm = KuisViewModel(soal);

    _timerController = AnimationController(
      vsync: this,
      duration: AppMotion.quizTimerDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_vm.sudahMenjawab) {
          setState(() => _vm.tandaiWaktuHabis());
        }
      });

    _mulaiTimerSoal();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timerController.duration =
        AppMotion.duration(context, AppMotion.quizTimerDuration);
  }

  void _mulaiTimerSoal() {
    _timerController.reset();
    _timerController.forward();
  }

  void _jawab(int index) {
    if (_vm.sudahMenjawab) return;
    _timerController.stop();
    setState(() => _vm.pilihJawaban(index));
  }

  void _lanjutAtauSelesai() {
    if (_vm.isSoalTerakhir) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HasilScreen(
            kategoriInfo: widget.kategoriInfo,
            skorAkhir: _vm.skor,
            skorMaksimal: _vm.skorMaksimal,
            onUlangi: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const KategoriScreen()),
                (_) => false,
              );
            },
          ),
        ),
      );
      return;
    }

    setState(() => _vm.lanjut());
    _mulaiTimerSoal();
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final soal = _vm.soalAktif;
    final durasiSkor = AppMotion.duration(context, AppMotion.scoreSwitchDuration);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Hero(
              tag: widget.kategoriInfo.heroTag,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(ikonKategori(widget.kategoriInfo.nama), size: 20),
              ),
            ),
            const SizedBox(width: 10),
            Text(widget.kategoriInfo.nama),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: AnimatedSwitcher(
                duration: durasiSkor,
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Text(
                  'Skor: ${_vm.skor}',
                  key: ValueKey<int>(_vm.skor),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BarWaktu(animation: _timerController),
            const SizedBox(height: 20),
            Text(
              'Soal ${_vm.indeksSekarang + 1} / ${_vm.soalList.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Text(
              soal.pertanyaan,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...List.generate(
              soal.pilihan.length,
              (i) => PilihanJawaban(
                teks: soal.pilihan[i],
                index: i,
                jawabanTerpilih: _vm.jawabanTerpilih,
                jawabanBenar: soal.jawabanBenar,
                sudahMenjawab: _vm.sudahMenjawab,
                onTap: () => _jawab(i),
              ),
            ),
            const Spacer(),
            if (_vm.sudahMenjawab)
              FilledButton(
                onPressed: _lanjutAtauSelesai,
                child: Text(
                  _vm.isSoalTerakhir ? 'Lihat Hasil' : 'Soal Berikutnya',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. HASIL SCREEN
// ============================================================================

class HasilScreen extends StatelessWidget {
  final KategoriInfo kategoriInfo;
  final int skorAkhir;
  final int skorMaksimal;
  final VoidCallback onUlangi;

  const HasilScreen({
    super.key,
    required this.kategoriInfo,
    required this.skorAkhir,
    required this.skorMaksimal,
    required this.onUlangi,
  });

  @override
  Widget build(BuildContext context) {
    final durasi = AppMotion.duration(context, AppMotion.scoreCountUpDuration);

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Kuis')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Kategori: ${kategoriInfo.nama}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: skorAkhir.toDouble()),
                duration: durasi,
                curve: AppMotion.countUpCurve,
                builder: (context, nilai, _) {
                  return Text(
                    '${nilai.round()}',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  );
                },
              ),
              Text('dari maksimal $skorMaksimal poin'),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: onUlangi,
                icon: const Icon(Icons.refresh),
                label: const Text('Ulangi Kuis'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}