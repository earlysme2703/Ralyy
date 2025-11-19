import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../../providers/diary_provider.dart';
import '../../config/constants.dart';
import '../../utils/date_formatter.dart';
import '../auth/login_screen.dart';
import '../entry/add_entry_screen.dart';
import '../entry/detail_entry_screen.dart';
import 'dart:math' as math;


class CandyPathPainter extends CustomPainter {
  final List<Offset> points;
  final double progress;

  CandyPathPainter(this.points, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final outer = Paint()
      ..color = const Color(0xFFB388FF).withOpacity(0.6)
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final inner = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, outer);
    canvas.drawPath(path, inner);

    // === PROGRESS GARIS ORANGE (tidak diubah) ===
    if (progress > 0 && progress < 1) {
      final progressPath = Path();
      double accumulated = 0;
      final total = _pathLength(points);
      final target = total * progress;

      progressPath.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        final seg = _distance(points[i - 1], points[i]);
        if (accumulated + seg > target) {
          final r = (target - accumulated) / seg;
          final x = points[i - 1].dx + (points[i].dx - points[i - 1].dx) * r;
          final y = points[i - 1].dy + (points[i].dy - points[i - 1].dy) * r;
          progressPath.lineTo(x, y);
          break;
        }
        progressPath.lineTo(points[i].dx, points[i].dy);
        accumulated += seg;
      }
      canvas.drawPath(
        progressPath,
        Paint()
          ..color = const Color(0xFFFFC085)
          ..strokeWidth = 12
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    // === TAMBAHAN: DOT/NODE YANG PROGRESIF (INI YANG KAMU MAU) ===
    if (progress > 0 && points.length > 1) {
      double accumulated = 0.0;
      final totalLength = _pathLength(points);
      final targetLength = totalLength * progress;

      for (int i = 0; i < points.length - 1; i++) { // sampai points.length-2 (titik terakhir tidak perlu dot)
        // accumulated = panjang garis sampai ke node saat ini
        if (i > 0) {
          accumulated += _distance(points[i - 1], points[i]);
        }

        // Jika progress belum sampai ke node ini → skip
        if (accumulated > targetLength) break;

        final center = points[i];

        // Shadow/glow
        canvas.drawPath(
          Path()..addOval(Rect.fromCircle(center: center, radius: 20)),
          Paint()
            ..color = const Color(0xFFB388FF).withOpacity(0.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );

        // Outer ring (purple)
        canvas.drawCircle(
          center,
          18,
          Paint()..color = const Color(0xFFB388FF),
        );

        // Inner circle (white)
        canvas.drawCircle(
          center,
          12,
          Paint()..color = Colors.white,
        );

        // Optional: orange glow pada dot terakhir yang sedang "tumbuh"
        if (i == points.length - 2 && progress < 1) {
          canvas.drawCircle(
            center,
            15,
            Paint()
              ..color = const Color(0xFFFFC085).withOpacity(0.4)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
          );
        }
      }
    }
  }

  double _distance(Offset a, Offset b) =>
      math.sqrt(math.pow(b.dx - a.dx, 2) + math.pow(b.dy - a.dy, 2));

  double _pathLength(List<Offset> points) {
    double len = 0;
    for (int i = 1; i < points.length; i++) {
      len += _distance(points[i - 1], points[i]);
    }
    return len;
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _progress;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _progress = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));

