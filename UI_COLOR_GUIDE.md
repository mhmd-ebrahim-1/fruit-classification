# 🎨 UI/UX Design: Disease Detection Colors & Icons

## Color Palette

### Light Mode (Day)

| Component | Color | Hex Code | Purpose |
|-----------|-------|----------|---------|
| Primary (Healthy) | Emerald Green | `#059669` | Health status indicator |
| Secondary (Rotten) | Deep Red | `#DC2626` | Disease/defect indicator |
| Background | Light Blue | `#F4F8FF` | Clean, clinical feel |
| Surface | Off White | `#F8FAFC` | Card backgrounds |
| Text Primary | Dark Slate | `#0F172A` | Main text |
| Text Secondary | Slate Gray | `#334155` | Secondary text |

### Dark Mode (Night)

| Component | Color | Hex Code | Purpose |
|-----------|-------|----------|---------|
| Primary (Healthy) | Bright Green | `#10B981` | Health status indicator |
| Secondary (Rotten) | Bright Red | `#F87171` | Disease/defect indicator |
| Background | Very Dark Blue | `#070D19` | Reduced eye strain |
| Surface | Dark Slate | `#121A2B` | Card backgrounds |
| AppBar | Charcoal | `#1E293B` | Navigation bar |
| Text Primary | Off White | `#E2E8F0` | Main text |
| Text Secondary | Cool Gray | `#D1D5DB` | Secondary text |

---

## Icon Mapping

### Classification Status

| Status | Icon | Color | Meaning |
|--------|------|-------|---------|
| Healthy | ❤️ favorite | Green | Product is fit for consumption |
| Rotten | ⚠️ warning | Red | Product has disease/decay |

### Dashboard Cards

| Metric | Icon | Color |
|--------|------|-------|
| Total Processed | 📦 inventory_2 | Blue |
| Healthy Fruits | ❤️ favorite | Green |
| Rotten Fruits | ⚠️ warning | Red |
| Machine Speed | ⚡ speed | Orange |

### Navigation

| Screen | Icon | Color (Selected) |
|--------|------|------------------|
| Dashboard | 📊 dashboard | Green |
| Live Camera | 📹 videocam | Green |
| Statistics | 📈 bar_chart | Green |
| Control | 🎮 gamepad | Green |
| Settings | ⚙️ settings | Green |

---

## Visual Hierarchy

### Typography

**Headline (22pt, Bold)**
- Screen titles
- Major section headers
- Color: Primary text color

**Title (18pt, Semi-Bold)**
- Card titles
- Secondary headers
- Color: Primary text color

**Body (16pt, Regular)**
- Description text
- Status messages
- Color: Secondary text color

### Spacing

- **Extra Large:** 24pt (between major sections)
- **Large:** 16pt (between cards)
- **Medium:** 12pt (between elements)
- **Small:** 8pt (within components)

### Border Radius

- **Large Components:** 16pt (cards, buttons)
- **Small Components:** 14pt (chips, badges)
- **Minimal:** 8pt (dividers)

---

## Component Styles

### Buttons

**Primary (Healthy Action)**
```
Background: Green (#059669)
Text: White
Icon: White
Shadow: Green shadow (20% opacity)
Padding: 20×16pt
Radius: 16pt
```

**Secondary (Defect/Cancel)**
```
Background: Red (#DC2626)
Text: White
Icon: White
Shadow: Red shadow (20% opacity)
Padding: 20×16pt
Radius: 16pt
```

### Cards

**Healthy Card**
```
Border: Green (#059669), 2pt
Background: Light background with subtle green tint
Icon: Healthy indicator (❤️)
```

**Rotten Card**
```
Border: Red (#DC2626), 2pt
Background: Light background with subtle red tint
Icon: Defect indicator (⚠️)
```

### Status Badge

**Healthy**
```
Background: Green (#059669)
Text: "HEALTHY"
Color: White
Padding: 8×12pt
```

**Rotten**
```
Background: Red (#DC2626)
Text: "ROTTEN"
Color: White
Padding: 8×12pt
```

---

## Dashboard Layout

### Key Metrics (Grid)

```
┌─────────────┬─────────────┐
│   Total     │   Healthy   │
│  Processed  │   Fruits    │
├─────────────┼─────────────┤
│   Rotten    │   Machine   │
│   Fruits    │    Speed    │
└─────────────┴─────────────┘
```

**Card Colors:**
- Total: Blue (neutral)
- Healthy: Green (positive)
- Rotten: Red (warning)
- Speed: Orange (informational)

### Status Section

```
Machine Status: [● RUNNING] / [● STOPPED]
Current Classification: [Apple] [HEALTHY / ROTTEN]
Confidence: 92.34%
```

---

## Statistics Screens

### Pie Chart

