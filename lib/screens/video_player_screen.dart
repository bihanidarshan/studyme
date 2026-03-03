import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../models/video_model.dart';
import 'dart:async';

class VideoPlayerScreen extends StatefulWidget {
  final VideoModel video;

  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with SingleTickerProviderStateMixin {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _showControls = true;
  bool _isFullscreen = false;
  Timer? _hideControlsTimer;
  double _volume = 0.8;
  double _brightness = 0.7;
  double _dragStartY = 0;
  double _dragStartValue = 0;
  bool _isDraggingVolume = false;
  bool _isDraggingBrightness = false;
  bool _showVolumeOverlay = false;
  bool _showBrightnessOverlay = false;
  Timer? _overlayTimer;

  late AnimationController _controlsAnimController;
  late Animation<double> _controlsAnim;

  @override
  void initState() {
    super.initState();
    _controlsAnimController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _controlsAnim = CurvedAnimation(
      parent: _controlsAnimController,
      curve: Curves.easeOut,
    );
    _controlsAnimController.forward();

    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video.videoUrl),
    );

    _controller.initialize().then((_) {
      if (mounted) {
        setState(() => _isInitialized = true);
        _controller.setVolume(_volume);
        _startHideControlsTimer();
      }
    });

    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _overlayTimer?.cancel();
    _controller.dispose();
    _controlsAnimController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _controller.value.isPlaying) {
        setState(() => _showControls = false);
        _controlsAnimController.reverse();
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      _controlsAnimController.forward();
      _startHideControlsTimer();
    } else {
      _controlsAnimController.reverse();
    }
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
        _startHideControlsTimer();
      }
    });
  }

  void _skipForward() {
    final current = _controller.value.position;
    final total = _controller.value.duration;
    final newPos = current + const Duration(seconds: 10);
    _controller.seekTo(newPos > total ? total : newPos);
  }

  void _skipBackward() {
    final current = _controller.value.position;
    final newPos = current - const Duration(seconds: 10);
    _controller.seekTo(newPos < Duration.zero ? Duration.zero : newPos);
  }

  void _toggleFullscreen() {
    setState(() => _isFullscreen = !_isFullscreen);
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      return '${d.inHours}:$m:$s';
    }
    return '$m:$s';
  }

  void _showOverlay(bool isVolume) {
    _overlayTimer?.cancel();
    setState(() {
      if (isVolume) {
        _showVolumeOverlay = true;
        _showBrightnessOverlay = false;
      } else {
        _showBrightnessOverlay = true;
        _showVolumeOverlay = false;
      }
    });
    _overlayTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showVolumeOverlay = false;
          _showBrightnessOverlay = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait = !_isFullscreen &&
        MediaQuery.of(context).orientation == Orientation.portrait;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Video player area
          _buildVideoArea(isPortrait),
          // Content below (only in portrait)
          if (isPortrait) Expanded(child: _buildVideoInfo()),
        ],
      ),
    );
  }

  Widget _buildVideoArea(bool isPortrait) {
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: _isFullscreen
          ? MediaQuery.of(context).size.height
          : _isInitialized
              ? MediaQuery.of(context).size.width * 9 / 16
              : 220,
      child: Stack(
        children: [
          // Video
          Center(
            child: _isInitialized
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : const CircularProgressIndicator(
                    color: Color(0xFFFF6B35)),
          ),

          // Gesture detector for controls toggle
          GestureDetector(
            onTap: _toggleControls,
            onHorizontalDragStart: (details) {
              // Used for seeking via progress bar only
            },
            // Left side: brightness drag
            onVerticalDragStart: (details) {
              final screenWidth = MediaQuery.of(context).size.width;
              _isDraggingBrightness = details.globalPosition.dx < screenWidth / 2;
              _isDraggingVolume = !_isDraggingBrightness;
              _dragStartY = details.globalPosition.dy;
              _dragStartValue = _isDraggingVolume ? _volume : _brightness;
            },
            onVerticalDragUpdate: (details) {
              final delta = (_dragStartY - details.globalPosition.dy) /
                  (MediaQuery.of(context).size.height * 0.5);
              if (_isDraggingVolume) {
                final newVol = (_dragStartValue + delta).clamp(0.0, 1.0);
                setState(() => _volume = newVol);
                _controller.setVolume(newVol);
                _showOverlay(true);
              } else if (_isDraggingBrightness) {
                final newBright =
                    (_dragStartValue + delta).clamp(0.0, 1.0);
                setState(() => _brightness = newBright);
                _showOverlay(false);
              }
            },
            onVerticalDragEnd: (_) {
              _isDraggingVolume = false;
              _isDraggingBrightness = false;
            },
            child: Container(
              color: Colors.transparent,
              width: double.infinity,
              height: double.infinity,
            ),
          ),

          // Controls overlay
          FadeTransition(
            opacity: _controlsAnim,
            child: _showControls ? _buildControls() : const SizedBox(),
          ),

          // Volume overlay
          if (_showVolumeOverlay)
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(child: _buildSliderOverlay(
                icon: _volume == 0 ? Icons.volume_off : Icons.volume_up_rounded,
                value: _volume,
                color: const Color(0xFFFF9F1C),
              )),
            ),

          // Brightness overlay
          if (_showBrightnessOverlay)
            Positioned(
              left: 16,
              top: 0,
              bottom: 0,
              child: Center(child: _buildSliderOverlay(
                icon: Icons.brightness_medium_rounded,
                value: _brightness,
                color: const Color(0xFFFF6B35),
              )),
            ),

          // Back button (always visible)
          if (!_isFullscreen)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 16, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSliderOverlay({
    required IconData icon,
    required double value,
    required Color color,
  }) {
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            SizedBox(
              height: 80,
              child: RotatedBox(
                quarterTurns: -1,
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 5),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    value: value,
                    onChanged: (_) {},
                    activeColor: color,
                    inactiveColor: Colors.white24,
                  ),
                ),
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    if (!_isInitialized) return const SizedBox();

    final position = _controller.value.position;
    final duration = _controller.value.duration;
    final progress = duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.6),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.8),
          ],
          stops: const [0, 0.25, 0.6, 1],
        ),
      ),
      child: Stack(
        children: [
          // Center controls
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _controlButton(
                  icon: Icons.replay_10_rounded,
                  onTap: _skipBackward,
                  size: 32,
                ),
                const SizedBox(width: 28),
                GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B35),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B35).withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      _controller.value.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 28),
                _controlButton(
                  icon: Icons.forward_10_rounded,
                  onTap: _skipForward,
                  size: 32,
                ),
              ],
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  // Progress bar
                  GestureDetector(
                    onHorizontalDragUpdate: (details) {
                      final box = context.findRenderObject() as RenderBox;
                      final localPos = box.globalToLocal(details.globalPosition);
                      final seekProgress =
                          (localPos.dx / box.size.width).clamp(0.0, 1.0);
                      _controller.seekTo(duration * seekProgress);
                    },
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6),
                        overlayShape:
                            const RoundSliderOverlayShape(overlayRadius: 12),
                      ),
                      child: Slider(
                        value: progress.clamp(0.0, 1.0),
                        onChanged: (val) {
                          _controller.seekTo(duration * val);
                        },
                        activeColor: const Color(0xFFFF6B35),
                        inactiveColor: Colors.white24,
                        thumbColor: Colors.white,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Text(
                          _formatDuration(position),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                        const Text(
                          ' / ',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        Text(
                          _formatDuration(duration),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                        const Spacer(),
                        // Volume button
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _volume = _volume > 0 ? 0 : 0.8;
                              _controller.setVolume(_volume);
                            });
                            _showOverlay(true);
                          },
                          child: Icon(
                            _volume == 0
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Speed
                        GestureDetector(
                          onTap: _showSpeedSelector,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white54),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${_controller.value.playbackSpeed}x',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Fullscreen
                        GestureDetector(
                          onTap: _toggleFullscreen,
                          child: Icon(
                            _isFullscreen
                                ? Icons.fullscreen_exit_rounded
                                : Icons.fullscreen_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Top info bar
          Positioned(
            top: _isFullscreen ? 16 : 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                _isFullscreen ? 12 : 52,
                _isFullscreen ? 0 : 12,
                12,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.video.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (_isFullscreen)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 22),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback onTap,
    double size = 28,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.4),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: size),
      ),
    );
  }

  void _showSpeedSelector() {
    final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Playback Speed',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
          ),
          ...speeds.map((speed) => ListTile(
                onTap: () {
                  _controller.setPlaybackSpeed(speed);
                  setState(() {});
                  Navigator.pop(context);
                },
                title: Text(
                  speed == 1.0 ? 'Normal (1x)' : '${speed}x',
                  style: TextStyle(
                    color: _controller.value.playbackSpeed == speed
                        ? const Color(0xFFFF6B35)
                        : Colors.white,
                    fontSize: 15,
                  ),
                ),
                trailing: _controller.value.playbackSpeed == speed
                    ? const Icon(Icons.check_rounded,
                        color: Color(0xFFFF6B35))
                    : null,
              )),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildVideoInfo() {
    final video = widget.video;
    return Container(
      color: const Color(0xFF0D0D1A),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B35).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    video.category,
                    style: const TextStyle(
                        color: Color(0xFFFF6B35),
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              video.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.3),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFFF6B35).withOpacity(0.2),
                  child: Text(
                    video.instructor[0],
                    style: const TextStyle(
                        color: Color(0xFFFF6B35), fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.instructor,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Instructor',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Color(0xFFFF9F1C), size: 18),
                    const SizedBox(width: 4),
                    Text(
                      video.rating.toString(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _infoChip(Icons.people_outline_rounded,
                    '${video.formattedStudents} students'),
                const SizedBox(width: 12),
                _infoChip(
                    Icons.access_time_rounded, video.formattedDuration),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'About this course',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              video.description,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                  height: 1.6),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: video.tags
                  .map((tag) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Text(
                          '#$tag',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white54),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
