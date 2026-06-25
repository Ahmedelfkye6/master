import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const VideoFXStudioApp());
}

class VideoFXStudioApp extends StatelessWidget {
  const VideoFXStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VideoFX Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF05070D),
        fontFamily: 'SF Pro Display',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8B5CF6),
          secondary: Color(0xFF5AC8FA),
          surface: Color(0xD1191E28),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _timescaleValue = 5;
  int _durationValue = 5;
  bool _isProcessing = false;
  String _currentLang = 'ar';

  final Map<String, Map<String, String>> _localizedText = {
    'ar': {
      'config': 'الإعدادات والمواصفات',
      'timescale': 'قيمة Timescale',
      'duration': 'قيمة Duration',
      'speed': 'سرعة المخرجات',
      'process': 'تعديل الفيديو',
      'processing': 'جاري المعالجة...',
      'aboutTitle': 'عن مصنّع البرنامج',
      'aboutBody': 'تم تطوير هذا التطبيق بالكامل بواسطة المطور أحمد. يحتوي على محرك ثنائي سريع للغاية لتعديل أوقات ملفات الـ MP4 بدون ريندير أو خسارة جودة.',
      'langTitle': 'لغة التطبيق',
      'tgBtn': 'قناة التليجرام الخاصة بنا',
      'close': 'إغلاق',
      'success': 'تم الحفظ بنجاح!',
      'cancel': 'تم إلغاء الحفظ',
      'error': 'خطأ: الملف غير مدعوم أو تالف',
      'selectSave': 'تمت المعالجة! اختر مكان حفظ الفيديو'
    },
    'en': {
      'config': 'Configuration',
      'timescale': 'Timescale Value',
      'duration': 'Duration Value',
      'speed': 'Output Speed',
      'process': 'PROCESS VIDEO',
      'processing': 'PROCESSING...',
      'aboutTitle': 'About Developer',
      'aboutBody': 'This application was fully developed by Ahmed. It features a high-performance binary native engine to modify MP4 timestamps instantly without re-encoding or quality loss.',
      'langTitle': 'App Language',
      'tgBtn': 'Our Telegram Channel',
      'close': 'Close',
      'success': 'Saved successfully!',
      'cancel': 'Saving cancelled',
      'error': 'Error: Unsupported file or corrupted',
      'selectSave': 'Processing done! Choose where to save the video'
    }
  };

  String _text(String key) => _localizedText[_currentLang]![key]!;

  Future<void> _openTelegram() async {
    final Uri url = Uri.parse('https://t.me/Boss_apps');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      _showSnackBar(_currentLang == 'ar' ? 'لا يمكن فتح الرابط' : 'Cannot open link', Colors.redAccent);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message, 
          style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white, fontFamily: 'SF Pro Display')
        ),
        backgroundColor: const Color(0xD1191E28),
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withAlpha(20), width: 1.0),
        ),
      ),
    );
  }

  String _getOutputSpeed() {
    if (_timescaleValue == 0) return "0.000x";
    double speed = _durationValue / _timescaleValue;
    return "${speed.toStringAsFixed(3)}x";
  }

  void _showVisionMenu() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(140),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: AlertDialog(
                backgroundColor: const Color(0xD1191E28),
                shadowColor: Colors.black.withAlpha(25),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: BorderSide(color: Colors.white.withAlpha(20), width: 1.0),
                ),
                title: Row(
                  children: [
                    const Icon(CupertinoIcons.settings, color: Color(0xFF8B5CF6), size: 20),
                    const SizedBox(width: 12),
                    Text(
                      _text('config'),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: 'SF Pro Display'),
                    ),
                  ],
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(_text('langTitle').toUpperCase(), style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _SpatialButton(
                              onTap: () {
                                setModalState(() => _currentLang = 'ar');
                                setState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _currentLang == 'ar' ? Colors.white.withAlpha(25) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: _currentLang == 'ar' ? const Color(0xFF5AC8FA).withAlpha(60) : Colors.white.withAlpha(15)),
                                ),
                                child: const Center(child: Text('العربية', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.white))),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SpatialButton(
                              onTap: () {
                                setModalState(() => _currentLang = 'en');
                                setState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _currentLang == 'en' ? Colors.white.withAlpha(25) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: _currentLang == 'en' ? const Color(0xFF5AC8FA).withAlpha(60) : Colors.white.withAlpha(15)),
                                ),
                                child: const Center(child: Text('English', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.white))),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(_text('aboutTitle').toUpperCase(), style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                      const SizedBox(height: 10),
                      Text(
                        _text('aboutBody'),
                        style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFFA1A1AA), fontWeight: FontWeight.w400),
                      ),
                      const SizedBox(height: 28),
                      _SpatialButton(
                        onTap: () {
                          Navigator.pop(context);
                          _openTelegram();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(20),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withAlpha(20)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(CupertinoIcons.paperplane, color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(_text('tgBtn'), style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(_text('close'), style: const TextStyle(color: Color(0xFFA1A1AA), fontWeight: FontWeight.w500)),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _processVideoFlow() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowCompression: false,
      );

      if (result == null || result.files.single.path == null) return;
      String inputPath = result.files.single.path!;

      setState(() {
        _isProcessing = true;
      });

      final cacheDir = await getTemporaryDirectory();
      final cachedOutputPath = "${cacheDir.path}/temp_patch.mp4";

      int patchedCount = await NativeVideoEngine.changeSpeed(
        inputPath,
        cachedOutputPath,
        _timescaleValue.toDouble(),
        _durationValue.toDouble(),
      );

      _showSnackBar(_text('selectSave'), const Color(0xFF5AC8FA));
      String? saveDirectory = await FilePicker.platform.getDirectoryPath(
        dialogTitle: _currentLang == 'ar' ? 'حفظ الفيديو المُعدل' : 'Save Modified Video',
      );

      if (saveDirectory != null) {
        String finalPath = "$saveDirectory/VideoFX_${DateTime.now().millisecondsSinceEpoch}.mp4";
        await File(cachedOutputPath).copy(finalPath);
        _showSnackBar("${_text('success')} ($patchedCount)", const Color(0xFF4FD1C5));
      } else {
        _showSnackBar(_text('cancel'), const Color(0xFF6B7280));
      }

      final tempFile = File(cachedOutputPath);
      if (tempFile.existsSync()) tempFile.deleteSync();

    } catch (e) {
      _showSnackBar(_text('error'), Colors.redAccent);
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 250),
        builder: (context, opacity, child) {
          return Opacity(opacity: opacity, child: child);
        },
        child: Stack(
          children: [
            // Ultra Soft Vignette Subtle Lighting
            Positioned(
              top: -200,
              left: -100,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF5AC8FA).withAlpha(10),
                ),
                child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 160, sigmaY: 160), child: Container()),
              ),
            ),
            Positioned(
              bottom: -200,
              right: -100,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF8B5CF6).withAlpha(10),
                ),
                child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 160, sigmaY: 160), child: Container()),
              ),
            ),
            
            // Core Layout Structure
            SafeArea(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 600),
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      
                      // Header Navigation Control
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _SpatialMenuButton(
                            onTap: _showVisionMenu,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(15),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: Colors.white.withAlpha(20), width: 1.0),
                                  ),
                                  child: const Icon(Icons.apps_rounded, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(),
                        ],
                      ),
                      
                      const Spacer(),

                      // Premium Branding Typography Block
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFFFFFFFF), Color(0xFFFAFAFA), Color(0xFFA1A1AA)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ).createShader(bounds),
                            child: const Text(
                              'VideoFX Studio',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Video Engine By Ahmed',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFA1A1AA),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 48),

                      // Refined visionOS Floating Glass Canvas
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: const Color(0xD1191E28),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: Colors.white.withAlpha(20), width: 1.0),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(25),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Context Header Label
                                Row(
                                  children: [
                                    const Icon(Icons.tune_rounded, color: Color(0xFF8B5CF6), size: 18),
                                    const SizedBox(width: 12),
                                    Text(
                                      _text('config'),
                                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 28),
                                
                                // Timescale Stepper Cell
                                _buildVisionStepper(
                                  icon: CupertinoIcons.gauge,
                                  iconColor: const Color(0xFF5AC8FA),
                                  label: _text('timescale'),
                                  value: _timescaleValue,
                                  onIncrement: () => setState(() => _timescaleValue++),
                                  onDecrement: () => setState(() {
                                    if (_timescaleValue > 1) _timescaleValue--;
                                  }),
                                ),
                                const SizedBox(height: 16),
                                
                                // Duration Stepper Cell
                                _buildVisionStepper(
                                  icon: CupertinoIcons.timer,
                                  iconColor: const Color(0xFF8B5CF6),
                                  label: _text('duration'),
                                  value: _durationValue,
                                  onIncrement: () => setState(() => _durationValue++),
                                  onDecrement: () => setState(() {
                                    if (_durationValue > 1) _durationValue--;
                                  }),
                                ),
                                const SizedBox(height: 24),
                                
                                // Output Metric Banner
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white.withAlpha(15)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(CupertinoIcons.graph_square, color: Color(0xFFA1A1AA), size: 18),
                                      const SizedBox(width: 12),
                                      Text(_text('speed'), style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 15, fontWeight: FontWeight.w500)),
                                      const Spacer(),
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 200),
                                        transitionBuilder: (Widget child, Animation<double> animation) {
                                          return FadeTransition(opacity: animation, child: child);
                                        },
                                        child: Text(
                                          _getOutputSpeed(),
                                          key: ValueKey<String>(_getOutputSpeed()),
                                          style: const TextStyle(color: Color(0xFF5AC8FA), fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 28),

                      // Glass Integrated Action Pipeline Button
                      _SpatialButton(
                        onTap: _isProcessing ? null : _processVideoFlow,
                        child: Container(
                          width: double.infinity,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF5AC8FA), Color(0xFF8B5CF6)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF8B5CF6).withAlpha(35),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isProcessing)
                                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              else ...[
                                const Icon(CupertinoIcons.play_fill, color: Colors.white, size: 18),
                                const SizedBox(width: 10),
                              ],
                              Text(
                                _isProcessing ? _text('processing') : _text('process'),
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const Spacer(),

                      // Minimalist Global Features Platform Container
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(12),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white.withAlpha(15)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(child: _buildSystemFooterItem(CupertinoIcons.bolt, const Color(0xFF5AC8FA), 'Fast Engine', 'No Render')),
                                Container(width: 1, height: 28, color: Colors.white.withAlpha(15)),
                                Expanded(child: _buildSystemFooterItem(Icons.verified_user_outlined, const Color(0xFF8B5CF6), 'High Quality', 'Original Bitrate')),
                                Container(width: 1, height: 28, color: Colors.white.withAlpha(15)),
                                Expanded(child: _buildSystemFooterItem(CupertinoIcons.clock, const Color(0xFF4FD1C5), 'Quick Process', 'Native Patch')),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisionStepper({
    required IconData icon,
    required Color iconColor,
    required String label,
    required int value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(15), width: 1.0),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(value.toString(), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SpatialButton(
                onTap: onDecrement,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(15),
                    border: Border.all(color: Colors.white.withAlpha(20), width: 1.0),
                  ),
                  child: const Icon(CupertinoIcons.minus, color: Colors.white, size: 14),
                ),
              ),
              const SizedBox(width: 12),
              _SpatialButton(
                onTap: onIncrement,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(15),
                    border: Border.all(color: Colors.white.withAlpha(20), width: 1.0),
                  ),
                  child: const Icon(CupertinoIcons.plus, color: Colors.white, size: 14),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSystemFooterItem(IconData icon, Color color, String title, String subtitle) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 10, fontWeight: FontWeight.w400), textAlign: TextAlign.center),
      ],
    );
  }
}

