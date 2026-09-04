import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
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
      title: 'Video Engine',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'SF Pro Display',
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

  late TextEditingController _tsController;
  late TextEditingController _durController;

  Offset _touchPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _tsController = TextEditingController(text: _timescaleValue.toString());
    _durController = TextEditingController(text: _durationValue.toString());
  }

  @override
  void dispose() {
    _tsController.dispose();
    _durController.dispose();
    super.dispose();
  }

  final Map<String, Map<String, String>> _localizedText = {
    'ar': {
      'config': 'الإعدادات ومواصفات المحرك',
      'timescale': 'قيمة Timescale',
      'duration': 'قيمة Duration',
      'speed': 'سرعة المخرجات الحالية',
      'process': 'معالجة الفيديو الآن',
      'processing': 'جاري الحفظ برمجياً...',
      'langTitle': 'لغة واجهة التطبيق',
      'tgBtn': 'قناتنا على التليجرام',
      'success': 'تم تعديل البايتات بنجاح!',
      'error': 'خطأ: ملف الفيديو غير مدعوم',
      'selectSave': 'اكتملت العملية! اختر مسار الحفظ'
    },
    'en': {
      'config': 'Engine Configuration',
      'timescale': 'Timescale Value',
      'duration': 'Duration Value',
      'speed': 'Output Target Speed',
      'process': 'PROCESS NATIVE VIDEO',
      'processing': 'PATCHING BYTES...',
      'langTitle': 'Application Language',
      'tgBtn': 'Join Telegram Channel',
      'success': 'Bytes patched successfully!',
      'error': 'Error: Video file not supported',
      'selectSave': 'Success! Select where to save'
    }
  };

  String _text(String key) => _localizedText[_currentLang]![key]!;

  void _openAppleExpandingMenu() {
    final currentTouchPos = _touchPosition;

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withAlpha(120),
        pageBuilder: (context, animation, secondaryAnimation) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              return Center(
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E).withAlpha(210),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                          color: Colors.white.withAlpha(25), width: 0.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40,
                                height: 5,
                                decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(40),
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              const SizedBox(height: 24),
                              Text(_text('langTitle').toUpperCase(),
                                  style: const TextStyle(
                                      color: CupertinoColors.systemGrey2,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5)),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _ApplePhysicalButton(
                                      onTap: () {
                                        setModalState(
                                            () => _currentLang = 'ar');
                                        setState(() {});
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                        decoration: BoxDecoration(
                                          color: _currentLang == 'ar'
                                              ? CupertinoColors.systemBlue
                                              : Colors.white.withAlpha(10),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Center(
                                            child: Text('العربية',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white))),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _ApplePhysicalButton(
                                      onTap: () {
                                        setModalState(
                                            () => _currentLang = 'en');
                                        setState(() {});
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                        decoration: BoxDecoration(
                                          color: _currentLang == 'en'
                                              ? CupertinoColors.systemBlue
                                              : Colors.white.withAlpha(10),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Center(
                                            child: Text('English',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white))),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _ApplePhysicalButton(
                                onTap: () async {
                                  final Uri url =
                                      Uri.parse('https://t.me/Boss_apps');
                                  await launchUrl(url,
                                      mode: LaunchMode.externalApplication);
                                },
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(10),
                                      borderRadius: BorderRadius.circular(18)),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(CupertinoIcons.paperplane_fill,
                                          color: CupertinoColors.systemBlue,
                                          size: 18),
                                      const SizedBox(width: 8),
                                      Text(_text('tgBtn'),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  CupertinoColors.systemBlue)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final screenSize = MediaQuery.of(context).size;

          double targetX = (currentTouchPos.dx / screenSize.width) * 2 - 1;
          double targetY = (currentTouchPos.dy / screenSize.height) * 2 - 1;

          return ScaleTransition(
            alignment: Alignment(targetX, targetY),
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
              reverseCurve: Curves.easeInBack,
            ),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
      ),
    );
  }

  Future<void> _processVideoFlow() async {
    try {
      FilePickerResult? result = await FilePicker.platform
          .pickFiles(type: FileType.video, allowCompression: false);
      if (result == null || result.files.single.path == null) return;
      String inputPath = result.files.single.path!;

      setState(() => _isProcessing = true);

      final cacheDir = await getTemporaryDirectory();
      final cachedOutputPath = "${cacheDir.path}/temp_patch.mp4";

      await NativeVideoEngine.changeSpeed(inputPath, cachedOutputPath,
          _timescaleValue.toDouble(), _durationValue.toDouble());

      String? saveDir = await FilePicker.platform.getDirectoryPath();
      if (saveDir != null) {
        String finalPath =
            "$saveDir/VideoFX_${DateTime.now().millisecondsSinceEpoch}.mp4";
        await File(cachedOutputPath).copy(finalPath);
        _showAppleToast(_text('success'), CupertinoColors.systemGreen);
      }
    } catch (e) {
      _showAppleToast(_text('error'), CupertinoColors.destructiveRed);
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showAppleToast(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisAlignment: MainAxisAlignment
              .center, // [تم الإصلاح هنا] تعديل الخطأ المطبعي وإضافة قفل القوس
          children: [
            Icon(CupertinoIcons.checkmark_seal_fill, color: color, size: 20),
            const SizedBox(width: 10),
            Text(message,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: Colors.white)),
          ],
        ),
        backgroundColor: const Color(0xFF1C1C1E).withAlpha(240),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 50, left: 50, right: 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getOutputSpeed() {
    if (_timescaleValue == 0) return "0.000x";
    return "${(_durationValue / _timescaleValue).toStringAsFixed(3)}x";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _DynamicRGBAuroraBackground(),
          SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 44),
                          const Text('',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white60)),
                          _ApplePhysicalButton(
                            onTapDown: (details) {
                              _touchPosition = details.globalPosition;
                            },
                            onTap: _openAppleExpandingMenu,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(20),
                                  shape: BoxShape.circle),
                              child: const Icon(
                                  CupertinoIcons.slider_horizontal_3,
                                  color: Colors.white,
                                  size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 60),
                      const Text('Video Engine',
                          style: TextStyle(
                              fontSize: 46,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: -1.5)),
                      const Text('Engine By Ahmed',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.white38,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1)),
                      const SizedBox(height: 50),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C1C1E).withAlpha(130),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                  color: Colors.white.withAlpha(25),
                                  width: 0.5),
                            ),
                            child: Column(
                              children: [
                                _buildAppleInputStepper(
                                  label: _text('timescale'),
                                  controller: _tsController,
                                  onIncrement: () {
                                    setState(() {
                                      _timescaleValue++;
                                      _tsController.text =
                                          _timescaleValue.toString();
                                    });
                                  },
                                  onDecrement: () {
                                    if (_timescaleValue > 1) {
                                      setState(() {
                                        _timescaleValue--;
                                        _tsController.text =
                                            _timescaleValue.toString();
                                      });
                                    }
                                  },
                                  onChanged: (v) => setState(() =>
                                      _timescaleValue =
                                          int.tryParse(v) ?? _timescaleValue),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16.0),
                                  child: Divider(
                                      color: Colors.white.withAlpha(15),
                                      height: 1),
                                ),
                                _buildAppleInputStepper(
                                  label: _text('duration'),
                                  controller: _durController,
                                  onIncrement: () {
                                    setState(() {
                                      _durationValue++;
                                      _durController.text =
                                          _durationValue.toString();
                                    });
                                  },
                                  onDecrement: () {
                                    if (_durationValue > 1) {
                                      setState(() {
                                        _durationValue--;
                                        _durController.text =
                                            _durationValue.toString();
                                      });
                                    }
                                  },
                                  onChanged: (v) => setState(() =>
                                      _durationValue =
                                          int.tryParse(v) ?? _durationValue),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 22),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C1C1E).withAlpha(130),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                  color: Colors.white.withAlpha(25),
                                  width: 0.5),
                            ),
                            child: Row(
                              children: [
                                const Icon(CupertinoIcons.speedometer,
                                    color: CupertinoColors.systemBlue,
                                    size: 22),
                                const SizedBox(width: 12),
                                Text(_text('speed'),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w500)),
                                const Spacer(),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  transitionBuilder: (Widget child,
                                      Animation<double> animation) {
                                    return ScaleTransition(
                                      scale: Tween<double>(begin: 0.7, end: 1.0)
                                          .animate(
                                        CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.elasticOut),
                                      ),
                                      child: FadeTransition(
                                          opacity: animation, child: child),
                                    );
                                  },
                                  child: Text(
                                    _getOutputSpeed(),
                                    key: ValueKey<String>(_getOutputSpeed()),
                                    style: const TextStyle(
                                        color: CupertinoColors.systemBlue,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),
                      _ApplePhysicalButton(
                        onTap: _isProcessing ? null : _processVideoFlow,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: double.infinity,
                          height: 64,
                          decoration: BoxDecoration(
                            color: _isProcessing
                                ? Colors.white.withAlpha(30)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Center(
                            child: _isProcessing
                                ? const CupertinoActivityIndicator(
                                    color: Colors.black, radius: 13)
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(CupertinoIcons.sparkles,
                                          color: Colors.black, size: 20),
                                      const SizedBox(width: 8),
                                      Text(_text('process'),
                                          style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAppleInputStepper({
    required String label,
    required TextEditingController controller,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    required Function(String) onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w500)),
        Row(
          children: [
            _ApplePhysicalButton(
              onTap: onDecrement,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: Colors.white.withAlpha(15), shape: BoxShape.circle),
                child: const Icon(CupertinoIcons.minus,
                    color: Colors.white, size: 18),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 55,
              height: 38,
              child: CupertinoTextField(
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                onChanged: onChanged,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
                decoration: BoxDecoration(color: Colors.transparent),
                cursorColor: CupertinoColors.systemBlue,
              ),
            ),
            const SizedBox(width: 10),
            _ApplePhysicalButton(
              onTap: onIncrement,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: Colors.white.withAlpha(15), shape: BoxShape.circle),
                child: const Icon(CupertinoIcons.plus,
                    color: Colors.white, size: 18),
              ),
            ),
          ],
        )
      ],
    );
  }
}

