# Main Screen

## Overview
Halaman dashboard utama aplikasi klinik yang menampilkan informasi ringkasan klinik, menu navigasi, dan daftar pasien hari ini.

## Design System

### Responsive Breakpoints
```dart
// Mobile < 400px: 2 columns (compact cards)
// Mobile 400-600px: 2 columns (regular cards)
// Tablet 600-900px: 3 columns
// Desktop > 900px: 4 columns
```

**Note**: Selalu minimal 2 kolom untuk menghemat vertical space dan mengurangi scrolling.

### Layout Strategy
- **Mobile-first approach** - Design untuk mobile dulu, scale up
- **LayoutBuilder** untuk adaptive layout berdasarkan constraints
- **Flexible/FittedBox** untuk menghindari overflow teks

### Animations
Setiap section memiliki animasi staggered menggunakan **individual AnimationController** untuk menghindari overflow issues:

1. **Header**: Fade-in + slide-down (300ms)
2. **Welcome Card**: Fade-in + slide-up (600ms)
3. **Info Cards**: Staggered fade-in + slide-up (100ms delay per card, menggunakan individual controllers)
4. **Menu Grid**: Scale-up dengan `Curves.easeOutBack` (80ms delay per item, menggunakan individual controllers)
5. **Patient List**: Slide-in dari kanan dengan stagger

#### Animation Pattern (Recommended)
```dart
// Gunakan individual controllers untuk setiap item
_controllers = List.generate(
  itemCount,
  (index) => AnimationController(
    duration: const Duration(milliseconds: 400),
    vsync: this,
  ),
);

// Start dengan staggered delay
void _startStaggeredAnimations() async {
  for (var i = 0; i < _controllers.length; i++) {
    await Future.delayed(const Duration(milliseconds: 80));
    if (mounted) {
      _controllers[i].forward();
    }
  }
}

// Gunakan Curves.easeOut untuk opacity (tidak overshoot)
// Gunakan Curves.easeOutBack untuk scale (bisa overshoot)
final scale = Curves.easeOutBack.transform(controller.value);
final opacity = Curves.easeOut.transform(controller.value);
```

#### JANGAN Gunakan Interval dengan Curves.easeOutBack
```dart
// ❌ AVOID: Interval dengan easeOutBack bisa menyebabkan
// opacity > 1.0 atau < 0.0
curve: Interval(
  delay,
  (delay + 0.5).clamp(0.0, 1.0),
  curve: Curves.easeOutBack, // Bisa overshoot!
)
```

### Key Widgets

#### Clinic Information Cards
```dart
// File: methods/clinic_information.dart
// Features:
// - Grid layout SELALU minimal 2 kolom (hemat space)
// - Vertical card layout (icon di atas, qty di bawah)
// - Staggered scale animation
// - Gradient background dan shadow
// - FittedBox untuk qty (mencegah overflow)
```

**Layout Strategy**:
- Mobile: 2 columns (aspect ratio 1.3-1.5)
- Tablet: 3 columns (aspect ratio 1.6)
- Desktop: 4 columns (aspect ratio 1.8)

**Visual Design**:
- Card dengan gradient background
- Header section dengan icon (colored background)
- Content section dengan large qty number
- Soft shadow untuk depth

#### Menu Grid
```dart
// File: methods/menu.dart
// Features:
// - Adaptive column count (3-7 columns)
// - Scale-up animation dengan stagger
// - Press effect animation
// - Gradient background
```

#### Header
```dart
// File: methods/main_header.dart
// Features:
// - Fade-in + slide-down animation
// - Theme toggle dengan rotasi icon
// - Logout button dengan press effect
// - Animated divider
```

## Changes Made

### 1. Fix Overflow Issues
- **Before**: Fixed `childAspectRatio` (2.5/3.5) menyebabkan overflow
- **After**: Dynamic aspect ratio berdasarkan screen width + FittedBox untuk teks

### 2. Improved Responsiveness
- **Before**: Single breakpoint (800px)
- **After**: Multiple breakpoints (360, 480, 600, 900, 1200)