// Apple Standard Micro-interaction Scale Animator
class _SpatialButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _SpatialButton({required this.child, this.onTap});

  @override
  State<_SpatialButton> createState() => _SpatialButtonState();
}

class _SpatialButtonState extends State<_SpatialButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _isPressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _isPressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: widget.child,
      ),
    );
  }
}

// Apple Style Menu Micro-Rotator Control
class _SpatialMenuButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _SpatialMenuButton({required this.child, this.onTap});

  @override
  State<_SpatialMenuButton> createState() => _SpatialMenuButtonState();
}

class _SpatialMenuButtonState extends State<_SpatialMenuButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedRotation(
        turns: _isPressed ? 0.25 : 0.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: _isPressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: widget.child,
        ),
      ),
    );
  }
}

// Processing Native Binary Architecture Layer (Completely Untouched Logic)
class NativeVideoEngine {
  static Future<int> changeSpeed(String inputPath, String outputPath, double tsDiv, double durDiv) async {
    File inFile = File(inputPath);
    
    Uint8List buf = await inFile.readAsBytes();
    Uint8List writableBuf = Uint8List.fromList(buf);
    ByteData bd = ByteData.view(writableBuf.buffer);
    
    int c1 = _patchAtom(writableBuf, bd, [109, 118, 104, 100], tsDiv, durDiv);
    int c2 = _patchAtom(writableBuf, bd, [109, 100, 104, 100], tsDiv, durDiv);
    
    if (c1 == 0 && c2 == 0) {
      throw Exception("الملف غير مدعوم أو تالف.");
    }
    
    File outFile = File(outputPath);
    if (outFile.existsSync()) outFile.deleteSync();
    await outFile.writeAsBytes(writableBuf);
  
    return c1 + c2;
  }

