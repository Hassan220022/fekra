import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ideas_provider.dart';
import '../../models/idea.dart';
import '../../utils/logger.dart';
import '../recording/recording_screen.dart';
import '../ideas/ideas_list_screen.dart';
import '../ideas/idea_detail_screen.dart';
import '../categories/categories_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;
  late Animation<double> _fabRotationAnimation;

  @override
  void initState() {
    super.initState();
    AppLogger.info('HomeScreen initialized for user: ${context.read<AuthProvider>().user?.email}');

    // Initialize FAB animations
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _fabScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    ));

    _fabRotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.primary.withValues(alpha: 0.02),
              AppColors.background,
            ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: _buildBody(),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBody() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          ),
        );
      },
      child: _getCurrentTab(),
    );
  }

  Widget _getCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return const IdeasListScreen(key: ValueKey('ideas'));
      case 1:
        return const CategoriesScreen(key: ValueKey('categories'));
      case 2:
        return _buildProfileTab();
      default:
        return const IdeasListScreen(key: ValueKey('ideas'));
    }
  }


  Widget _buildProfileTab() {
    return const ProfileScreen();
  }



  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            notchMargin: 16.0,
            height: 85,
            color: Colors.white.withValues(alpha: 0.95),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _buildNavItem(
                    icon: Icons.lightbulb_outline_rounded,
                    selectedIcon: Icons.lightbulb_rounded,
                    label: 'Ideas',
                    index: 0,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    icon: Icons.category_outlined,
                    selectedIcon: Icons.category_rounded,
                    label: 'Categories',
                    index: 1,
                  ),
                ),
                const SizedBox(width: 80), // Space for larger FAB
                Expanded(
                  child: _buildNavItem(
                    icon: Icons.person_outline_rounded,
                    selectedIcon: Icons.person_rounded,
                    label: 'Profile',
                    index: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        if (_currentIndex != index) {
          HapticFeedback.selectionClick();
          setState(() {
            _currentIndex = index;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 12.0,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15),
                    AppColors.primary.withValues(alpha: 0.05),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  width: 1,
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    isSelected ? selectedIcon : icon,
                    key: ValueKey(isSelected),
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    size: 26,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 13,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.3,
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return AnimatedBuilder(
      animation: _fabAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _fabScaleAnimation.value,
          child: Transform.rotate(
            angle: _fabRotationAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FloatingActionButton.large(
                onPressed: _onFabPressed,
                heroTag: "record_fab",
                tooltip: 'Record new idea',
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulse effect
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Main icon
                      const Icon(
                        Icons.mic_rounded,
                        size: 32,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _onFabPressed() {
    // Add haptic feedback
    HapticFeedback.lightImpact();

    // Animate button press
    _fabAnimationController.forward().then((_) {
      _fabAnimationController.reverse();
    });

    // Navigate to recording
    _navigateToRecording();
  }

  void _navigateToRecording() async {
    try {
      final result = await Navigator.of(context).push<dynamic>(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const RecordingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );

      if (result != null && result is Map<String, dynamic>) {
        AppLogger.info('Recording completed: $result');

        // If an idea was created, handle it
        if (result.containsKey('idea')) {
          final idea = result['idea'] as Idea;

          try {
            // Add the idea to the provider with proper error handling
            final ideasProvider = context.read<IdeasProvider>();
            await ideasProvider.addIdea(idea);

            // Check if there was an error in the provider
            if (mounted) {
              if (ideasProvider.error != null) {
                // Show error message from provider
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ideasProvider.error!),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                    action: SnackBarAction(
                      label: 'Try Again',
                      textColor: Colors.white,
                      onPressed: () => _navigateToRecording(),
                    ),
                  ),
                );
                return;
              }
            }

            // Success - switch to ideas tab if not already there
            if (_currentIndex != 0) {
              setState(() {
                _currentIndex = 0;
              });
            }

            // Show success feedback with navigation to detail
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Idea recorded successfully!'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  action: SnackBarAction(
                    label: 'View',
                    textColor: Colors.white,
                    onPressed: () => _navigateToIdeaDetail(idea),
                  ),
                ),
              );
            }
          } catch (e, stackTrace) {
            AppLogger.error('Failed to save idea', e, stackTrace);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Failed to save idea. Please try again.'),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  action: SnackBarAction(
                    label: 'Try Again',
                    textColor: Colors.white,
                    onPressed: () => _navigateToRecording(),
                  ),
                ),
              );
            }
          }
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to navigate to recording', e, stackTrace);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to open recording screen'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }



  void _navigateToIdeaDetail(Idea idea) async {
    try {
      final result = await Navigator.of(context).push<dynamic>(
        MaterialPageRoute(
          builder: (context) => IdeaDetailScreen(idea: idea),
        ),
      );

      if (result != null && mounted) {
        if (result is Idea) {
          // Updated idea
          context.read<IdeasProvider>().updateIdea(result);
        } else if (result is Map<String, dynamic>) {
          final action = result['action'] as String?;
          
          if (action == 'delete') {
            final ideaId = result['ideaId'] as String?;
            if (ideaId != null) {
              await context.read<IdeasProvider>().deleteIdea(ideaId);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Idea deleted successfully!'),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          } else if (action == 'duplicate') {
            final duplicatedIdea = result['idea'] as Idea?;
            if (duplicatedIdea != null) {
              await context.read<IdeasProvider>().addIdea(duplicatedIdea);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Idea duplicated successfully!'),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          }
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to navigate to idea detail', e, stackTrace);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to open idea details'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}