class _ApplePhysicalButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Function(TapDownDetails)? onTapDown;

  const _ApplePhysicalButton(
      {super.key, required this.child, this.onTap, this.onTapDown});

  @override
  State<_ApplePhysicalButton> createState() => _ApplePhysicalButtonState();
}

class _ApplePhysicalButtonState extends State<_ApplePhysicalButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 80));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.90).animate(
      CurvedAnimation(
          parent: _animController,
          curve: Curves.easeInOut,
          reverseCurve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) {
        if (widget.onTap != null) _animController.forward();
        if (widget.onTapDown != null) widget.onTapDown!(details);
      },
      onTapUp: (_) {
        if (widget.onTap != null) {
          _animController.reverse();
          widget.onTap!();
          HapticFeedback.mediumImpact();
        }
      },
      onTapCancel: () {
        if (widget.onTap != null) _animController.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _animController.isAnimating || _animController.isCompleted
                ? 0.75
                : 1.0,
            child: child,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

class _DynamicRGBAuroraBackground extends StatefulWidget {
  // [تم الإصلاح هنا] إزالة الإذن غير المستخدم من كلاس الخلفية الداخلي لمنع تحذيرات unused_element
  const _DynamicRGBAuroraBackground();

  @override
  State<_DynamicRGBAuroraBackground> createState() =>
      _DynamicRGBAuroraBackgroundState();
}

class _DynamicRGBAuroraBackgroundState
    extends State<_DynamicRGBAuroraBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        final rad = _bgController.value * 2 * math.pi;
        return Stack(
          children: [
            Container(color: Colors.black),
            Positioned(
              top: size.height * 0.15 + (math.sin(rad) * 80),
              left: size.width * 0.1 + (math.cos(rad) * 60),
              child: Container(
                  width: 320,
                  height: 320,
                  decoration: const BoxDecoration(
                      color: Color(0xFFFF2D55), shape: BoxShape.circle)),
            ),
            Positioned(
              bottom: size.height * 0.2 + (math.cos(rad) * 90),
              right: size.width * 0.05 + (math.sin(rad) * 70),
              child: Container(
                  width: 350,
                  height: 350,
                  decoration: const BoxDecoration(
                      color: Color(0xFF007AFF), shape: BoxShape.circle)),
            ),
            Positioned(
              top: size.height * 0.45 - (math.sin(rad) * 100),
              right: size.width * 0.2 + (math.cos(rad) * 80),
              child: Container(
                  width: 280,
                  height: 280,
                  decoration: const BoxDecoration(
                      color: Color(0xFF34C759), shape: BoxShape.circle)),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 140, sigmaY: 140),
                child: Container(color: Colors.black.withAlpha(90)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class NativeVideoEngine {
  static Future<int> changeSpeed(
      String inputPath, String outputPath, double tsDiv, double durDiv) async {
    File inFile = File(inputPath);
    Uint8List buf = await inFile.readAsBytes();
    Uint8List writableBuf = Uint8List.fromList(buf);
    ByteData bd = ByteData.view(writableBuf.buffer);

    int c1 = _patchAtom(writableBuf, bd, [109, 118, 104, 100], tsDiv, durDiv);
    int c2 = _patchAtom(writableBuf, bd, [109, 100, 104, 100], tsDiv, durDiv);

    if (c1 == 0 && c2 == 0) {
      throw Exception("الملف غير مدعوم.");
    }

    File outFile = File(outputPath);
    if (outFile.existsSync()) {
      outFile.deleteSync();
    }
    await outFile.writeAsBytes(writableBuf);

    return c1 + c2;
  }

  static int _patchAtom(Uint8List buf, ByteData bd, List<int> pattern,
      double tsDiv, double durDiv) {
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
            int tsOff, durOff;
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
            // كتم التحذير
          }
        }
        i += pattern.length - 1;
      }
    }
    return patched;
  }
}
