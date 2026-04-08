# Blueprint Tracker

A native SwiftUI iOS app for tracking the 10-step Blueprint daily wellness protocol, featuring streak tracking, Duolingo-style notifications, and a home screen widget.

## Requirements

- iOS 17.0+
- Xcode 16.0+
- Swift 6.0+

## Setup

### Option 1: XcodeGen (recommended)

1. Install XcodeGen: `brew install xcodegen`
2. Run `xcodegen generate` in the project root
3. Open `BlueprintTracker.xcodeproj`
4. Select your team in Signing & Capabilities
5. Build and run

### Option 2: Manual Xcode Project

1. Open Xcode and create a new iOS App project named "BlueprintTracker"
2. Set minimum deployment target to iOS 17.0
3. Drag the `BlueprintTracker/` folder into the project
4. Add a Widget Extension target and add files from `BlueprintTrackerWidget/`
5. Add an App Group capability (`group.com.blueprinttracker.shared`) to both targets

## Architecture

- **SwiftUI** with **SwiftData** for persistence
- **MVVM** pattern with `@Observable` view models
- **UserNotifications** for Duolingo-style reminders
- **WidgetKit** for home screen widgets

## Features

- **Daily Checklist**: 10-step protocol grouped by Sleep, Morning, and Fitness
- **Streak Tracking**: Consecutive-day tracking with streak-at-risk warnings
- **Calendar View**: Weekly grid (PDF-style) and monthly heatmap
- **Statistics**: Completion rates, trends, and per-step analytics
- **Smart Notifications**: Escalating reminders that adapt to your progress
- **Home Screen Widget**: Small and medium widgets showing progress
- **Onboarding**: Three-screen intro with notification permission request

## Protocol Steps

| # | Step | Category |
|---|------|----------|
| 1 | Identify as a professional sleeper | Sleep |
| 2 | Have a peaceful sleep environment | Sleep |
| 3 | Go to bed at the same time every night | Sleep |
| 4 | Wake up at the same time every day | Sleep |
| 5 | Oral hygiene: Floss, brush, tongue scraper | Morning |
| 6 | Get natural morning light | Morning |
| 7 | Breath work or meditation | Morning |
| 8 | Pre-workout nutrition and supplements | Fitness |
| 9 | Exercise | Fitness |
| 10 | Shower | Fitness |
