# Design System

## Palette

- Primary blue: `#2F6FED`
- Accent yellow: `#F4B942`
- Warm background: `#FFFBF4`
- Surface: `#FFFFFF`
- Primary text: `#24324A`
- Muted text: `#627087`
- Success: `#2E7D32`
- Danger: `#B3261E`

## Typography

The app bundles licensed Noto Sans with Vietnamese glyph coverage. Text
scales according to system text scaling and must remain readable on phone
layouts.

## Spacing and shape

Use 20px page padding, 12–24px component spacing, 16px button radius,
24px cards, and at least 48px interactive targets. Interactive controls must
remain usable with increased system font scaling.

## Components

- Topic cards: large, visible labels and touch targets
- Shared image placeholder: one centralized fallback
- Audio button: disabled when media is unavailable
- Word detail: image, phrases, sentences, parent prompt, previous/next
- Sentence builder: selection and reset; no score or failure state
- Picture story: clearly labeled prototype; no image-recognition claims
- Parent gate: three-second hold followed by confirmation

## Accessibility

Use semantics labels for controls and media, large targets, readable contrast,
responsive layouts, and no motion that is required for understanding. Reduced
motion should use shorter splash and transition durations where supported.
