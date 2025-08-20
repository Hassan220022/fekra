# Common Widgets

## Purpose
The common widgets module provides reusable UI components that are shared across multiple features and screens throughout the application. These components implement consistent design patterns, loading states, and user feedback mechanisms.

## Component Architecture

### Core Components
- **ExpandableSection**: Animated collapsible content container with header and expandable body
- **LoadingOverlay**: Overlay component that shows loading states over existing content
- **EmptyStateWidget**: Display component for empty data states (currently minimal implementation)
- **ErrorMessage**: Error display component (currently minimal implementation)
- **LoadingWidget**: General loading indicator component (currently minimal implementation)

### Animation System
```
ExpandableSection
├── AnimationController (expansion/collapse)
├── CurvedAnimation (smooth transitions)
├── SizeTransition (height animation)
└── AnimatedRotation (chevron rotation)
```

## Reusability

### High Reusability Components
- **ExpandableSection**: Used throughout app for collapsible content (PRDs, implementation guides, settings)
- **LoadingOverlay**: Universal loading state overlay for any screen or component
- **Empty/Error States**: Consistent user feedback across all data-driven components

### Configuration Options
- **ExpandableSection**: Title, subtitle, icon, initial state, change callbacks
- **LoadingOverlay**: Loading text, overlay color, custom loading indicators
- **Flexible Theming**: All components respect app-wide color and typography themes

## Dependencies

### External Dependencies
- Flutter animation system (AnimationController, Tween, CurvedAnimation)
- SingleTickerProviderStateMixin for animation lifecycle management

### Internal Dependencies
- `AppColors` for consistent color theming
- `AppConstants` for spacing, border radius, and layout constants
- Material Design components and theming system

## UI Patterns

### Visual Design
- **Consistent Borders**: Rounded corners using AppConstants.borderRadius
- **Elevation and Shadows**: Subtle shadows and borders for depth
- **Color Consistency**: AppColors.surface, AppColors.border, AppColors.primary
- **Typography Hierarchy**: Theme-based text styles with consistent weight and sizing

### Interaction Patterns
- **Smooth Animations**: 300ms duration with easeInOut curves for natural feel
- **Visual Feedback**: Hover states, pressed states, and transition animations
- **Accessibility**: Proper semantic labels and keyboard navigation support
- **Loading States**: Non-blocking overlays with optional text descriptions

## State Management

### ExpandableSection State Management
- **Animation State**: AnimationController with forward/reverse transitions
- **Expansion State**: Boolean tracking of collapsed/expanded status
- **User Interaction**: Tap handling with state change callbacks
- **Lifecycle Management**: Proper animation controller disposal

### LoadingOverlay State Management
- **Loading State**: Boolean visibility control
- **Content State**: Underlying content always rendered
- **Overlay State**: Modal overlay with custom styling options
- **Stack Management**: Proper layering of content and loading states

## Composition

### ExpandableSection Usage Pattern
```dart
ExpandableSection(
  title: "Section Title",
  subtitle: "Optional description",
  icon: Icons.description,
  isExpanded: false,
  onExpansionChanged: (expanded) => handleExpansion(expanded),
  child: ContentWidget(), // Any widget content
)
```

### LoadingOverlay Usage Pattern
```dart
LoadingOverlay(
  isLoading: isProcessing,
  loadingText: "Processing...",
  child: MainContent(), // Existing screen content
)
```

### Cross-Component Integration
- **Nested Usage**: ExpandableSection can contain other common widgets
- **Theme Integration**: All components automatically inherit app theme
- **Responsive Design**: Components adapt to different screen sizes
- **State Coordination**: Loading overlays work with any stateful content

### Animation Coordination
```dart
ExpandableSection Animation Flow:
1. User taps header
2. AnimationController.forward() or reverse()
3. SizeTransition animates height
4. AnimatedRotation rotates chevron
5. onExpansionChanged callback fired
6. State synchronized with parent
```

### Usage Examples

#### In Content Display
```dart
// PRD sections, implementation guides
ExpandableSection(
  title: "Technical Architecture",
  subtitle: "3 components, 5 technologies",
  icon: Icons.architecture,
  child: ArchitectureDisplay(),
)
```

#### In Loading Scenarios
```dart
// API calls, data processing
LoadingOverlay(
  isLoading: isGenerating,
  loadingText: "Generating content...",
  child: ContentDisplay(),
)
```

### Design Philosophy
The common widgets module embodies the principle of "write once, use everywhere." Each component is designed to be maximally reusable while maintaining visual consistency. The animation system provides smooth, natural interactions that enhance user experience without being distracting. The loading patterns ensure users always understand the application state, while the expandable sections help organize complex information hierarchically.