  static int _patchAtom(Uint8List buf, ByteData bd, List<int> pattern, double tsDiv, double durDiv) {
    int patched = 0;
    if (pattern.length > buf.length) return 0;

    for (int i = 0; i <= buf.length - pattern.length; i++) {
      bool match = true;
      for (int j = 0; j < pattern.length; j++) {
        if (buf[i + j] != pattern[j]) {
          match = false;
          break;
        }
      }
      
      if (match) {
        int pos = i - 4;
        if (pos >= 0 && pos + 12 <= buf.length) {
          try {
            int version = buf[pos + 8];
            int tsOff;
            int durOff;

            if (version == 0) {
              tsOff = pos + 20;
              durOff = pos + 24;
              if (tsOff + 4 <= buf.length && durOff + 4 <= buf.length) {
                int oldTs = bd.getUint32(tsOff, Endian.big);
                int oldDur = bd.getUint32(durOff, Endian.big);
                
                int newTs = (oldTs / tsDiv).round();
                int newDur = (oldDur / durDiv).round();
                if (newTs < 1) newTs = 1;
                if (newDur < 1) newDur = 1;

                bd.setUint32(tsOff, newTs, Endian.big);
                bd.setUint32(durOff, newDur, Endian.big);
                patched++;
              }
            } else {
              tsOff = pos + 28;
              durOff = pos + 32;
              if (tsOff + 4 <= buf.length && durOff + 8 <= buf.length) {
                int oldTs = bd.getUint32(tsOff, Endian.big);
                int oldDur = bd.getUint64(durOff, Endian.big);
                
                int newTs = (oldTs / tsDiv).round();
                int newDur = (oldDur / durDiv).round();
                if (newTs < 1) newTs = 1;
                if (newDur < 1) newDur = 1;

                bd.setUint32(tsOff, newTs, Endian.big);
                bd.setUint64(durOff, newDur, Endian.big);
                patched++;
              }
            }
          } catch (e) {
            // No-op
          }
        }
        i += pattern.length - 1;
      }
    }
    return patched;
  }
}