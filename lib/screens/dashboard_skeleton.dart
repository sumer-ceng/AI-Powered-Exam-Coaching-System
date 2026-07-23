import 'package:flutter/material.dart';
import '../widgets/skeleton.dart';
import '../theme/app_theme.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          _buildHeader(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildQuickStats(),
                  const SizedBox(height: AppTheme.spacingLg),
                  _buildDailyProgress(),
                  const SizedBox(height: AppTheme.spacingLg),
                  _buildTodayProgram(),
                  const SizedBox(height: AppTheme.spacingLg),
                  _buildAISuggestions(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 250,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.primaryDark,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Greeting & Icon
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            SkeletonCircle(size: 16),
                            SizedBox(width: 6),
                            SkeletonRect(width: 80, height: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Welcome Text
                  const SkeletonRect(width: 200, height: 32),
                  const SizedBox(height: 8),
                  const SkeletonRect(width: 250, height: 16),
                  const SizedBox(height: 16),
                  // Stats Chips
                  Row(
                    children: [
                      _buildGlassStatChipSkeleton(),
                      const SizedBox(width: 12),
                      _buildGlassStatChipSkeleton(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassStatChipSkeleton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: AppTheme.glassDecoration(borderRadius: 16),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SkeletonCircle(size: 20),
          SizedBox(width: 8),
          SkeletonRect(width: 30, height: 24),
          SizedBox(width: 4),
          SkeletonRect(width: 40, height: 12),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonRect(width: 100, height: 24),
        const SizedBox(height: AppTheme.spacingMd),
        Row(
          children: [
            Expanded(child: _buildQuickStatCardSkeleton()),
            const SizedBox(width: 12),
            Expanded(child: _buildQuickStatCardSkeleton()),
            const SizedBox(width: 12),
            Expanded(child: _buildQuickStatCardSkeleton()),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickStatCardSkeleton() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.softShadow,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonCircle(size: 22),
          SizedBox(height: 10),
          SkeletonRect(width: 60, height: 24),
          SizedBox(height: 4),
          SkeletonRect(width: 40, height: 12),
        ],
      ),
    );
  }

  Widget _buildDailyProgress() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: AppTheme.cardDecoration(
        borderRadius: AppTheme.radiusXl,
        shadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonRect(width: 120, height: 24),
                  SizedBox(height: 4),
                  SkeletonRect(width: 150, height: 14),
                ],
              ),
              SkeletonCircle(size: 70),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          const SkeletonRect(width: double.infinity, height: 8),
        ],
      ),
    );
  }

  Widget _buildTodayProgram() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SkeletonRect(width: 150, height: 24),
            SkeletonRect(width: 80, height: 24),
          ],
        ),
        const SizedBox(height: AppTheme.spacingMd),
        _buildSessionCardSkeleton(),
        const SizedBox(height: 12),
        _buildSessionCardSkeleton(),
      ],
    );
  }

  Widget _buildSessionCardSkeleton() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.softShadow,
      ),
      child: const Row(
        children: [
          SkeletonRect(width: 52, height: 52, radius: AppTheme.radiusSm),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonRect(width: 120, height: 18),
                SizedBox(height: 4),
                SkeletonRect(width: 180, height: 14),
                SizedBox(height: 8),
                Row(
                  children: [
                    SkeletonRect(width: 60, height: 16, radius: 12),
                    SizedBox(width: 8),
                    SkeletonRect(width: 60, height: 16, radius: 12),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          SkeletonRect(width: 70, height: 32, radius: AppTheme.radiusSm),
        ],
      ),
    );
  }

  Widget _buildAISuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            SkeletonRect(width: 36, height: 36, radius: 10),
            SizedBox(width: 12),
            SkeletonRect(width: 120, height: 24),
          ],
        ),
        const SizedBox(height: AppTheme.spacingMd),
        _buildSuggestionCardSkeleton(),
        const SizedBox(height: 12),
        _buildSuggestionCardSkeleton(),
      ],
    );
  }

  Widget _buildSuggestionCardSkeleton() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: AppTheme.cardDecoration(borderRadius: AppTheme.radiusMd),
      child: const Row(
        children: [
          SkeletonCircle(size: 40),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonRect(width: 140, height: 18),
                SizedBox(height: 4),
                SkeletonRect(width: 200, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
