import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_spacing.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/primary_button.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final String userName;

  const HomeScreen({
    super.key,
    required this.onNavigate,
    this.userName = 'User',
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _dailyTips = [
    'Always use sunscreen after using Vitamin C in your routine.',
    'Apply moisturizer to slightly damp skin to help lock in hydration.',
    'Avoid mixing strong exfoliating acids with retinol in the same night routine.',
    'Patch test new skincare products on your inner arm before full use.',
    'Double cleanse at night if you wear heavy sunscreen or makeup.',
    'Be patient and give active ingredients a few weeks to show results.',
  ];

  int _tipIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadNextTip();
  }

  Future<void> _loadNextTip() async {
    final prefs = await SharedPreferences.getInstance();
    final lastIndex = prefs.getInt('last_daily_tip_index') ?? -1;
    final nextIndex = (lastIndex + 1) % _dailyTips.length;
    await prefs.setInt('last_daily_tip_index', nextIndex);
    if (!mounted) return;
    setState(() {
      _tipIndex = nextIndex;
    });
  }

  Future<void> _handleLogout(BuildContext context) async {
    await context.read<AuthProvider>().signOut();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.userProfile;
    final displayName = (profile != null && profile.name.isNotEmpty)
        ? profile.name
        : widget.userName;
    final skinType = profile?.skinType ?? 'Not set';
    final concernsText = (profile != null && profile.concerns.isNotEmpty)
        ? profile.concerns.join(', ')
        : 'None selected';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Good Morning, $displayName!',
                            style: AppTextStyles.subtitle.copyWith(
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Log out',
                          onPressed: () => _handleLogout(context),
                          icon: const Icon(
                            Icons.logout,
                            color: AppColors.primaryDark,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Text(
                          'Skin: $skinType',
                          style: AppTextStyles.cardTitle.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Text(
                          'Concerns: $concernsText',
                          style: AppTextStyles.cardTitle.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _TodayRoutineCard(
                uid: auth.uid,
                onNavigate: widget.onNavigate,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Quick Actions',
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.edit_note_rounded,
                      label: 'Log Diary',
                      onTap: () => widget.onNavigate(3),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.search_rounded,
                      label: 'Find Product',
                      onTap: () => widget.onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.person_outline_rounded,
                      label: 'Profile',
                      isHighlighted: true,
                      onTap: () async {
                        await Navigator.pushNamed(context, '/skin-profile');
                        if (context.mounted) {
                          context.read<AuthProvider>().refreshProfile();
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Skincare Tip:',
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _dailyTips[_tipIndex],
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      label: 'See suggestions',
                      onPressed: () => widget.onNavigate(1),
                      fullWidth: false,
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
}

class _TodayRoutineCard extends StatelessWidget {
  final String? uid;
  final ValueChanged<int> onNavigate;

  const _TodayRoutineCard({
    required this.uid,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "TODAY'S ROUTINE:",
            style: AppTextStyles.sectionTitle.copyWith(
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (uid == null)
            const Text('No user session found.', style: AppTextStyles.italicGray)
          else
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('routine')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return const Text(
                    'Failed to load routine. Please try again later.',
                    style: TextStyle(color: Colors.redAccent),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'No routine steps yet. Tap to build your routine.',
                          style: AppTextStyles.italicGray,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _ArrowActionButton(onTap: () => onNavigate(2)),
                    ],
                  );
                }

                final total = docs.length;
                final completed = docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  return data['isCompleted'] == true;
                }).length;

                final nextDoc = docs.cast<QueryDocumentSnapshot?>().firstWhere(
                      (d) => (d!.data() as Map<String, dynamic>)['isCompleted'] != true,
                  orElse: () => null,
                );
                final nextName = nextDoc != null
                    ? ((nextDoc.data() as Map<String, dynamic>)['name'] ?? 'Next step')
                    : 'All steps completed!';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.wb_sunny_outlined,
                          size: 20,
                          color: AppColors.textDark,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        const Text(
                          'Daily Routine:',
                          style: AppTextStyles.cardTitle,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            '$completed/$total steps done',
                            style: AppTextStyles.italicGray,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            nextDoc != null ? 'Next: $nextName' : '$nextName',
                            style: AppTextStyles.italicGray,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _ArrowActionButton(onTap: () => onNavigate(2)),
                      ],
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ArrowActionButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ArrowActionButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: const Icon(
          Icons.arrow_forward,
          color: AppColors.white,
          size: 18,
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isHighlighted;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
            border: Border.all(
              color: isHighlighted ? AppColors.primary : AppColors.border,
              width: isHighlighted ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? AppColors.primary
                      : AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: isHighlighted
                      ? AppColors.white
                      : AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.cardTitle.copyWith(
                  color: isHighlighted
                      ? AppColors.primaryDark
                      : AppColors.textDark,
                  fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
