String formatClock(Duration duration) {
  final hours = duration.inHours;
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
  return '${duration.inMinutes}:$seconds';
}

String formatBytes(int? bytes) {
  if (bytes == null || bytes <= 0) return '';
  const kb = 1024;
  const mb = 1024 * 1024;
  if (bytes < mb) return '${(bytes / kb).round()} KB';
  return '${(bytes / mb).toStringAsFixed(1)} MB';
}

String formatTrackMeta(Duration? duration, int? bytes) {
  final parts = <String>[
    if (duration != null) formatClock(duration),
    if (bytes != null && bytes > 0) formatBytes(bytes),
  ];
  return parts.join(' · ');
}