**Two Segments:**
- **Healthy Segment:** Green (#059669)
- **Rotten Segment:** Red (#DC2626)
- **Labels:** Percentage + Count

**Example:**
- 72.2% Healthy (890 fruits)
- 27.8% Rotten (344 fruits)

### Bar Chart (Per-Fruit)

**Layout:**
```
Apple     ████████░░░░░░ (85% healthy)
Banana    ██████░░░░░░░░ (65% healthy)
Tomato    ████░░░░░░░░░░ (40% healthy)
...
```

**Bar Colors:**
- Top segment: Green (Healthy count)
- Bottom segment: Red (Rotten count)

### Trend Chart

**Time Series:**
- X-axis: Time (hours/days)
- Y-axis: Count or Percentage
- Healthy line: Green
- Rotten line: Red

---

## Live Camera Screen

### Frame Display

**Healthy Detection:**
```
┌─ Green border (2pt)
│ [Camera Frame]
│ Apple Healthy - 92.3%
└─ Green checkmark (✓)
```

**Rotten Detection:**
```
┌─ Red border (2pt)
│ [Camera Frame]
│ Tomato Rotten - 87.6%
└─ Red warning (⚠)
```

### Display Elements

- **Border Color:** Green (healthy) / Red (rotten)
- **Status Text:** Fruit name + disease state + confidence
- **Badge:** Health/Defect icon in corner
- **Animation:** Subtle pulse on status change

---

## Control Panel

### Buttons

**Start Machine**
```
🟢 Green background (#059669)
Text: "START"
State: Clickable when machine is stopped
```

**Stop Machine**
```
🔴 Red background (#DC2626)
Text: "STOP"
State: Clickable when machine is running
```

### Sliders

**Machine Speed Slider**
- Track color: Light gray
- Thumb color: Green (#059669)
- Range: 0-10 RPM
- Current value display: Bold text

**Confidence Threshold Slider**
- Track color: Light gray
- Thumb color: Green (#059669)
- Range: 0-1.0
- Current value display: Percentage

---

## Settings Screen

### Serial Port

```
┌─ Serial Port ────────────────────┐
│ Current: /dev/ttyACM0           │
│ [Test Connection]               │
│ Status: ✓ Connected (Green)     │
└─────────────────────────────────┘
```

### Servo Positions

```
┌─ Servo Positions ────────────────┐
│ Healthy: 42°  [−] [42] [+]     │
│ Rotten:  148° [−][148] [+]     │
│ [Reset to Default]              │
└─────────────────────────────────┘
```

### PID Parameters

```
┌─ PID Tuning ─────────────────────┐
│ Kp: 0.3   [−][0.3][+]           │
│ Ki: 0.001 [−][0.001][+]         │
│ Kd: 0.002 [−][0.002][+]         │
│ [Reset to Default]              │
└─────────────────────────────────┘
```

---

## Color Usage Guide

### DO ✅

- Use Green for positive actions (start, healthy, success)
- Use Red for warnings or negative actions (stop, rotten, error)
- Use Gray for neutral/disabled states
- Use high contrast for text on colored backgrounds
- Maintain consistent icon usage

### DON'T ❌

- Mix Green/Red without clear meaning (accessibility issue)
- Use low-contrast color combinations
- Apply colors inconsistently across screens
- Change icon meanings after initial deployment
- Use colors that conflict with status meanings

---

## Accessibility Considerations

### Color Blind Support

1. **Red/Green Colorblindness (Most Common)**
   - Added shape differences: Circle (healthy) vs Triangle (rotten)
   - Text labels: Always include "HEALTHY" / "ROTTEN" text
   - Icon variation: Heart shape vs Warning symbol

2. **Blue/Yellow Colorblindness**
   - Not primary concern with current palette
   - Blue used only for neutral metrics

3. **Monochrome**
   - All information available through text labels
   - Icons provide additional visual cues

### High Contrast Mode

- Primary text on light background: Dark (#0F172A)
- Primary text on dark background: Off-white (#E2E8F0)
- Minimum contrast ratio: 4.5:1 (WCAG AA)

### Text Sizing

- Minimum: 14pt for secondary text
- Recommended: 16pt for body text
- Headers: 18-22pt for hierarchy

---

## Animation & Transitions

### Microinteractions

**Button Press:**
- Color slightly brighten
- Duration: 100ms
- Easing: ease-in-out

**Status Change:**
- Icon pulse animation
- Duration: 500ms
- Opacity: 0.7 → 1.0 → 0.7

**Card Hover (Desktop):**
- Subtle shadow increase
- Slight scale (101%)
- Duration: 200ms

---

## Theme Switching

### User Preference

1. **Auto (System):** Follows device setting
2. **Light:** Always light mode
3. **Dark:** Always dark mode

### Transition

- Color fade: 300ms smooth transition
- Text remains readable during transition
- Saved preference persists across sessions

---

## Testing Checklist

- [ ] Colors display correctly on light mode
- [ ] Colors display correctly on dark mode
- [ ] Green/Red clearly distinguishable
- [ ] Text contrast meets WCAG AA
- [ ] Icons visible at different sizes
- [ ] Buttons clearly interactive
- [ ] Status badges visible
- [ ] No color flashing (accessibility)
- [ ] Animation speeds appropriate
- [ ] Print mode (if applicable)

---

**Status:** ✅ Complete & Production Ready
**Last Updated:** 2026-04-18
