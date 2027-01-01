import 'package:flutter/material.dart';

import '../../../../core/audio/tts_audio_service.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// Accessible audio playback toolbar offering Play, Pause, Stop, and Replay
/// controls with live status and graceful offline-voice fallback notices.
class AudioPlaybackBar extends StatelessWidget {
  const AudioPlaybackBar({
    super.key,
    required this.status,
    required this.strings,
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    required this.onReplay,
  });

  final AudioServiceStatus status;
  final AppStrings strings;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onStop;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isPlaying = status.playbackState == AudioPlaybackState.playing;
    final isPaused = status.playbackState == AudioPlaybackState.paused;

    final stateLabel = switch (status.playbackState) {
      AudioPlaybackState.playing => strings.audioPlaying,
      AudioPlaybackState.paused => strings.audioPaused,
      AudioPlaybackState.error =>
        status.noticeMessage ?? strings.audioStopped,
      _ => strings.audioStopped,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPlaying
              ? AppColors.primary.withValues(alpha: 0.55)
              : AppColors.border,
          width: isPlaying ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isPlaying ? Icons.graphic_eq_rounded : Icons.volume_up_outlined,
                color: AppColors.primary,
                size: 19,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  strings.audioAlertTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                strings.language.nativeName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            stateLabel,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              color: status.playbackState == AudioPlaybackState.error
                  ? AppColors.error
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ControlButton(
                  icon: Icons.play_arrow_rounded,
                  label: strings.audioPlay,
                  isPrimary: !isPlaying,
                  onPressed: isPlaying ? null : onPlay,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ControlButton(
                  icon: Icons.pause_rounded,
                  label: strings.audioPause,
                  onPressed: isPlaying ? onPause : null,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ControlButton(
                  icon: Icons.stop_rounded,
                  label: strings.audioStop,
                  onPressed: (isPlaying || isPaused) ? onStop : null,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ControlButton(
                  icon: Icons.replay_rounded,
                  label: strings.audioReplay,
                  onPressed: onReplay,
                ),
              ),
            ],
          ),
          if (status.usedFallbackVoice &&
              status.noticeMessage != null &&
              status.playbackState != AudioPlaybackState.error) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warningBackground,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                status.noticeMessage!,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.warning,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fg = isPrimary && enabled
        ? Colors.white
        : (enabled ? AppColors.textPrimary : AppColors.textSecondary.withValues(alpha: 0.5));
    final bg = isPrimary && enabled ? AppColors.primary : AppColors.background;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isPrimary && enabled ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
