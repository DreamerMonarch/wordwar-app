import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

class StatsSheet extends StatefulWidget {
  final Map<String, dynamic> stats;

  const StatsSheet({
    super.key,
    required this.stats,
  });

  static Future<void> show(
      BuildContext context,
      Map<String, dynamic> stats,
      ) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StatsSheet(
        stats: stats,
      ),
    );
  }

  @override
  State<StatsSheet> createState() =>
      _StatsSheetState();
}

class _StatsSheetState extends State<StatsSheet>
    with SingleTickerProviderStateMixin {

  late final AnimationController controller;

  late final Animation<double> fade;

  late final Animation<Offset> slide;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 450,
      ),
    );

    fade = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOut,
    );

    slide = Tween<Offset>(
      begin: const Offset(0, .25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ),
    );

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom =
        MediaQuery
            .of(context)
            .padding
            .bottom;

    return FadeTransition(

      opacity: fade,

      child: SlideTransition(

        position: slide,

        child: ClipRRect(

          borderRadius:
          const BorderRadius.vertical(
            top: Radius.circular(34),
          ),

          child: BackdropFilter(

            filter: ImageFilter.blur(
              sigmaX: 18,
              sigmaY: 18,
            ),

            child: Container(

              padding: EdgeInsets.fromLTRB(
                24,
                22,
                24,
                bottom + 20,
              ),

              decoration: BoxDecoration(

                borderRadius:
                const BorderRadius.vertical(
                  top: Radius.circular(34),
                ),

                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [

                    Colors.white.withValues(
                      alpha: .05,
                    ),

                    AppTheme.surface.withValues(
                      alpha: .96,
                    ),

                    AppTheme.surfaceLight.withValues(
                      alpha: .98,
                    ),
                  ],
                ),

                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: .08,
                  ),
                ),
              ),

              child: SingleChildScrollView(

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.stretch,

                  children: [

                    Center(
                      child: Container(
                        width: 54,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppTheme.border,
                          borderRadius:
                          BorderRadius.circular(
                            50,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    _buildHeader(),

                    const SizedBox(height: 32),

                    Center(
                      child: _buildProgress(),
                    ),

                    const SizedBox(height: 34),

                    _buildGrid(),

                    const SizedBox(height: 28),

                    _buildRankCard(),

                    const SizedBox(height: 24),
                    _buildCloseButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

//==================================================
// HEADER
//==================================================
//==================================================
// HEADER
//==================================================

  Widget _buildHeader() {
    return Column(
      children: [

        Container(
          width: 84,
          height: 84,

          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppTheme.green.withValues(alpha: .28),
                Colors.transparent,
              ],
            ),
            boxShadow: [
              AppTheme.glowShadow(
                AppTheme.green,
                blur: 26,
              ),
            ],
          ),

          child: const Icon(
            Icons.bar_chart_rounded,
            color: AppTheme.green,
            size: 42,
          ),
        ),

        const SizedBox(height: 18),

        Text(
          "STATISTICS",
          style: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          "Track your WordWar journey",
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

//==================================================
// WIN RATE
//==================================================

  Widget _buildProgress() {
    final winRate =
    (widget.stats["winRate"] ?? 0)
        .toDouble();

    return SizedBox(
      width: 150,
      height: 150,

      child: Stack(
        alignment: Alignment.center,

        children: [

          SizedBox(
            width: 150,
            height: 150,

            child: CircularProgressIndicator(
              value: winRate / 100,
              strokeWidth: 10,
              backgroundColor:
              AppTheme.border,
              valueColor:
              const AlwaysStoppedAnimation(
                AppTheme.green,
              ),
            ),
          ),

          Column(
            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              Text(
                "${winRate.toInt()}%",
                style: GoogleFonts.inter(
                  fontSize: 36,
                  fontWeight:
                  FontWeight.w900,
                  color: Colors.white,
                ),
              ),

              Text(
                "WIN RATE",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w700,
                  letterSpacing: 1,
                  color:
                  AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

//==================================================
// GRID
//==================================================

  Widget _buildGrid() {
    return GridView.count(

      padding: EdgeInsets.zero,

      shrinkWrap: true,

      physics:
      const NeverScrollableScrollPhysics(),

      crossAxisCount: 2,

      crossAxisSpacing: 16,

      mainAxisSpacing: 16,

      childAspectRatio: 1.15,

      children: [

        _statCard(
          Icons.sports_esports_rounded,
          "${widget.stats["played"]}",
          "Games",
        ),

        _statCard(
          Icons.check_circle_rounded,
          "${widget.stats["won"]}",
          "Wins",
        ),

        _statCard(
          Icons.local_fire_department,
          "${widget.stats["currentStreak"]}",
          "Streak",
        ),

        _statCard(
          Icons.workspace_premium_rounded,
          "${widget.stats["bestStreak"]}",
          "Best",
        ),

        _statCard(
          Icons.speed_rounded,
          "${widget.stats["averageGuesses"]}",
          "Average",
        ),

        _statCard(
          Icons.flash_on_rounded,
          "${widget.stats["fastestWin"]}",
          "Fastest",
        ),
      ],
    );
  }

//==================================================
// STAT CARD
//==================================================

  Widget _statCard(IconData icon,
      String value,
      String title,) {
    return Container(

      decoration: BoxDecoration(

        color: AppTheme.surfaceLight,

        borderRadius:
        BorderRadius.circular(22),

        border: Border.all(
          color: AppTheme.border,
        ),

        boxShadow: [

          BoxShadow(
            color: Colors.black.withValues(
              alpha: .18,
            ),
            blurRadius: 12,
          ),
        ],
      ),

      child: Column(

        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [

          Icon(
            icon,
            color: AppTheme.green,
            size: 26,
          ),

          const SizedBox(height: 14),

          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight:
              FontWeight.w900,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight:
              FontWeight.w700,
              color:
              AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

//==================================================
// PART 3 STARTS HERE
//==================================================
//==================================================
// RANK CARD
//==================================================

  Widget _buildRankCard() {
    final bestStreak =
        widget.stats["bestStreak"] ?? 0;

    String rank;
    double progress;

    if (bestStreak >= 50) {
      rank = "💎 Word Master";
      progress = 1;
    } else if (bestStreak >= 35) {
      rank = "👑 Champion";
      progress = bestStreak / 50;
    } else if (bestStreak >= 20) {
      rank = "🛡 Veteran";
      progress = bestStreak / 35;
    } else if (bestStreak >= 10) {
      rank = "⚔ Word Hunter";
      progress = bestStreak / 20;
    } else if (bestStreak >= 5) {
      rank = "🪖 Recruit";
      progress = bestStreak / 10;
    } else {
      rank = "🌱 Rookie";
      progress = bestStreak / 5;
    }

    progress = progress.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: AppTheme.buttonGradient,
        borderRadius: BorderRadius.circular(24),

        boxShadow: [
          AppTheme.glowShadow(
            AppTheme.green,
            blur: 24,
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Row(
            children: [

              const Icon(
                Icons.workspace_premium_rounded,
                color: Colors.white,
                size: 34,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(
                      "CURRENT RANK",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      rank,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          ClipRRect(
            borderRadius:
            BorderRadius.circular(50),

            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor:
              Colors.white24,
              valueColor:
              const AlwaysStoppedAnimation(
                Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Keep playing to unlock higher ranks.",
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

//==================================================
// CLOSE BUTTON
//==================================================

  Widget _buildCloseButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,

      child: OutlinedButton.icon(

        onPressed: () {
          Navigator.pop(context);
        },

        icon: const Icon(
          Icons.close_rounded,
        ),

        label: const Text(
          "CLOSE",
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),

        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white70,
          side: BorderSide(
            color: AppTheme.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}