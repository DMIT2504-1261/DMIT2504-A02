# Animations and Device Features

Widget animations and accessing device hardware (camera, GPS) in Flutter.

## Table of Contents

- [Step 0 -- Setup](#step-0----setup)
- [Step 1 -- Transform Widgets](#step-1----transform-widgets)
- [Step 2 -- Explicit Animation with AnimationController](#step-2----explicit-animation-with-animationcontroller)
- [Step 3 -- Tween-Driven Animation](#step-3----tween-driven-animation)
- [Step 4 -- Implicit Animation with RotationTransition](#step-4----implicit-animation-with-rotationtransition)
- [Step 5 -- Camera Setup (Android)](#step-5----camera-setup-android)
- [Step 6 -- Camera App](#step-6----camera-app)
- [Step 7 -- Photos Page](#step-7----photos-page)
- [Step 8 -- Location Services Setup (Android)](#step-8----location-services-setup-android)
- [Step 9 -- Geolocator App](#step-9----geolocator-app)
- [FAQ](#faq)

---

<a id="step-0----setup"></a>
<details>
<summary><strong>Step 0 -- Setup</strong></summary>

This lesson covers three separate demo apps. For each one, you will create a fresh Flutter project, then replace its `lib/` folder and `pubspec.yaml` with the files from the corresponding completed stage.

**Animations demo:**

```bash
flutter create week_09_animations
```

Then copy the contents of `completed/animations/lib/` into your project's `lib/` folder, and replace `pubspec.yaml` with the one from `completed/animations/`. Run `flutter pub get`, then run the app.

**Camera demo:**

```bash
flutter create week_09_camera
```

Copy `completed/camera/lib/` and `completed/camera/pubspec.yaml` into the project. Run `flutter pub get`. You will also need to update `minSdkVersion` -- see [Step 5](#step-5----camera-setup-android).

**Geolocator demo:**

```bash
flutter create week_09_geolocator
```

Copy `completed/geolocator/lib/` and `completed/geolocator/pubspec.yaml` into the project. Run `flutter pub get`. You will also need to update the Android manifest -- see [Step 8](#step-8----location-services-setup-android).

</details>

---

<a id="step-1----transform-widgets"></a>
<details>
<summary><strong>Step 1 -- Transform Widgets</strong></summary>

The `Transform` widget applies visual transformations to its children. It has three factory constructors:

- `Transform.rotate(angle:)` -- rotates by an angle in radians
- `Transform.scale(scale:)` -- scales by a multiplier
- `Transform.translate(offset:)` -- moves by an x/y offset

Transforms can be nested. The innermost transform is applied first.

```dart
// Single rotation: 30 degrees
Transform.rotate(
  angle: 30 * (math.pi / 180),
  child: const Text('Rotate only'),
),

// Nested: scale 1.5x, translate 64px down, rotate -30 degrees
Transform.scale(
  scale: 1.5,
  child: Transform.translate(
    offset: const Offset(0.0, 64.0),
    child: Transform.rotate(
      angle: -30 * (math.pi / 180),
      child: const Text('Scale, translate, and rotate'),
    ),
  ),
),
```

Transforms change appearance but do not animate on their own. For animated changes over time, you need an animation controller.

</details>

---

<a id="step-2----explicit-animation-with-animationcontroller"></a>
<details>
<summary><strong>Step 2 -- Explicit Animation with AnimationController</strong></summary>

Explicit animations give you full control. You need:

1. **`SingleTickerProviderStateMixin`** on your State class -- supplies a `Ticker` that fires every frame
2. **`AnimationController`** -- drives the animation, with a `value` from 0.0 to 1.0 over the specified `duration`
3. **`AnimatedBuilder`** -- rebuilds its subtree every frame based on the controller's current value

```dart
class _AnimationsPageState extends State<AnimationsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,  // synchronizes to screen refresh rate
    )..repeat();     // loops the animation endlessly
  }

  @override
  void dispose() {
    _controller.dispose();  // always dispose to avoid memory leaks
    super.dispose();
  }
```

In the `build` method, `AnimatedBuilder` wraps a `Transform.rotate` that uses the controller's value:

```dart
AnimatedBuilder(
  animation: _controller,
  child: const Text('Rotate Animation'),
  builder: (BuildContext context, Widget? child) {
    return Transform.rotate(
      angle: _controller.value * (2 * math.pi),
      child: child,
    );
  },
),
```

The `child` parameter is an optimization: since the `Text` widget never changes, Flutter caches it and only rebuilds the `Transform` wrapper each frame.

</details>

---

<a id="step-3----tween-driven-animation"></a>
<details>
<summary><strong>Step 3 -- Tween-Driven Animation</strong></summary>

A `Tween<T>` interpolates between a `begin` and `end` value. `TweenAnimationBuilder` manages its own animation lifecycle, so you do not need to create a controller manually.

Built-in tween types include `IntTween`, `ColorTween`, `SizeTween`, `AlignmentTween`, and many more.

In this example, a periodic `Timer` updates `_tweenValue` from 0 to 1000, and `TweenAnimationBuilder` with an `IntTween` smoothly interpolates between the old and new values:

```dart
int _tweenValue = 0;
late Timer _tweenTimer;

@override
void initState() {
  super.initState();
  // ...
  _tweenTimer = Timer.periodic(
    const Duration(milliseconds: 30),
    (timer) {
      setState(() {
        _tweenValue = _tweenValue == 1000 ? 1 : _tweenValue + 1;
      });
    },
  );
}
```

```dart
TweenAnimationBuilder(
  tween: IntTween(begin: 0, end: _tweenValue),
  duration: const Duration(milliseconds: 30),
  builder: (_, int? value, __) {
    double val = value! / 100.0;
    return Transform.rotate(
      angle: val * (2 * math.pi),
      child: const Text('Tween Builder Rotation'),
    );
  },
),
```

Remember to cancel timers in `dispose()`:

```dart
@override
void dispose() {
  _controller.dispose();
  _tweenTimer.cancel();
  super.dispose();
}
```

</details>

---

<a id="step-4----implicit-animation-with-rotationtransition"></a>
<details>
<summary><strong>Step 4 -- Implicit Animation with RotationTransition</strong></summary>

Flutter provides pre-built animated widgets that handle most of the boilerplate:

**Animated widgets** (you change a property and they animate the transition):
- `AnimatedPadding`, `AnimatedSize`, `AnimatedAlign`, `AnimatedOpacity`, `AnimatedContainer`, etc.

**Transition widgets** (you provide an animation and they apply it):
- `RotationTransition`, `SizeTransition`, `FadeTransition`, `SlideTransition`, `AlignTransition`, etc.

`RotationTransition` takes a `turns` animation. You can pass the controller directly for linear rotation, or wrap it in a `CurvedAnimation` to change the pacing:

```dart
RotationTransition(
  turns: CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticInOut,
  ),
  child: const Text('RotationTransition'),
),
```

`Curves.elasticInOut` gives a bouncy, organic feel. Other common curves include `Curves.easeIn`, `Curves.easeOut`, `Curves.bounceOut`, and `Curves.linear`.

**When to use which approach:**

| Approach | Use when |
| --- | --- |
| `AnimationController` + `AnimatedBuilder` | You need full control over timing, sequencing, or complex custom behavior |
| `TweenAnimationBuilder` | You want interpolation between values without managing a controller |
| Implicit animated widgets | You just need a standard effect (fade, size change, padding) with minimal code |
| Transition widgets | You have an animation and want to apply a standard visual effect (rotate, slide, fade) |

</details>

---

<a id="step-5----camera-setup-android"></a>
<details>
<summary><strong>Step 5 -- Camera Setup (Android)</strong></summary>

To use the camera in your Flutter app, you need to configure the Android project.

**1. Add the camera package:**

```bash
flutter pub add camera path_provider
```

**2. Update `minSdkVersion`:**

Open `android/app/build.gradle` and set `minSdkVersion` to at least `21`:

```groovy
defaultConfig {
    minSdkVersion 21
    // ...
}
```

This is required because the `camera` plugin uses Android's Camera2 API, which was introduced in API level 21.

**3. Permissions:**

The camera plugin handles runtime permission requests automatically. When your app first accesses the camera, Android will show two permission dialogs:

- "Allow [app] to take pictures and record video?" (camera access)
- "Allow [app] to record audio?" (microphone access)

The user can choose "While using the app," "Only this time," or "Don't allow."

**Emulator note:** The camera preview from the emulator is a simulated environment and will look glitchy/low quality. For the best results, test on an attached physical device. The emulator will still show the permission dialogs and basic functionality.

</details>

---

<a id="step-6----camera-app"></a>
<details>
<summary><strong>Step 6 -- Camera App</strong></summary>

The camera app has three key parts:

**`main.dart`** -- initializes the camera list before the app starts:

```dart
late List<CameraDescription> _cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _cameras = await availableCameras();
  runApp(CameraApp(description: _cameras[0]));
}
```

`WidgetsFlutterBinding.ensureInitialized()` must be called before any async work in `main()`. The camera plugin needs platform channels ready before querying hardware.

**`camera_page.dart`** -- the main camera screen:

- **`CameraController`** manages the camera hardware. Takes a `CameraDescription` and a `ResolutionPreset`.
- **`controller.initialize()`** is async. The build method checks `controller.value.isInitialized` and returns an empty container until the camera is ready.
- **`CameraPreview(controller)`** renders the live camera feed.
- **`takePicture()`** captures a photo and returns an `XFile`. Photos are saved to the app's cache directory.
- **`controller.dispose()`** in `dispose()` releases the camera hardware.

```dart
Future<XFile?> takePicture() async {
  if (controller.value.isTakingPicture) {
    return null;  // prevent double-tap
  }
  try {
    final XFile file = await controller.takePicture();
    return file;
  } on CameraException catch (e) {
    print(e);
    return null;
  }
}
```

</details>

---

<a id="step-7----photos-page"></a>
<details>
<summary><strong>Step 7 -- Photos Page</strong></summary>

The photos page lists images saved by the camera to the app's cache directory.

```dart
import 'package:path_provider/path_provider.dart';

// In initState:
getApplicationCacheDirectory().then((dir) {
  setState(() {
    photosDir = dir.path;
    dir.listSync().toList().forEach((e) {
      if (e.path.endsWith('jpg')) photosList.add(e.path);
    });
  });
});
```

- **`path_provider`** gives access to platform-specific directories.
- **`getApplicationCacheDirectory()`** returns the app's cache folder where the camera plugin saves photos by default.
- **`Image.file(File(path))`** loads an image from the local filesystem.

The page uses a `ListView.builder` to display each photo as a `ListTile` with a thumbnail and file path.

</details>

---

<a id="step-8----location-services-setup-android"></a>
<details>
<summary><strong>Step 8 -- Location Services Setup (Android)</strong></summary>

To use location services in your Flutter app, you need to configure the Android project.

**1. Add the geolocator package:**

```bash
flutter pub add geolocator
```

**2. Update the Android manifest:**

Open `android/app/src/main/AndroidManifest.xml` and add the following permissions just inside the closing `</manifest>` tag:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

- `ACCESS_FINE_LOCATION` uses GPS for precise coordinates
- `ACCESS_COARSE_LOCATION` uses network/cell towers for approximate position

**3. Additional setup that may be needed:**

- Update `minSdkVersion` to `23` in `android/app/build.gradle`
- Update the Kotlin version in `android/settings.gradle` if you get build errors (check the version on line 22)

**4. Rebuild the app:**

After changing the manifest or gradle files, you must **stop and fully restart** the app. Hot reload does not pick up manifest or build configuration changes.

When your app requests location, Android will show a permission dialog: "Allow [app] to access this device's approximate location?" with "While using the app," "Only this time," or "Don't allow."

After granting permission, the app can retrieve the device's latitude and longitude.

For more information on Android location permissions, see: https://developer.android.com/training/location/permissions

</details>

---

<a id="step-9----geolocator-app"></a>
<details>
<summary><strong>Step 9 -- Geolocator App</strong></summary>

The geolocator app demonstrates a complete permission flow before accessing the device's GPS.

The key method is `_determinePosition()`, which follows this flow:

1. **Check if location services are enabled** at the OS level:
   ```dart
   serviceEnabled = await Geolocator.isLocationServiceEnabled();
   ```

2. **Check current permission status:**
   ```dart
   permission = await Geolocator.checkPermission();
   ```

3. **Request permission** if currently denied:
   ```dart
   permission = await Geolocator.requestPermission();
   ```

4. **Handle permanently denied** (`LocationPermission.deniedForever`). If the user previously denied and checked "Don't ask again," the app cannot show the system dialog again. The user must enable location in device Settings manually.

5. **Get the position** once permissions are confirmed:
   ```dart
   return await Geolocator.getCurrentPosition(
       desiredAccuracy: LocationAccuracy.best);
   ```

The `Position` object contains `latitude`, `longitude`, `altitude`, `speed`, `accuracy`, and a `timestamp`.

**Emulator note:** On the emulator, GPS location may not be set by default. Open the emulator's Extended Controls (the three-dot menu) and set a GPS location manually under "Location."

</details>

---

<a id="faq"></a>
<details>
<summary><strong>FAQ</strong></summary>

**Q: My animation keeps running after I navigate away from the page.**
A: Make sure your `dispose()` method calls `_controller.dispose()` and cancels any timers (`_tweenTimer.cancel()`). The `dispose()` method runs when the widget is removed from the tree.

**Q: The camera preview looks garbled on the emulator.**
A: This is expected. The emulator simulates a camera with a virtual scene. Test on a physical device for accurate preview and photo quality.

**Q: I get a `MissingPluginException` for the camera or geolocator.**
A: Stop the app completely and restart it. Plugin registration happens at build time, not during hot reload.

**Q: The location permission dialog does not appear.**
A: The user may have previously denied permanently. On the emulator, go to Settings and manually enable location permission for the app. Also verify the manifest permissions are correct and the app was fully restarted.

**Q: `Geolocator.getCurrentPosition()` hangs or takes forever.**
A: On the emulator, location data may not be configured. Open the emulator's Extended Controls (three-dot menu) and manually set a GPS location under "Location."

**Q: What is the difference between `AnimatedBuilder` and `TweenAnimationBuilder`?**
A: `AnimatedBuilder` requires you to create and manage an `AnimationController`. `TweenAnimationBuilder` manages its own animation internally -- you just supply the tween values and duration.

**Q: What does `vsync: this` do?**
A: It synchronizes the animation to the screen's refresh rate (typically 60fps). Without it, the animation might try to update faster or slower than the display, wasting resources or causing visual artifacts.

**Q: The geolocator build fails with a Kotlin version error.**
A: Open `android/settings.gradle` and update the Kotlin version on line 22. Check the geolocator package docs for the minimum required version.

</details>
