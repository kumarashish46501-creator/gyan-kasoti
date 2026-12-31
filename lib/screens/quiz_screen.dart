import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/quiz_data.dart';
import '../localization/app_strings.dart';
import '../models/quiz_models.dart';
import '../services/online_quiz_service.dart';
import '../state/game_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_background.dart';
import '../widgets/bouncy_button.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final QuizCategory category;
  final QuizDifficulty difficulty;
  final GameStats stats;

  const QuizScreen({
    super.key,
    required this.category,
    required this.difficulty,
    required this.stats,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxLives = 3;
  static const int _roundLength = 10;

  late List<QuizQuestion> _questions;
  bool _isLoading = true;
  bool _isLiveRound = false;
  String? _statusNotice;
  int _currentIndex = 0;
  int _lives = _maxLives;
  int _score = 0;
  int _streak = 0;
  int _maxStreak = 0;
  int _correctCount = 0;
  int _coinsEarned = 0;

  late int _maxTime;
  late int _timeLeft;
  Timer? _timer;

  bool _answered = false;
  bool _timedOut = false;
  int? _selectedOption;
  int? _lastPointsGain;
  final Set<int> _hiddenOptions = {};

  // Lifelines (1 use each per round)
  bool _usedFiftyFifty = false;
  bool _usedExtraTime = false;
  bool _usedSkip = false;

  final List<AnsweredRecord> _records = [];
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _maxTime = widget.difficulty.secondsPerQuestion;
    _timeLeft = _maxTime;

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final targetLang = widget.stats.targetLanguage;
    if (widget.stats.onlineMode) {
      final live = await OnlineQuizService.fetchLiveQuestions(
        categoryId: widget.category.id,
        difficulty: widget.difficulty,
        targetLanguage: targetLang,
        amount: _roundLength,
      );
      if (!mounted) return;
      if (live.isNotEmpty) {
        setState(() {
          _questions = live;
          _isLiveRound = true;
          _isLoading = false;
        });
        _startTimer();
        return;
      }
      _statusNotice = 'ઇન્ટરનેટ મળ્યું નથી — ઓફલાઈન ગુજરાતી પ્રશ્નો લોડ કર્યા છે!';
    }

    // Offline mode: curated questions + unlimited Gujarati Math generator when needed!
    final poolIds = widget.category.id == QuizData.mixedCategory.id
        ? QuizData.allQuestions.map((q) => q.id)
        : QuizData.allQuestions
            .where((q) => q.categoryId == widget.category.id)
            .map((q) => q.id);
    final remaining = widget.stats.unseenCount(poolIds);

    List<QuizQuestion> loaded;
    if (widget.category.id == 'math_logic' && remaining < _roundLength) {
      loaded = OnlineQuizService.generateGujaratiMathQuestions(count: _roundLength);
    } else {
      loaded = QuizData.getQuestionsForRound(
        categoryId: widget.category.id,
        seenIds: widget.stats.seenQuestionIds,
        limit: _roundLength,
      );
    }

    // Also auto-translate offline Gujarati questions if user chose another Indian language or English!
    if (targetLang.code != 'gu') {
      loaded = await OnlineQuizService.translateQuestions(
        questions: loaded,
        fromCode: 'gu',
        target: targetLang,
      );
    }

    if (!mounted) return;
    setState(() {
      _questions = loaded;
      _isLiveRound = false;
      _isLoading = false;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  QuizQuestion get _currentQuestion => _questions[_currentIndex];

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _answered) {
        timer.cancel();
        return;
      }
      if (_timeLeft <= 1) {
        timer.cancel();
        _handleTimeout();
      } else {
        setState(() => _timeLeft -= 1);
      }
    });
  }

  void _feedbackLight() {
    if (widget.stats.soundEnabled) {
      HapticFeedback.selectionClick();
      SystemSound.play(SystemSoundType.click);
    }
  }

  void _feedbackWrong() {
    if (widget.stats.soundEnabled) {
      HapticFeedback.heavyImpact();
    }
    _shakeController.forward(from: 0);
  }

  void _feedbackRight() {
    if (widget.stats.soundEnabled) {
      HapticFeedback.mediumImpact();
      SystemSound.play(SystemSoundType.click);
    }
  }

  void _handleTimeout() {
    setState(() {
      _timeLeft = 0;
      _answered = true;
      _timedOut = true;
      _selectedOption = null;
      _lastPointsGain = 0;
      _streak = 0;
      _lives = (_lives - 1).clamp(0, _maxLives);
      _records.add(
        AnsweredRecord(
          question: _currentQuestion,
          selectedIndex: null,
          timedOut: true,
        ),
      );
    });
    _feedbackWrong();
  }

  void _selectOption(int index) {
    if (_answered || _hiddenOptions.contains(index)) return;
    _timer?.cancel();

    final isCorrect = index == _currentQuestion.correctIndex;
    int gained = 0;

    if (isCorrect) {
      _streak += 1;
      if (_streak > _maxStreak) _maxStreak = _streak;
      _correctCount += 1;

      final streakBonus = _streak >= 2 ? min(_streak, 5) * 25 : 0;
      final rawPoints = 100 + (_timeLeft * 5) + streakBonus;
      gained = (rawPoints * widget.difficulty.scoreMultiplier).round();
      _score += gained;
      _coinsEarned += _timeLeft >= (_maxTime * 0.6) ? 15 : 10;
      _feedbackRight();
    } else {
      _streak = 0;
      _lives = (_lives - 1).clamp(0, _maxLives);
      _feedbackWrong();
    }

    setState(() {
      _answered = true;
      _timedOut = false;
      _selectedOption = index;
      _lastPointsGain = gained;
      _records.add(
        AnsweredRecord(
          question: _currentQuestion,
          selectedIndex: index,
        ),
      );
    });
  }

  void _useFiftyFifty() {
    if (_usedFiftyFifty || _answered) return;
    _feedbackLight();

    final wrongIndices = List.generate(4, (i) => i)
      ..remove(_currentQuestion.correctIndex)
      ..shuffle(Random());

    setState(() {
      _usedFiftyFifty = true;
      _hiddenOptions.addAll(wrongIndices.take(2));
    });
  }

  void _useExtraTime() {
    if (_usedExtraTime || _answered) return;
    _feedbackLight();
    setState(() {
      _usedExtraTime = true;
      _timeLeft += 15;
      if (_timeLeft > _maxTime) _maxTime = _timeLeft;
    });
  }

  void _useSkip() {
    if (_usedSkip || _answered) return;
    _timer?.cancel();
    _feedbackLight();

    setState(() {
      _usedSkip = true;
      _records.add(
        AnsweredRecord(
          question: _currentQuestion,
          selectedIndex: null,
          isSkipped: true,
        ),
      );
    });
    _advanceQuestion();
  }

  void _advanceQuestion() {
    final bool outOfLives = _lives <= 0;
    final bool finishedAll = _currentIndex >= _questions.length - 1;

    if (outOfLives || finishedAll) {
      _finishGame();
      return;
    }

    setState(() {
      _currentIndex += 1;
      _maxTime = widget.difficulty.secondsPerQuestion;
      _timeLeft = _maxTime;
      _answered = false;
      _timedOut = false;
      _selectedOption = null;
      _lastPointsGain = null;
      _hiddenOptions.clear();
    });
    _startTimer();
  }

  void _finishGame() {
    _timer?.cancel();
    if (!_isLiveRound) {
      final categoryPoolIds = widget.category.id == QuizData.mixedCategory.id
          ? QuizData.allQuestions.map((q) => q.id)
          : QuizData.allQuestions
              .where((q) => q.categoryId == widget.category.id)
              .map((q) => q.id);

      widget.stats.markQuestionsSeen(
        playedIds: _records
            .map((r) => r.question.id)
            .where((id) => !id.startsWith('gen_')),
        allCategoryQuestionIds: categoryPoolIds,
      );
    }

    final isNewHigh = widget.stats.recordGame(
      categoryId: widget.category.id,
      score: _score,
      coinsEarned: _coinsEarned,
      maxStreak: _maxStreak,
    );

    final result = QuizResult(
      category: widget.category,
      difficulty: widget.difficulty,
      score: _score,
      correctCount: _correctCount,
      totalQuestions: _records.length,
      maxStreak: _maxStreak,
      coinsEarned: _coinsEarned,
      isNewHighScore: isNewHigh,
      records: List<AnsweredRecord>.unmodifiable(_records),
    );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: ResultScreen(
            result: result,
            stats: widget.stats,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    _timer?.cancel();
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppTheme.creamWhite,
        title: const Text(
          'ગેમ છોડવી છે?',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: AppTheme.textDark,
          ),
        ),
        content: const Text(
          'જો તમે અત્યારે બહાર નીકળશો, તો આ રાઉન્ડનો સ્કોર સેવ થશે નહીં.',
          style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'રમતા રહો',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.coralRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'બહાર નીકળો',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (shouldExit == true && mounted) {
      Navigator.of(context).pop();
    } else if (mounted && !_answered) {
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: AnimatedBackground(
          child: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 10,
                  left: 16,
                  child: BouncyButton(
                    playFeedback: widget.stats.soundEnabled,
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.22),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.35)),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        color: AppTheme.sunnyYellow,
                        strokeWidth: 5,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '🌐 ${widget.stats.targetLanguage.nativeName} માં પ્રશ્નો લાવી રહ્યા છીએ...',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'કૃપા કરીને થોડી સેકન્ડ રાહ જુઓ',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final progress = _maxTime > 0 ? (_timeLeft / _maxTime).clamp(0.0, 1.0) : 0.0;
    final Color timerColor = _timeLeft <= 5
        ? AppTheme.coralRed
        : _timeLeft <= 10
            ? AppTheme.sunnyYellow
            : AppTheme.mintGreen;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        body: AnimatedBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopHud(),
                  const SizedBox(height: 12),
                  _buildTimerBar(progress, timerColor),
                  if (_statusNotice != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.32),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _statusNotice!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.sunnyYellow,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        transitionBuilder: (child, animation) => SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.08, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: FadeTransition(opacity: animation, child: child),
                        ),
                        child: Column(
                          key: ValueKey(_currentQuestion.id),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildQuestionCard(),
                            const SizedBox(height: 14),
                            ...List.generate(4, _buildOptionButton),
                            if (_answered) ...[
                              const SizedBox(height: 10),
                              _buildExplanationBanner(),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildBottomArea(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHud() {
    return Row(
      children: [
        BouncyButton(
          playFeedback: widget.stats.soundEnabled,
          onTap: _confirmExit,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_rounded,
                color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'પ્રશ્ન ${_currentIndex + 1}/${_questions.length}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        const Spacer(),
        Row(
          children: List.generate(_maxLives, (i) {
            final alive = i < _lives;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: AnimatedScale(
                scale: alive ? 1.0 : 0.78,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  alive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: alive ? const Color(0xFFFF3B6B) : Colors.white54,
                  size: 24,
                ),
              ),
            );
          }),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            gradient: AppTheme.goldGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.star_rounded, color: AppTheme.textDark, size: 17),
              const SizedBox(width: 4),
              Text(
                '$_score',
                style: const TextStyle(
                  color: AppTheme.textDark,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimerBar(double progress, Color color) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 14,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.24),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  color: color,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 48,
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: _timeLeft <= 5 ? AppTheme.coralRed : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            '${_timeLeft}s',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: _timeLeft <= 5 ? Colors.white : AppTheme.textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard() {
    final questionCat = QuizData.getCategoryById(_currentQuestion.categoryId);

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final offset = sin(_shakeController.value * pi * 6) *
            (1 - _shakeController.value) *
            10;
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        decoration: BoxDecoration(
          color: AppTheme.creamWhite,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.22),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: questionCat.color.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(questionCat.icon, size: 16, color: questionCat.color),
                      const SizedBox(width: 6),
                      Text(
                        questionCat.title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: questionCat.color,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_streak >= 2)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.warmOrange.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          size: 16,
                          color: AppTheme.warmOrange,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '$_streak સ્ટ્રીક!',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.warmOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _currentQuestion.question,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  AppStrings get _s => AppStrings.of(widget.stats.targetLanguage.code);

  Widget _buildOptionButton(int index) {
    final isHidden = _hiddenOptions.contains(index);
    final isCorrect = index == _currentQuestion.correctIndex;
    final isSelected = _selectedOption == index;

    Color bgColor = Colors.white;
    Color borderColor = Colors.white;
    Color badgeColor = widget.category.color;
    Color textColor = AppTheme.textDark;
    IconData? trailingIcon;

    if (_answered) {
      if (isCorrect) {
        bgColor = const Color(0xFFDCFCE7);
        borderColor = AppTheme.mintGreen;
        badgeColor = AppTheme.mintGreen;
        textColor = const Color(0xFF14532D);
        trailingIcon = Icons.check_circle_rounded;
      } else if (isSelected) {
        bgColor = const Color(0xFFFEE2E2);
        borderColor = AppTheme.coralRed;
        badgeColor = AppTheme.coralRed;
        textColor = const Color(0xFF7F1D1D);
        trailingIcon = Icons.cancel_rounded;
      } else {
        bgColor = Colors.white.withOpacity(0.65);
        borderColor = Colors.white.withOpacity(0.5);
        badgeColor = Colors.grey.shade400;
        textColor = AppTheme.textMuted;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: AnimatedOpacity(
        opacity: isHidden ? 0.22 : 1.0,
        duration: const Duration(milliseconds: 250),
        child: IgnorePointer(
          ignoring: isHidden || _answered,
          child: BouncyButton(
            playFeedback: false,
            onTap: () => _selectOption(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _s.optLetters[index],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      _currentQuestion.options[index],
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (trailingIcon != null)
                    Icon(
                      trailingIcon,
                      color: isCorrect ? AppTheme.darkGreen : AppTheme.darkRed,
                      size: 26,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExplanationBanner() {
    final bool isRight = _selectedOption == _currentQuestion.correctIndex;
    final String heading = _timedOut
        ? _s.timeoutHead
        : isRight
            ? '+${_lastPointsGain ?? 0} 🎉'
            : _s.wrongHead;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isRight
            ? const Color(0xFF14532D).withOpacity(0.92)
            : const Color(0xFF7F1D1D).withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRight ? AppTheme.mintGreen : AppTheme.coralRed,
          width: 2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isRight ? Icons.tips_and_updates_rounded : Icons.info_rounded,
            color: AppTheme.sunnyYellow,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentQuestion.explanation,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.94),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomArea() {
    if (_answered) {
      final bool isLast =
          _lives <= 0 || _currentIndex >= _questions.length - 1;
      return BouncyButton(
        playFeedback: widget.stats.soundEnabled,
        onTap: _advanceQuestion,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            gradient: AppTheme.goldGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.24),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isLast ? _s.seeResult : _s.nextQ,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isLast ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded,
                color: AppTheme.textDark,
                size: 24,
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildLifelinePill(
            icon: Icons.filter_2_rounded,
            label: '50 : 50',
            used: _usedFiftyFifty,
            onTap: _useFiftyFifty,
            color: const Color(0xFF0EA5E9),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildLifelinePill(
            icon: Icons.more_time_rounded,
            label: _s.extraTime,
            used: _usedExtraTime,
            onTap: _useExtraTime,
            color: const Color(0xFF10B981),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildLifelinePill(
            icon: Icons.skip_next_rounded,
            label: _s.skip,
            used: _usedSkip,
            onTap: _useSkip,
            color: const Color(0xFFFF8C42),
          ),
        ),
      ],
    );
  }

  Widget _buildLifelinePill({
    required IconData icon,
    required String label,
    required bool used,
    required VoidCallback onTap,
    required Color color,
  }) {
    return IgnorePointer(
      ignoring: used,
      child: Opacity(
        opacity: used ? 0.42 : 1.0,
        child: BouncyButton(
          playFeedback: false,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.16),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                    decoration: used ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
