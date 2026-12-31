import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../localization/app_strings.dart';
import '../models/quiz_models.dart';
import '../services/report_exporter.dart';
import '../state/game_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_background.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/confetti_overlay.dart';
import 'quiz_screen.dart';

class ResultScreen extends StatefulWidget {
  final QuizResult result;
  final GameStats stats;

  const ResultScreen({
    super.key,
    required this.result,
    required this.stats,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _showReview = false;

  String get _titleMessage {
    final acc = widget.result.accuracy;
    if (acc >= 0.9) return 'અદભુત! તમે જીનિયસ છો!';
    if (acc >= 0.7) return 'ખૂબ સરસ રમ્યા!';
    if (acc >= 0.4) return 'સરસ પ્રયાસ! આગળ વધો!';
    return 'હિંમત ન હારો, ફરી પ્રયાસ કરો!';
  }

  IconData get _trophyIcon {
    final acc = widget.result.accuracy;
    if (acc >= 0.7) return Icons.emoji_events_rounded;
    if (acc >= 0.4) return Icons.military_tech_rounded;
    return Icons.sentiment_satisfied_alt_rounded;
  }

  int get _starCount {
    final acc = widget.result.accuracy;
    if (acc >= 0.85) return 3;
    if (acc >= 0.55) return 2;
    if (acc >= 0.25) return 1;
    return 0;
  }

  void _playAgain() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: QuizScreen(
            category: widget.result.category,
            difficulty: widget.result.difficulty,
            stats: widget.stats,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final accuracyPercent = (r.accuracy * 100).round();

    return Scaffold(
      body: AnimatedBackground(
        child: Stack(
          children: [
            ConfettiOverlay(isActive: r.accuracy >= 0.6 || r.isNewHighScore),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: BouncyButton(
                        playFeedback: widget.stats.soundEnabled,
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.35),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildTrophyHeader(),
                    const SizedBox(height: 18),
                    _buildScoreCard(accuracyPercent),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            label: _s.homeBtn,
                            icon: Icons.home_rounded,
                            background: Colors.white,
                            textColor: AppTheme.textDark,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            label: _s.replayBtn,
                            icon: Icons.replay_rounded,
                            gradient: AppTheme.goldGradient,
                            textColor: AppTheme.textDark,
                            onTap: _playAgain,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildActionButton(
                      label: '🖨️ Print / Copy Test Report',
                      icon: Icons.print_rounded,
                      background: const Color(0xFF0EA5E9),
                      textColor: Colors.white,
                      onTap: () async {
                        final report = ReportExporter.buildTextReport(r, _s);
                        await Clipboard.setData(ClipboardData(text: report));
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'ટેસ્ટ રિપોર્ટ કોપી થઈ ગયો! Notes/Docs/WhatsApp માં પેસ્ટ કરીને Print/PDF કરી શકો છો.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    _buildReviewToggle(),
                    if (_showReview) ...[
                      const SizedBox(height: 12),
                      ...List.generate(r.records.length, _buildReviewCard),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrophyHeader() {
    return Column(
      children: [
        if (widget.result.isNewHighScore)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: AppTheme.deepIndigo, size: 18),
                const SizedBox(width: 6),
                Text(
                  _s.newHigh,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: AppTheme.deepIndigo,
                  ),
                ),
              ],
            ),
          ),
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            gradient: AppTheme.goldGradient,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(_trophyIcon, size: 54, color: AppTheme.deepIndigo),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final filled = i < _starCount;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                filled ? Icons.star_rounded : Icons.star_outline_rounded,
                size: i == 1 ? 40 : 32,
                color: filled ? AppTheme.sunnyYellow : Colors.white54,
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          _titleMessage,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            shadows: [
              Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.result.category.title} • ${widget.result.difficulty.label}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  AppStrings get _s => AppStrings.of(widget.stats.targetLanguage.code);

  Widget _buildScoreCard(int accuracyPercent) {
    final r = widget.result;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.creamWhite,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            _s.totalScore,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${r.score}',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: AppTheme.primaryPurple,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildResultStat(
                  icon: Icons.check_circle_rounded,
                  color: AppTheme.mintGreen,
                  label: _s.correctAns,
                  value: '${r.correctCount}/${r.totalQuestions}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultStat(
                  icon: Icons.pie_chart_rounded,
                  color: AppTheme.skyBlue,
                  label: _s.accuracy,
                  value: '$accuracyPercent%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildResultStat(
                  icon: Icons.local_fire_department_rounded,
                  color: AppTheme.warmOrange,
                  label: _s.maxStreak,
                  value: '${r.maxStreak}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultStat(
                  icon: Icons.monetization_on_rounded,
                  color: const Color(0xFFFFA000),
                  label: _s.coinsEarned,
                  value: '+${r.coinsEarned}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultStat({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.11),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color textColor,
    required VoidCallback onTap,
    Color? background,
    LinearGradient? gradient,
  }) {
    return BouncyButton(
      playFeedback: widget.stats.soundEnabled,
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: background,
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 22),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewToggle() {
    return BouncyButton(
      playFeedback: widget.stats.soundEnabled,
      onTap: () => setState(() => _showReview = !_showReview),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              _showReview ? _s.hideReview : _s.showReview,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              _showReview
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(int index) {
    final rec = widget.result.records[index];
    final q = rec.question;
    final statusColor = rec.isCorrect
        ? AppTheme.mintGreen
        : rec.isSkipped
            ? AppTheme.warmOrange
            : AppTheme.coralRed;

    final statusLabel = rec.isCorrect
        ? 'સાચો'
        : rec.isSkipped
            ? 'સ્કિપ'
            : rec.timedOut
                ? 'સમય પૂરો'
                : 'ખોટો';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.creamWhite,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${index + 1}. $statusLabel',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            q.question,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'સાચો જવાબ: ${q.options[q.correctIndex]}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkGreen,
            ),
          ),
          if (!rec.isCorrect && rec.selectedIndex != null)
            Text(
              'તમારો જવાબ: ${q.options[rec.selectedIndex!]}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.darkRed,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            q.explanation,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