    Future.microtask(() {
      context.read<DiaryProvider>().fetchEntries().then((_) => _anim.forward());
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    _anim.reset();
    await context.read<DiaryProvider>().fetchEntries();
    _anim.forward();
  }

  List<Offset> _generatePath(Size size, int count) {
    final points = <Offset>[];
    final w = size.width;
    final dy = 180.0; 

    for (int i = 0; i < count; i++) {
      final t = i / math.max(count - 1, 1);
      final y = dy * i + 100; // Tambah offset dari atas agar tidak kepotong
      final wave = math.sin(t * math.pi * 2.8) * w * 0.18;
      final x = w / 2 + wave;
      points.add(Offset(x.clamp(110.0, w - 110.0), y));
    }
    
    // Tambah titik terakhir yang mentokan ke bawah layar
    if (points.isNotEmpty) {
      final lastPoint = points.last;
      points.add(Offset(lastPoint.dx, size.height + 200)); // Extend ke bawah layar
    }
    
    return points;
  }

  String _getPreviewNote(String? note) {
    if (note == null || note.isEmpty) return 'No notes';
    // Ambil 3-5 kata pertama
    final words = note.trim().split(RegExp(r'\s+'));
    final preview = words.take(5).join(' ');
    return words.length > 5 ? '$preview...' : preview;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.userProfile;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Consumer<DiaryProvider>(
        builder: (context, diary, _) {
          if (diary.isLoading) {
            return _bg(
                size: size,
                child: const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFFB388FF))));
          }

          if (diary.errorMessage != null) {
            return _bg(
              size: size,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error, size: 64, color: Color(0xFFFF6B9D)),
                    const SizedBox(height: 16),
                    Text(diary.errorMessage!,
                        style: const TextStyle(color: Color(0xFFFF6B9D))),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refresh,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB388FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Coba Lagi',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            );
          }

          final entries = diary.entries; // Tidak perlu reverse, terbaru sudah di atas
          final hasEntries = entries.isNotEmpty;

          return _bg(
            size: size,
            child: Column(
              children: [
                // Fixed AppBar
                ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      child: AppBar(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        title: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.photo_library,
                                color: Color(0xFF5E4AE3),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              AppConstants.appName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1D1B27),
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          if (profile != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: PopupMenuButton<String>(
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.6),
                                      width: 2,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: Color(int.parse(
                                            profile.avatarColor
                                                .substring(1),
                                            radix: 16) +
                                        0xFF000000),
                                    child: Text(
                                      profile.displayName[0]
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    enabled: false,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(profile.displayName,
                                            style: const TextStyle(
                                                fontWeight:
                                                    FontWeight.bold)),
                                        Text('@${profile.username}',
                                            style: TextStyle(
                                                color: AppConstants
                                                    .textSecondary,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuDivider(),
                                  const PopupMenuItem(
                                    value: 'logout',
                                    child: Row(
                                      children: [
                                        Icon(Icons.logout, size: 20),
                                        SizedBox(width: 8),
                                        Text('Logout')
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (v) async {
                                  if (v == 'logout') {
                                    await auth.signOut();
                                    if (context.mounted) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const LoginScreen()),
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Scrollable Content dengan Candy Path
                Expanded(
                  child: hasEntries
                      ? LayoutBuilder(
                          builder: (context, constraints) {
                            final path = _generatePath(
                                constraints.biggest, entries.length);
                            
                            return SingleChildScrollView(
                              controller: _scrollController,
                              physics: const BouncingScrollPhysics(),
                              child: SizedBox(
                                height: math.max(constraints.maxHeight, (path.isNotEmpty ? path.last.dy : 0) + 100),
                                child: Stack(
                                  children: [
                                    // Jalur Candy
                                    if (path.isNotEmpty)
                                      AnimatedBuilder(
                                        animation: _progress,
                                        builder: (_, __) => CustomPaint(
                                          size: Size(constraints.maxWidth,
                                              path.last.dy + 100),
                                          painter: CandyPathPainter(
                                              path, _progress.value),
                                        ),
                                      ),

                                    // Level Items
                                    ...entries.asMap().entries.map((e) {
                                      final i = e.key;
                                      final entry = e.value;
                                      if (i >= entries.length) return const SizedBox.shrink();
                                      final pos = path[i];
                                      final isLeft = i % 2 == 0;

                                      return Positioned(
                                        left: isLeft ? 17 : null,
                                        right: isLeft ? null : 17,
                                        top: pos.dy - 60,
                                        child: _buildLevelItem(
                                          entry: entry,
                                          isLeft: isLeft,
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                size: 80,
                                color: Colors.white.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Belum ada memory',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.black.withOpacity(0.6),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFB388FF).withOpacity(0.85),
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 2,
              ),
            ),
            child: FloatingActionButton(
              backgroundColor: Colors.transparent,
              elevation: 0,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEntryScreen()),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            ),
          ),
        ),
      ),
    );
  }

  // Background dengan tema login screen
  Widget _bg({required Size size, required Widget child}) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFAF5FF), // soft purple
              Color(0xFFFFF4EC), // peach
            ],
          ),
        ),
        child: Stack(
          children: [
            // Blurred decorative circles
            Positioned(
              top: -60,
              right: -40,
              child: _blurCircle(
                size.width * 0.55,
                const Color(0xFFB388FF).withOpacity(0.25),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -40,
              child: _blurCircle(
                size.width * 0.65,
                const Color(0xFFFFC085).withOpacity(0.22),
              ),
            ),
            Positioned(
              top: size.height * 0.4,
              right: -30,
              child: _blurCircle(
                size.width * 0.4,
                const Color(0xFFFF8FB1).withOpacity(0.18),
              ),
            ),
            child,
          ],
        ),
      );

  Widget _blurCircle(double diameter, Color color) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }

  // Level Item dengan foto + info di samping
Widget _buildLevelItem({
  required entry,
  required bool isLeft,
}) {
  final photo = _buildPhotoCard(
    imageUrl: entry.imageUrl,
    username: entry.userDisplayName ?? 'Unknown',
  );

  final info = Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0), // biar tidak terlalu rapat
    child: Column(
      crossAxisAlignment: isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormatter.formatDateOnly(entry.entryDate),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black.withOpacity(0.75),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _getPreviewNote(entry.note), // hapus kata "preview," kalau memang hanya placeholder
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFFFF6B6B),
            fontWeight: FontWeight.w600,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: isLeft ? TextAlign.left : TextAlign.right,
        ),
      ],
    ),
  );

  return GestureDetector(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailEntryScreen(entry: entry)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: isLeft
          ? [info, const SizedBox(width: 16), photo]
          : [photo, const SizedBox(width: 16), info],
    ),
  );
}

  Widget _buildPhotoCard({
    required String imageUrl,
    required String username,
  }) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              width: 100,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.3),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB388FF).withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: Colors.white.withOpacity(0.2),
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Color(0xFFB388FF)),
                      ),
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.white.withOpacity(0.2),
                    child: const Icon(
                      Icons.broken_image,
                      color: Color(0xFFFF6B9D),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        // Username di bawah foto
        Text(
          'by @$username',
          style: TextStyle(
            fontSize: 9,
            color: Colors.black.withOpacity(0.65),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}