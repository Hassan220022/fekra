import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';

class GenerationOptionsPanel extends StatelessWidget {
  final String targetPlatform;
  final List<String> preferredTechnologies;
  final Function(String) onTargetPlatformChanged;
  final Function(List<String>) onPreferredTechnologiesChanged;

  const GenerationOptionsPanel({
    super.key,
    required this.targetPlatform,
    required this.preferredTechnologies,
    required this.onTargetPlatformChanged,
    required this.onPreferredTechnologiesChanged,
  });

  static const List<String> _availablePlatforms = [
    'web',
    'mobile',
    'desktop',
    'api',
    'fullstack',
  ];

  static const List<String> _availableTechnologies = [
    'React',
    'Vue.js',
    'Angular',
    'Flutter',
    'React Native',
    'Node.js',
    'Python',
    'Django',
    'FastAPI',
    'Express.js',
    'PostgreSQL',
    'MongoDB',
    'Firebase',
    'AWS',
    'Docker',
    'Kubernetes',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Generation Options',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // Target Platform Selection
          Text(
            'Target Platform',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          
          const SizedBox(height: AppConstants.smallPadding),
          
          Wrap(
            spacing: AppConstants.smallPadding,
            runSpacing: AppConstants.smallPadding,
            children: _availablePlatforms.map((platform) {
              final isSelected = targetPlatform == platform;
              
              return FilterChip(
                label: Text(
                  platform.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    onTargetPlatformChanged(platform);
                  }
                },
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.primary,
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // Preferred Technologies Selection
          Text(
            'Preferred Technologies (Optional)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          
          const SizedBox(height: AppConstants.smallPadding),
          
          Text(
            'Select technologies you\'d like to use in the implementation:',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: AppConstants.smallPadding),
          
          Wrap(
            spacing: AppConstants.smallPadding,
            runSpacing: AppConstants.smallPadding,
            children: _availableTechnologies.map((tech) {
              final isSelected = preferredTechnologies.contains(tech);
              
              return FilterChip(
                label: Text(
                  tech,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontSize: 12,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  final updatedTechnologies = List<String>.from(preferredTechnologies);
                  
                  if (selected) {
                    updatedTechnologies.add(tech);
                  } else {
                    updatedTechnologies.remove(tech);
                  }
                  
                  onPreferredTechnologiesChanged(updatedTechnologies);
                },
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.secondary,
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: isSelected ? AppColors.secondary : AppColors.border,
                ),
              );
            }).toList(),
          ),
          
          if (preferredTechnologies.isNotEmpty) ...[
            const SizedBox(height: AppConstants.smallPadding),
            
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppConstants.smallPadding),
                Expanded(
                  child: Text(
                    '${preferredTechnologies.length} technologies selected',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onPreferredTechnologiesChanged([]),
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}