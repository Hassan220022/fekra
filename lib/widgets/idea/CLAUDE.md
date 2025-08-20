# Idea Widgets

## Purpose
The idea widgets module provides specialized display components for presenting structured idea documentation, including Product Requirements Documents (PRDs) and Implementation Guides, with rich formatting, expandable sections, and comprehensive information architecture.

## Component Architecture

### Core Components
- **PRDDisplay**: Comprehensive Product Requirements Document viewer with organized sections
- **ImplementationGuideDisplay**: Technical implementation guide viewer with architecture details, roadmaps, and milestones

### Content Organization
```
PRDDisplay Structure:
├── Objectives Section
├── Problem Statement Section  
├── Target Audience Section
├── Key Features (bullet points)
├── User Stories (expandable cards)
├── Functional Requirements (expandable cards)
├── Success Metrics (bullet points)
└── Technical Considerations (expandable cards)

ImplementationGuideDisplay Structure:
├── Overview Section
├── Technical Architecture (expandable)
│   ├── Architecture Overview
│   ├── Components Grid
│   └── Technologies List
├── Recommended Technologies
│   ├── Frameworks Section
│   └── Libraries Section
├── Development Roadmap (expandable)
├── Milestones (expandable cards)
├── Best Practices (expandable cards)
└── Testing Strategy (tags)
```

## Reusability

### High Reusability Components
- **Section Builders**: Reusable `_buildSection()` methods for consistent formatting
- **Technology Tags**: Reusable technology display components with color coding
- **Status Indicators**: Milestone status icons and colors based on completion state
- **Card Layouts**: Consistent card design patterns for different content types

### Flexible Content Display
- **Dynamic Sections**: Only display sections with available content
- **Expandable Content**: Complex sections use ExpandableSection for progressive disclosure
- **Priority-Based Styling**: Different colors and styling based on priority levels
- **Status-Based Indicators**: Visual feedback based on completion and progress states

## Dependencies

### External Dependencies
- Flutter material design components
- Expandable section animations

### Internal Dependencies
- `PRD` and `ImplementationGuide` models for structured data
- `ExpandableSection` widget for collapsible content organization
- `SharedEnums` for priority levels and milestone status
- `AppColors` and `AppConstants` for consistent theming

## UI Patterns

### Visual Design
- **Hierarchical Information**: Clear section headers with consistent typography
- **Color-Coded Elements**: Priority levels, status indicators, and category tags
- **Progressive Disclosure**: Expandable sections for detailed information
- **Consistent Spacing**: AppConstants spacing for visual rhythm

### Content Presentation
- **Bullet Point Lists**: Visual bullet points with primary color indicators
- **Card-based Details**: Individual cards for user stories, requirements, and milestones
- **Tag Systems**: Technology and strategy tags with color-coded backgrounds
- **Status Visualization**: Icons and colors representing completion states

## State Management

### PRDDisplay State Management
- **Static Content**: Read-only display of PRD data structure
- **Expansion State**: Managed by child ExpandableSection components
- **Priority Visualization**: Dynamic color assignment based on priority enums
- **Conditional Rendering**: Sections only display when data is available

### ImplementationGuideDisplay State Management
- **Complex Data Structure**: Handles nested architecture and roadmap information
- **Milestone Status**: Dynamic icon and color selection based on milestone progress
- **Technology Organization**: Categorized display of frameworks vs. libraries
- **Progress Calculation**: Roadmap progress visualization and percentage display

## Composition

### PRD Content Architecture
```dart
PRDDisplay Sections:
├── Basic Information
│   ├── Objectives (text block)
│   ├── Problem Statement (text block)
│   └── Target Audience (text block)
├── Feature Definition
│   ├── Key Features (bullet list)
│   └── User Stories (expandable cards with priority)
├── Requirements
│   ├── Functional Requirements (expandable cards with priority)
│   └── Success Metrics (bullet list)
└── Technical Details
    └── Technical Considerations (expandable key-value pairs)
```

### Implementation Guide Architecture
```dart
ImplementationGuideDisplay Sections:
├── Overview (text introduction)
├── Technical Architecture (expandable)
│   ├── Overview Text
│   ├── Components (visual tags)
│   └── Technologies (key-value pairs)
├── Recommended Technologies
│   ├── Frameworks (color-coded tags)
│   └── Libraries (color-coded tags)
├── Development Planning
│   ├── Roadmap (progress visualization)
│   └── Milestones (status-based cards)
├── Best Practices (expandable cards)
└── Testing Strategy (strategy tags)
```

### Priority and Status Systems
```dart
Priority Color Mapping:
├── Critical → AppColors.error (red)
├── High → AppColors.warning (orange)
├── Medium → AppColors.primary (blue)
└── Low → AppColors.textSecondary (gray)

Milestone Status Mapping:
├── Completed → AppColors.success + check_circle icon
├── In Progress → AppColors.primary + play_circle icon
├── Blocked → AppColors.error + block icon
├── Cancelled → AppColors.textSecondary + cancel icon
└── Not Started → AppColors.textSecondary + radio_button_unchecked icon
```

### Content Organization Patterns
```dart
Section Building Pattern:
1. Check Data Availability
2. Create Section Header (icon + title)
3. Apply Consistent Spacing
4. Render Content (text, lists, or cards)
5. Add Bottom Spacing

Card Pattern for Detailed Items:
1. Container with surface color and border
2. Header with title and priority/status indicator
3. Content body with description
4. Optional additional details (acceptance criteria, deliverables)
```

### Cross-Component Integration
- **ExpandableSection Usage**: Complex sections wrapped in expandable containers
- **Shared Styling**: Consistent use of AppColors and AppConstants
- **Data-Driven Display**: All content rendered based on model data availability
- **Theme Integration**: Automatic adaptation to app-wide theme changes

### Usage Patterns

#### PRD Integration
```dart
// In content generation results
ExpandableSection(
  title: 'Product Requirements Document',
  subtitle: '${prd.keyFeatures.length} features, ${prd.functionalRequirements.length} requirements',
  icon: Icons.description,
  child: PRDDisplay(prd: idea.prd!),
)
```

#### Implementation Guide Integration
```dart
// In content generation results
ExpandableSection(
  title: 'Implementation Guide',
  subtitle: '${guide.milestones.length} milestones, ${guide.recommendedFrameworks.length} frameworks',
  icon: Icons.code,
  child: ImplementationGuideDisplay(guide: idea.implementationGuide!),
)
```

### Design Philosophy
The idea widgets prioritize information clarity and progressive disclosure. Complex technical documentation is organized into digestible sections with clear visual hierarchy. The use of expandable sections prevents overwhelming users while still providing access to detailed information. Priority and status systems provide immediate visual feedback about importance and progress, helping users understand and prioritize their work effectively.