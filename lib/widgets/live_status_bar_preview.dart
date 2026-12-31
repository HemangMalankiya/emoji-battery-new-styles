import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/models/catalog_data.dart';
import '../core/models/status_bar_config.dart';
import '../core/services/overlay_bridge.dart';

class LiveStatusBarPreview extends StatefulWidget {
  final StatusBarConfig config;
  final DeviceSnapshot snapshot;
  final bool interactive;
  final ValueChanged<List<PlacedSticker>>? onStickersChanged;
  final VoidCallback? onTap;
  final String? hintText;

  const LiveStatusBarPreview({
    super.key,
    required this.config,
    required this.snapshot,
    this.interactive = false,
    this.onStickersChanged,
    this.onTap,
    this.hintText,
  });

  @override
  State<LiveStatusBarPreview> createState() => _LiveStatusBarPreviewState();
}

class _LiveStatusBarPreviewState extends State<LiveStatusBarPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  Timer? _frameTimer;
  int _liveFrame = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _restartFrameTimer();
  }

  @override
  void didUpdateWidget(covariant LiveStatusBarPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.liveSpeed != widget.config.liveSpeed ||
        oldWidget.config.liveOn != widget.config.liveOn) {
      _restartFrameTimer();
    }
  }

  void _restartFrameTimer() {
    _frameTimer?.cancel();
    if (!widget.config.liveOn) return;
    final ms = (900 / widget.config.liveSpeed.clamp(0.4, 2.5)).round();
    _frameTimer = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (mounted) {
        setState(() => _liveFrame++);
      }
    });
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  String _moodEmoji(DeviceSnapshot snap, StatusBarConfig cfg) {
    if (!cfg.moodFollows) return cfg.emoji;
    if (snap.charging) return '⚡';
    if (snap.batteryPct >= 80) return '😄';
    if (snap.batteryPct >= 45) return '😊';
    if (snap.batteryPct >= 20) return '😐';
    return '😴';
  }

  String _formatClock(StatusBarConfig cfg) {
    final now = DateTime.now();
    final timeStr = DateFormat(cfg.clock24 ? 'HH:mm' : 'h:mm').format(now);
    if (!cfg.dateOn) return timeStr;
    try {
      final dateStr = DateFormat(cfg.dateFormat).format(now);
      return '$timeStr  $dateStr';
    } catch (_) {
      return '$timeStr  ${DateFormat('d MMM').format(now)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;
    final snap = widget.snapshot;
    final theme = Theme.of(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final scenic = CatalogData.themeById(cfg.bgThemeId);
    final livePack = CatalogData.livePacks.firstWhere(
      (p) => p.id == cfg.livePackId,
      orElse: () => CatalogData.livePacks.first,
    );

    final startColor = cfg.bgUseTheme ? scenic.start : cfg.bgColorObj;
    final endColor = cfg.bgUseTheme ? scenic.end : (cfg.bgUseGradient ? cfg.bgEndColorObj : cfg.bgColorObj);
    final barHeight = cfg.barHeightDp.toDouble().clamp(22.0, 64.0) + 8.0;

    Widget barContent = LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = constraints.maxWidth;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Background layer (solid/gradient/photo)
            Positioned.fill(
              child: Opacity(
                opacity: cfg.bgAlpha.clamp(0.15, 1.0),
                child: cfg.bgImagePath != null && File(cfg.bgImagePath!).existsSync()
                    ? Image.file(
                        File(cfg.bgImagePath!),
                        key: ValueKey(cfg.bgImagePath),
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [startColor, endColor],
                          ),
                        ),
                        child: cfg.bgUseTheme && scenic.motif != 'none'
                            ? CustomPaint(painter: _MotifPainter(scenic.motif, scenic.fgColor))
                            : null,
                      ),
              ),
            ),

            // Subtle camera punch-hole dot (looks crisp & realistic without drawing a fake OS window!)
            Positioned(
              top: 6,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Foreground status bar items (safely scales down on extreme margins so zero overflow can occur)
            Padding(
              padding: EdgeInsets.only(
                left: cfg.leftMarginDp.toDouble().clamp(0, 100),
                right: cfg.rightMarginDp.toDouble().clamp(0, 100),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: math.max(
                      0.0,
                      barWidth -
                          cfg.leftMarginDp.toDouble().clamp(0, 100) -
                          cfg.rightMarginDp.toDouble().clamp(0, 100),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left group: clock + notification badge
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cfg.clockOn)
                            Text(
                              _formatClock(cfg),
                              maxLines: 1,
                              style: TextStyle(
                                color: cfg.clockColorObj,
                                fontSize: cfg.clockSizeSp.clamp(10, 17),
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          if (cfg.showNotifIcons && snap.notifCount > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: cfg.colorForIcon('notif').withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${snap.notifCount}',
                                style: TextStyle(
                                  color: cfg.colorForIcon('notif'),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(width: 12),
                      // Right group: live buddy, mood emoji, system icons, battery sticker & %
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cfg.liveOn)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Text(
                                livePack.frames[_liveFrame % livePack.frames.length],
                                style: TextStyle(fontSize: cfg.liveSizeSp.clamp(12, 22)),
                              ),
                            ),
                          if (cfg.emojiOn)
                            AnimatedBuilder(
                              animation: _animController,
                              builder: (context, child) {
                                final dy = (!disableMotion && cfg.gentleBounce)
                                    ? math.sin(_animController.value * math.pi) * -2.2
                                    : 0.0;
                                return Transform.translate(offset: Offset(0, dy), child: child);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: Text(
                                  _moodEmoji(snap, cfg),
                                  style: TextStyle(fontSize: cfg.emojiSizeSp.clamp(11, 20)),
                                ),
                              ),
                            ),
                          if (snap.airplane)
                            Icon(Icons.airplanemode_active_rounded,
                                size: cfg.sysIconSizeSp + 2, color: cfg.colorForIcon('signal'))
                          else ...[
                            if (cfg.showSignal) ...[
                              Icon(Icons.signal_cellular_alt_rounded,
                                  size: cfg.sysIconSizeSp + 2, color: cfg.colorForIcon('signal')),
                              const SizedBox(width: 2),
                              if (snap.netType.isNotEmpty)
                                Text(
                                  snap.netType,
                                  style: TextStyle(
                                    color: cfg.colorForIcon('signal'),
                                    fontSize: (cfg.sysIconSizeSp - 2).clamp(8, 12),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              const SizedBox(width: 4),
                            ],
                            if (cfg.showWifi && snap.wifiOn) ...[
                              Icon(Icons.wifi_rounded,
                                  size: cfg.sysIconSizeSp + 2, color: cfg.colorForIcon('wifi')),
                              const SizedBox(width: 4),
                            ],
                          ],
                          if (cfg.showBluetooth && snap.bluetoothOn) ...[
                            Icon(Icons.bluetooth_rounded,
                                size: cfg.sysIconSizeSp + 2, color: cfg.colorForIcon('bt')),
                            const SizedBox(width: 3),
                          ],
                          if (cfg.showAlarm && snap.alarmSet) ...[
                            Icon(Icons.alarm_rounded,
                                size: cfg.sysIconSizeSp + 1, color: cfg.colorForIcon('alarm')),
                            const SizedBox(width: 3),
                          ],
                          if (cfg.showRinger && snap.ringerMode == 1) ...[
                            Icon(Icons.vibration_rounded,
                                size: cfg.sysIconSizeSp + 1, color: cfg.colorForIcon('ringer')),
                            const SizedBox(width: 3),
                          ],
                          if (cfg.showHotspot && snap.hotspotOn) ...[
                            Icon(Icons.wifi_tethering_rounded,
                                size: cfg.sysIconSizeSp + 1, color: cfg.colorForIcon('hotspot')),
                            const SizedBox(width: 3),
                          ],
                          if (cfg.stickerAsset.isNotEmpty)
                            Image.asset(
                              cfg.stickerAsset,
                              width: cfg.batterySizeDp.toDouble().clamp(18, 36),
                              height: cfg.batterySizeDp.toDouble().clamp(18, 36),
                              errorBuilder: (_, _, _) => Icon(
                                Icons.battery_charging_full_rounded,
                                size: 20,
                                color: cfg.pctColorObj,
                              ),
                            ),
                          if (cfg.showPercent) ...[
                            const SizedBox(width: 3),
                            Text(
                              '${snap.batteryPct}%',
                              style: TextStyle(
                                color: cfg.pctColorObj,
                                fontSize: cfg.pctSizeSp.clamp(10, 17),
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (snap.charging)
                              Icon(Icons.bolt_rounded, size: 13, color: cfg.pctColorObj),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Draggable placed stickers (up to 8)
            for (var i = 0; i < cfg.stickers.length; i++)
              _buildPlacedSticker(i, cfg.stickers[i], barWidth, barHeight),
          ],
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Container(
              height: barHeight + 22,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.colorScheme.outline, width: 1.5),
              ),
              padding: const EdgeInsets.all(6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: barHeight,
                  width: double.infinity,
                  child: barContent,
                ),
              ),
            ),
          ),
        ),
        if (widget.hintText != null) ...[
          const SizedBox(height: 6),
          Text(widget.hintText!, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }

  Widget _buildPlacedSticker(int index, PlacedSticker st, double barW, double barH) {
    final left = (barW * st.x - st.size / 2).clamp(4.0, math.max(4.0, barW - st.size - 4)).toDouble();
    final top = (barH * st.y - st.size / 2).clamp(2.0, math.max(2.0, barH - st.size - 2)).toDouble();
    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onPanUpdate: widget.interactive
            ? (details) {
                final list = [...widget.config.stickers];
                final cur = list[index];
                list[index] = cur.copyWith(
                  x: cur.x + details.delta.dx / math.max(barW, 1),
                  y: cur.y + details.delta.dy / math.max(barH, 1),
                );
                widget.onStickersChanged?.call(list);
              }
            : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Text(st.emoji, style: TextStyle(fontSize: st.size)),
            if (widget.interactive)
              Positioned(
                right: -8,
                top: -8,
                child: GestureDetector(
                  onTap: () {
                    final list = [...widget.config.stickers]..removeAt(index);
                    widget.onStickersChanged?.call(list);
                  },
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1A1715),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, size: 11, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MotifPainter extends CustomPainter {
  final String motif;
  final Color color;
  _MotifPainter(this.motif, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.14);
    switch (motif) {
      case 'clouds':
        canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.78), 16, paint);
        canvas.drawCircle(Offset(size.width * 0.27, size.height * 0.85), 14, paint);
        canvas.drawCircle(Offset(size.width * 0.74, size.height * 0.24), 18, paint);
      case 'stars':
        for (final pt in const [
          Offset(0.14, 0.28),
          Offset(0.32, 0.70),
          Offset(0.48, 0.26),
          Offset(0.66, 0.72),
          Offset(0.84, 0.30),
        ]) {
          canvas.drawCircle(Offset(size.width * pt.dx, size.height * pt.dy), 1.6, paint..color = color.withValues(alpha: 0.45));
        }
      case 'waves':
        final path = Path()
          ..moveTo(0, size.height * 0.75)
          ..quadraticBezierTo(size.width * 0.25, size.height * 0.55, size.width * 0.5, size.height * 0.75)
          ..quadraticBezierTo(size.width * 0.75, size.height * 0.95, size.width, size.height * 0.7)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(path, paint);
      case 'sun':
        canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.2), 26, paint);
      case 'aurora':
        final path = Path()
          ..moveTo(0, size.height * 0.4)
          ..cubicTo(size.width * 0.3, 0, size.width * 0.6, size.height, size.width, size.height * 0.3)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(path, paint);
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MotifPainter oldDelegate) =>
      oldDelegate.motif != motif || oldDelegate.color != color;
}