### 3. Added Animations
- **Before**: No animations
- **After**: Staggered animations untuk semua section

### 4. Better Visual Design
- **Before**: Flat design, solid colors
- **After**: Gradient backgrounds, subtle shadows, rounded corners

## File Structure
```
main/
├── main_screen.dart              # Main screen dengan layout
├── methods/
│   ├── main_header.dart          # Header dengan logo, theme toggle, logout
│   ├── clinic_information.dart   # Info cards grid dengan animasi
│   ├── menu.dart                 # Menu grid dengan animasi
│   └── main_service.dart         # Data untuk info dan menu
└── services/
    └── main_service.dart         # Service class (deprecated, move to data layer)
```

## Performance Considerations

1. **Animation Controllers** - Selalu dispose di `dispose()`
2. **ListView** - `physics: AlwaysScrollableScrollPhysics` untuk refresh indicator
3. **GridView** - `shrinkWrap: true` + `physics: NeverScrollableScrollPhysics`
4. **Image Loading** - FadeInImage dengan placeholder

## Accessibility

1. **Tooltips** untuk icon buttons
2. **MaxLines** + `overflow: TextOverflow.ellipsis` untuk teks panjang
3. **Semantic labels** untuk icon-only buttons
4. **Touch targets** minimum 44x44px

## Common Patterns

### Responsive Grid
```dart
LayoutBuilder(
  builder: (context, constraints) {
    final width = constraints.maxWidth;
    int crossAxisCount;
    
    if (width < 600) {
      crossAxisCount = 1;
    } else if (width < 900) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 4;
    }
    
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        // ...
      ),
      // ...
    );
  },
)
```

### Staggered Animation
```dart
List.generate(count, (index) {
  final delay = index * 0.1;
  return TweenAnimationBuilder(
    tween: Tween<double>(begin: 0, end: 1),
    duration: Duration(milliseconds: 500),
    curve: Interval(delay, delay + 0.5, curve: Curves.easeOut),
    builder: (context, value, child) {
      return Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        ),
      );
    },
    child: MyWidget(),
  );
});
```

### Prevent Text Overflow
```dart
// Use FittedBox for large text
FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(
    largeText,
    style: TextStyle(fontSize: 28), // Large font size
  ),
);

// Use Flexible for wrapping text
Flexible(
  child: Text(
    longText,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
  ),
);
```

## Troubleshooting

### Error: 'opacity >= 0.0 && opacity <= 1.0' is not true
**Cause**: Using `Curves.easeOutBack` with `Interval` can cause opacity values to overshoot beyond 1.0 or below 0.0.

**Solution**: 
1. Use individual `AnimationController` for each item instead of shared controller with Interval
2. Use `Curves.easeOut` for opacity (no overshoot)
3. Use `Curves.easeOutBack` only for scale transforms
4. Always clamp opacity: `opacity: opacity.clamp(0.0, 1.0)`

### Error: 'withOpacity' is deprecated
**Cause**: Flutter 3.x deprecated `withOpacity` in favor of `withValues`.

**Solution**: Replace all `color.withOpacity(0.5)` with `color.withValues(alpha: 0.5)`.

### Animation not smooth (janky)
**Cause**: Too many widgets rebuilding during animation.

**Solution**:
1. Use `AnimatedBuilder` with `child` parameter to cache static widgets
2. Use individual controllers instead of complex Interval calculations
3. Use `RepaintBoundary` if needed for complex widgets

## Testing Checklist

- [ ] Test pada device dengan width < 360px
- [ ] Test pada device dengan width 360-480px
- [ ] Test pada device dengan width 480-600px
- [ ] Test pada tablet (600-900px)
- [ ] Test pada large tablet/desktop (>900px)
- [ ] Verifikasi tidak ada overflow
- [ ] Verifikasi animasi smooth (60fps)
- [ ] Test pull-to-refresh
- [ ] Test theme toggle
- [ ] Test logout flow
- [ ] Test animation tidak error saat rebuild
