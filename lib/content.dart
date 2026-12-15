// All handbook content lives here, so no asset file or pubspec change is needed.
// Format: ## = section, ### = question/topic, ``` = code, | = table, - = bullet.
// `code` gets red monospace, **bold** gets green.

const String handbookContent = r'''
# Flutter Interview Handbook

*Flutter Developer - Interview Preparation*

## About Me and My Work

### Professional Summary

I am a Flutter Developer at Bharuwa Solutions in Noida, with more than 3.5 years of hands-on Flutter experience and over 4 years in software development overall. I build and maintain production-grade mobile applications, primarily in the healthcare and operations domains. In total, I have shipped more than 10 production apps, and I particularly enjoy taking a feature from design all the way to release.

### Current Project: Sarvodaya Hospital App

I am currently working on the Sarvodaya Hospital app, a comprehensive patient-facing application that covers:

- Patient registration
- Appointment booking
- Billing
- Lab reports
- Secure payments

### Previous Projects

- **Hospital Management App:** a healthcare application featuring video consultation and live ambulance tracking.
- **Vendor Management App for Patanjali:** an operations application with live location tracking for vendors.

### Day-to-Day Responsibilities

- Developing user interfaces and screens in Flutter
- Integrating REST APIs
- Working with Firebase, including Firestore, Realtime Database and push notifications
- Building real-time features using Socket.IO and Agora
- Maintaining clean, performant code using GetX with MVVM architecture

### Technical Skills

| Area | Tools and Technologies |
|---|---|
| Framework | Flutter |
| Architecture | MVVM |
| State Management | GetX |
| Backend and Cloud | Firebase (Firestore, Realtime Database, Push Notifications) |
| APIs | REST API Integration |
| Real-Time Features | Socket.IO, Agora |

### Closing Note

My work centres on delivering reliable, user-friendly mobile experiences in domains where accuracy and security matter, such as healthcare and operations. I enjoy owning features end to end, from design and development through to production release.

## Project Explanations

### Sarvodaya Soochana

Sarvodaya Soochana is a smart operations and fleet monitoring application. I developed features for real-time vehicle tracking and task monitoring. The app helps the organisation manage transport, ambulances and field operations efficiently.

My role included:

- Developing the user interface in Flutter
- Integrating APIs for live data tracking
- Implementing role-based access and dashboards

This project improved operational visibility and helped teams make faster decisions.

### SD Field Force

SD Field Force is a field operations and sample collection management app. It is mainly used to manage phlebotomists and riders for sample collection and delivery.

In this project, I:

- Developed task management and tracking features
- Built separate modules for different user roles
- Integrated notifications and real-time updates

This improved coordination between teams and ensured accurate and timely service delivery.

### Sarvodaya Diagnostic

I also worked on a healthcare diagnostic booking application where users can book tests and manage their reports. I contributed to UI development and API integration to create a smooth booking flow.

### Challenges Faced

One major challenge was handling real-time data while keeping UI updates smooth and free of performance issues. I solved this by optimising API calls and using proper state management with Riverpod, which improved the app's performance and responsiveness.

### My Role in the Team

I mainly worked as a Flutter Developer, responsible for:

- UI development
- API integration
- Debugging and fixing issues
- Coordinating with the backend team

### Why Should We Hire You?

I have hands-on experience building real-world applications, especially in the healthcare and operations domains. I am a strong problem-solver and a quick learner, and I consistently deliver quality work within deadlines.

## State Management in Flutter

### Provider

Provider is a simple, beginner-friendly state management solution, mainly used to share data across widgets. However, it depends on `BuildContext` and becomes hard to manage in large applications.

### Riverpod

Riverpod is a modern and improved version of Provider. It removes the dependency on `BuildContext` and provides compile-time safety. It is scalable, clean and easier to test, which makes it suitable for medium to large applications.

### Bloc

Bloc is a design pattern that separates business logic from the UI. It works with events and states: user actions trigger events, and the Bloc processes them to emit new states. It is highly scalable, but it requires more boilerplate code.

### Quick Comparison

| Solution | Core Idea | Best Suited For |
|---|---|---|
| Provider | Uses `ChangeNotifier` and `notifyListeners()` | Small applications |
| Riverpod | Uses `StateProvider` and `ref.watch()` | Medium to large applications |
| Bloc | Follows the Event → Bloc → State flow | Large-scale applications |

### Interview Answer

State management is used to handle and update the UI based on data changes. Provider is simple and suitable for small applications, Bloc is structured and best for large-scale applications, and Riverpod is a modern solution that offers both scalability and simplicity.

In my projects, I prefer Riverpod because it offers better performance, clean code and easy maintainability.

## Flutter Basics

### Const

`const` is used for values that are known at compile time and cannot be changed.

### Final

`final` is used for a variable that can be assigned only once. Its value cannot be changed after assignment.

### Widgets

Widgets are the building blocks of a Flutter application. Everything displayed on the screen is a widget.

### Controller

A controller is used to manage, control and handle data or behaviour in an application.

### StatefulWidget

A `StatefulWidget` is used when the UI needs to change dynamically based on user interaction, data changes or application state.

### StatelessWidget

A `StatelessWidget` is used when the UI does not need to change after it is built and displays static or immutable content.

## Quick Reference (35 Topics)

### All 35 topics at a glance

| No. | Question / Topic | Definition / Answer | Example |
|---|---|---|---|
| 1 | What is Const? | `const` is used for values that are known at compile time and cannot be changed. | `const name = "Lalit";` |
| 2 | What is Final? | `final` is used for a variable that can be assigned only once, at runtime. | `final name = "Lalit";` |
| 3 | What are Widgets? | Widgets are the building blocks of a Flutter application. Everything displayed on the screen is a widget. | `Text`, `Container`, `Row` |
| 4 | What is a Controller? | A controller is used to manage, control and handle data or behaviour in an application. | `TextEditingController` |
| 5 | What is StatefulWidget? | A StatefulWidget is used when the UI needs to change dynamically based on user interaction or data changes. | Counter, Checkbox |
| 6 | What is StatelessWidget? | A StatelessWidget is used when the UI does not change after it is built. | Static text or UI |
| 7 | What is Flutter? | Flutter is an open-source UI framework used to build cross-platform applications from a single codebase. | Android, iOS, Web |
| 8 | What is Dart? | Dart is the programming language used to develop Flutter applications. | `String name = "Lalit";` |
| 9 | What is BuildContext? | BuildContext represents the location of a widget in the widget tree and helps access navigation, themes and inherited widgets. | `Navigator.of(context)` |
| 10 | What is setState()? | `setState()` notifies Flutter that the state has changed and the UI needs to rebuild. | `setState(() { count++; });` |
| 11 | What is the Widget Tree? | The widget tree is the hierarchical structure of widgets used to build the user interface. | Scaffold → Column → Text |
| 12 | What is the build() method? | The `build()` method is responsible for creating and returning the user interface of a widget. | `Widget build(BuildContext context)` |
| 13 | What is initState()? | `initState()` is called once when a StatefulWidget is inserted into the widget tree. | API call or initialisation |
| 14 | What is dispose()? | `dispose()` is used to release resources when a StatefulWidget is permanently removed from the widget tree. | `controller.dispose()` |
| 15 | What is Navigator? | Navigator is used to manage navigation between different screens. | `Navigator.push()` |
| 16 | What is the difference between Push and Pop? | `push` opens a new screen, while `pop` closes the current screen and returns to the previous one. | `Navigator.push()` / `Navigator.pop()` |
| 17 | What is Hot Reload? | Hot Reload applies code changes quickly without restarting the application, and it usually preserves the current state. | UI colour change |
| 18 | What is Hot Restart? | Hot Restart restarts the application and resets its current state. | Counter resets to its initial value |
| 19 | What is pubspec.yaml? | `pubspec.yaml` is a configuration file used to manage dependencies, assets, fonts and project settings. | `http: ^1.0.0` |
| 20 | What is a Package? | A package is reusable code that provides additional functionality to an application. | `provider`, `dio` |
| 21 | What is an API? | An API allows different applications or systems to communicate and exchange data. | GET and POST APIs |
| 22 | What is JSON? | JSON is a lightweight data format commonly used to exchange data between an application and a server. | `{"name": "Lalit"}` |
| 23 | What is State Management? | State management is the process of managing application data and updating the UI when the data changes. | Provider, Riverpod |
| 24 | What is Provider? | Provider is a state management solution used to manage and share application state between widgets. | `context.read()` |
| 25 | What is Riverpod? | Riverpod is a state management solution used to manage application state and dependencies in a scalable way. | `ref.watch()` |
| 26 | What is a Future? | A Future represents a result that will be available later, after an asynchronous operation completes. | API response |
| 27 | What are async and await? | `async` and `await` are used to handle asynchronous operations without blocking the main execution flow. | `await fetchData()` |
| 28 | What is FutureBuilder? | FutureBuilder builds the UI based on the state and result of a Future. | Loading, Data, Error |
| 29 | What is a Stream? | A Stream provides multiple asynchronous values or events over time. | Firebase updates |
| 30 | What is ListView? | ListView is a scrollable widget used to display multiple items. | Product list |
| 31 | What is Expanded? | Expanded makes a child widget take up the remaining available space inside a Row, Column or Flex. | `Expanded(child: ...)` |
| 32 | What is Flexible? | Flexible allows a child widget to adjust its size within the available space. | `Flexible(child: ...)` |
| 33 | What is the difference between Container and SizedBox? | Container is mainly used for layout and styling, while SizedBox is mainly used for fixed sizing or spacing. | `Container()` / `SizedBox()` |
| 34 | What is Null Safety? | Null safety helps prevent null-related runtime errors by distinguishing between nullable and non-nullable variables. | `String? name;` |
| 35 | What is a Key? | A Key uniquely identifies widgets and helps Flutter preserve their state when the widget tree changes. | `ValueKey("item1")` |

## Object-Oriented Programming (OOP)

### Encapsulation

Encapsulation is the process of wrapping data (variables) and methods (functions) into a single unit (a class) and restricting direct access to some of the object's components.

### Abstraction

Abstraction is the concept of hiding the internal implementation details and showing only the essential features of an object.

### Inheritance

Inheritance is a mechanism where one class (the child) acquires the properties and behaviours of another class (the parent).

### Polymorphism

Polymorphism means "one interface, multiple behaviours", where the same method can perform different actions depending on the object.

### One-Line Answers for Interviews

- **Encapsulation:** Binding data and methods together with restricted access
- **Abstraction:** Hiding implementation and showing only functionality
- **Inheritance:** Acquiring properties from a parent class
- **Polymorphism:** One method, different behaviours

## Dart Core

### Q1. What is the difference between final and const?

`final` is assigned once, at runtime. `const` is a compile-time constant and is reused in memory.

```dart
final now = DateTime.now(); // runtime
const pi = 3.14; // compile-time
```

### Q2. How does null safety work?

Types are non-nullable by default. `?` makes a type nullable, `??` provides a default value, `!` force-unwraps (risky), and `late` is used for variables that are initialised later.

```dart
String? name;
print(name ?? 'Guest');
```

### Q3. What is the difference between Future and Stream?

A Future delivers a single value later. A Stream delivers multiple values over time (for example, chat messages).

```dart
Future<User> fetchUser() async => User.fromJson((await dio.get('/user')).data);
Stream<int> counter() async* { for (var i = 0; i < 3; i++) yield i; }
```

### Q4. How does the Dart event loop work?

Dart is single-threaded. The microtask queue runs first, then the event queue (I/O, timers and taps). `await` does not block the thread.

### Q5. When do you use isolates?

Heavy work, such as parsing a large JSON or processing images, freezes the UI if it runs on the main thread. Run it in a separate isolate instead.

```dart
final result = await Isolate.run(() => parseHugeJson(raw)); // or compute()
```

### Q6. What is the difference between a mixin, an abstract class and an interface?

An abstract class can contain partial implementation (single inheritance). A mixin is for code reuse, and several mixins can be applied. For an interface, use `implements` (you must write every method yourself).

```dart
mixin Logger { void log(String m) => print(m); }
class ApiService with Logger {}
```

### Q7. What are sealed classes and pattern matching in Dart 3?

All subtypes of a sealed class are known, so a switch over it is exhaustive. This works well for UI states.

```dart
sealed class UiState {}
class Loading extends UiState {}
class Success extends UiState { final List data; Success(this.data); }
String label(UiState s) => switch (s) { Loading() => 'Loading', Success() => 'Done' };
```

## Flutter Internals

### Q8. What are the three trees?

The Widget tree (configuration, immutable), the Element tree (the live instance of a widget, which decides rebuilds) and the RenderObject tree (layout and painting). Widgets are recreated again and again, but Elements and RenderObjects are reused, which is why Flutter is fast.

### Q9. What is the lifecycle of a StatefulWidget?

`createState` → `initState` → `didChangeDependencies` → `build` → `didUpdateWidget` (when the parent rebuilds) → `dispose`. Controllers and streams should be closed in `dispose`.

### Q10. When are Keys necessary?

When widgets of the same type are reordered, added or removed in a list, and the state must stay with the correct widget.

## Widgets and Rendering

### Q11. What is BuildContext?

BuildContext is a reference to a widget's Element, which means its location in the widget tree. It is used to look up ancestors, such as `Theme.of(context)` and `Navigator.of(context)`. Before using context after an async gap, check `mounted`.

### Q12. What is an InheritedWidget?

An InheritedWidget shares data down the widget tree and automatically rebuilds the widgets that depend on it. Provider, Theme and MediaQuery are all built on it.

### Q13. What is the benefit of const widgets?

Flutter skips const widgets during rebuilds, which improves performance.

### Q14. How does Flutter render the UI?

The pipeline is build → layout → paint → composite. The rendering engine is Skia or Impeller, which draws every pixel itself (native widgets are not used).

### Q15. What is the difference between ListView, ListView.builder and Slivers?

- `ListView` creates all its children at once.
- `ListView.builder` creates only the visible items (lazy loading, suited to large lists).
- Slivers are used for complex scrolling effects, such as a collapsing app bar combined with a list and a grid.

## State Management Approaches

### Q16. Which state management solution should you use, and when?

- **setState:** small, local state
- **Provider / Riverpod:** simple to medium apps; testable
- **BLoC / Cubit:** large apps; strict separation and predictable events and states
- **GetX:** fast development with less boilerplate, but it can lead to tight coupling and makes testing harder

### Q17. What is the difference between BLoC and Cubit?

In a Cubit, state is emitted directly by calling a method, which keeps it simple. In a BLoC, events come in and are converted into states, which makes it traceable and better suited to complex flows.

## Architecture

### Q20. What is Clean Architecture?

Clean Architecture has three layers: Presentation (UI and state), Domain (entities, use cases and repository interfaces) and Data (API, database and repository implementation). Dependencies point inward, so the business logic stays independent of the UI and the API.

### Q21. What is the difference between MVVM and MVC?

In MVC, the controller connects the view and the model. In MVVM, the ViewModel exposes the UI state and the View observes it, which makes testing easier.

### Q22. What are the repository pattern and dependency injection?

A repository hides the data source (API or database). With dependency injection (`get_it`, GetX bindings or Riverpod), dependencies are provided from outside, which makes mocking easier.

## Performance

### Q23. How do you debug jank (lag)?

Use Flutter DevTools (the Performance and Widget Rebuild tabs) and run the app in profile mode. Fixes include:

- Using const widgets
- Using `ListView.builder`
- Moving heavy work to an isolate
- Resizing and caching images
- Using `RepaintBoundary`

### Q24. How do you prevent memory leaks?

Close controllers, StreamSubscriptions and timers in `dispose`. Remove global listeners, and control the image cache for large images.

### Q25. How do you reduce the app size?

- Use `flutter build apk --split-per-abi`
- Use an App Bundle (AAB)
- Use `--obfuscate --split-debug-info`
- Remove unused packages and assets
- Compress images

## Networking and Storage

### Q26. What is the difference between http and dio?

Dio has built-in features such as interceptors, timeouts, cancel tokens, file upload and retry. A standard token-refresh pattern is also built with a Dio interceptor.

### Q27. What are the local storage options in Flutter?

- **SharedPreferences:** small key-value settings
- **Hive / Isar:** fast NoSQL databases
- **SQLite / Drift:** relational data
- **flutter_secure_storage:** tokens and passwords (Keychain / Keystore)

### Q28. How do you build an offline-first app?

Make the local database the source of truth. The UI should always display local data, while the app syncs with the API in the background. Changes made offline are queued and sent once the connection is restored.

### Q29. What do you consider when working with real-time features (WebSocket / Socket.IO)? (Based on your resume)

- Reconnection logic
- Authentication with a token
- Handling the connection when the app moves to the background
- Avoiding duplicate listeners
- Disconnecting in `dispose`

## Native Integration, Notifications and Release

### Q30. What are platform channels?

Platform channels, such as `MethodChannel`, allow communication between Dart and native code (Kotlin or Swift).

```dart
const ch = MethodChannel('app/battery');
final level = await ch.invokeMethod<int>('getBatteryLevel');
```

### Q31. How do you handle FCM push notifications? (Based on your resume)

- **Foreground:** `FirebaseMessaging.onMessage`
- **Background:** a top-level `onBackgroundMessage` function, annotated with `@pragma('vm:entry-point')`
- **Terminated state:** `getInitialMessage()`
- **Notification tap:** `onMessageOpenedApp`
- **Showing notifications in the foreground:** use a local notifications package

### Q32. How do you manage flavors and environments?

Use dev, staging and prod flavors (Android flavors and iOS schemes) or `--dart-define`. Each environment has its own base URL, keys and app ID.

## Testing and CI/CD

### Q33. What are the types of testing?

Unit tests (logic), widget tests (UI) and integration tests (complete flows). For mocking, use `mocktail` or `mockito`.

```dart
testWidgets('counter increments', (t) async {
  await t.pumpWidget(const MyApp());
  await t.tap(find.byIcon(Icons.add));
  await t.pump();
  expect(find.text('1'), findsOneWidget);
});
```

### Q34. How do you set up CI/CD?

Use GitHub Actions, Codemagic or Bitrise with this flow: `flutter analyze` → `flutter test` → build the APK / AAB / IPA → upload to the Play Store or TestFlight using Fastlane. Secrets are stored securely in the pipeline.

## Security

### Q35. How do you secure a Flutter app?

- Store tokens in `flutter_secure_storage`
- Never hardcode API keys in the code
- Use HTTPS and SSL pinning
- Use code obfuscation
- Configure Firebase security rules
- Use root / jailbreak detection where needed
- Block screenshots on sensitive screens

## Flutter Web

### Q36. What are the limitations of Flutter Web?

The initial load size is large, SEO is weak (because of canvas-based rendering), and there are some differences in text selection and browser features. Rendering is based on CanvasKit / WebAssembly. CORS must be configured on the server side; it cannot be solved from the client.

### Q37. How do you build a responsive or adaptive UI?

Use `LayoutBuilder`, `MediaQuery`, breakpoints and `Flexible` / `Expanded`, along with separate layouts for mobile, tablet and web.

## Scenario-Based Questions

### Q38. A long image list is running slowly. What will you do?

Use `ListView.builder` and `cached_network_image`, resize images to their display size, add pagination, use const widgets, and check rebuilds with DevTools.

### Q39. How do you track crashes in production?

Use Firebase Crashlytics or Sentry, hook into `FlutterError.onError` and `PlatformDispatcher.instance.onError`, and upload symbol files for release builds.

### Q40. How do you implement a force update?

Store the minimum supported version in Firebase Remote Config. On app start, compare it with the current version, and if the current version is lower, show a non-dismissible update dialog.

### Q41. Describe a challenging bug or feature you solved. (Behavioural)

Format: situation → your task → result.

Example: "In the Patanjali vendor app, live location updates were delayed. I optimised the Socket.IO reconnection and the location update frequency, which made the tracking smooth."

Use an example that you have genuinely worked on.

## Flutter Fundamentals and Layout

### Q42. What is the difference between hot reload, hot restart and full restart?

Hot reload injects the changed code and the state is preserved. Hot restart starts the app again and the state is reset. A full restart is required when native code or a plugin changes.

### Q43. What are the Flutter build modes?

- **Debug:** hot reload, slower performance
- **Profile:** performance checks and DevTools
- **Release:** optimised, final app

Performance should always be checked in profile or release mode.

### Q44. What is the difference between StatelessWidget and StatefulWidget, and what does setState do?

A `StatelessWidget` has no changing state. `setState` tells Flutter that the state has changed, so `build` runs again.

### Q45. What is the difference between Expanded and Flexible?

`Expanded` takes all the remaining space. `Flexible` takes only as much space as it needs (`fit: FlexFit.loose`).

```dart
Row(children: [Expanded(child: Text('Long text')), Icon(Icons.star)]);
```

### Q46. Why does the "unbounded height" error occur?

It occurs when a `ListView` is placed inside a `Column` without a bounded height. Fix it by wrapping the list in `Expanded` or `SizedBox(height: ...)`, or by using `shrinkWrap: true` (for short lists).

### Q47. What is the difference between SafeArea, MediaQuery and LayoutBuilder?

`SafeArea` avoids the notch and status bar. `MediaQuery` provides the screen size and device information. `LayoutBuilder` builds the layout based on the space available from the parent.

## Async and Streams

### Q48. What is a common mistake with FutureBuilder and StreamBuilder?

Writing a new call inside `future:` within `build`, which makes the API run again on every rebuild. Create the Future once in `initState`.

### Q49. What is the difference between a single-subscription stream and a broadcast stream?

A single-subscription stream allows only one listener. A broadcast stream allows multiple listeners (`StreamController.broadcast()`), for example for app-wide events.

### Q50. What is the difference between async and async*, and what is await for?

`async` returns a Future. `async*` returns a Stream (using `yield`). `await for` loops over each value of a stream.

### Q51. How do you run multiple API calls in parallel?

```dart
final results = await Future.wait([fetchUser(), fetchOrders()]);
```

### Q52. Why do you use debounce in search?

To avoid an API call on every key press. The call is made only after the user stops typing (for example, after 500 ms).

```dart
Timer? t;
void onChanged(String q) {
  t?.cancel();
  t = Timer(const Duration(milliseconds: 500), () => search(q));
}
```

## Navigation and Routing

### Q53. What is the difference between Navigator 1.0, Navigator 2.0 and go_router?

Navigator 1.0 is imperative (push and pop). Navigator 2.0 is declarative but needs a lot of boilerplate. `go_router` is better for URL-based routing, deep links and the web.

```dart
context.go('/product/42');
```

### Q54. How does deep linking work?

Android uses App Links and iOS uses Universal Links. When a link opens, the route is parsed and the correct screen is shown. Redirects are used for auth guards.

### Q55. How do you pass data between screens?

Through constructor or route arguments, by returning a result with `Navigator.pop(context, result)`, or through shared state management.

## UI and Animations

### Q56. What is the difference between implicit and explicit animations?

Implicit animations (`AnimatedContainer`, `AnimatedOpacity`) are simple: you only change a value. Explicit animations (`AnimationController`) give full control (repeat, reverse and sequences).

```dart
AnimatedContainer(duration: const Duration(milliseconds: 300), width: big ? 200 : 100);
```

### Q57. When do you use CustomPainter?

For custom charts, shapes or graphics where no ready-made widget exists. You draw inside `paint(Canvas, Size)`.

### Q58. How do you implement theming and dark mode?

Use `ThemeData` (light and dark) and `ThemeMode`. Take colours from `Theme.of(context)` instead of hardcoding them.

### Q59. How do you implement localisation (multiple languages)?

Use `flutter_localizations` and `.arb` files (intl), with `AppLocalizations.of(context)`. For right-to-left languages, pay attention to `Directionality`.

### Q60. How do you implement form validation?

Use `Form`, a `GlobalKey<FormState>` and `TextFormField(validator: ...)`, then call `_formKey.currentState!.validate()`.

## More Dart Topics

### Q61. What are extension methods and generics?

An extension adds methods to an existing class without changing it. Generics provide reusable, type-safe code.

```dart
extension Cap on String { String get cap => this[0].toUpperCase() + substring(1); }
class Box<T> { final T value; Box(this.value); }
```

### Q62. Why are immutability and Equatable or freezed important?

Keeping state immutable reduces bugs. `Equatable` provides value-based equality, so BLoC does not rebuild on an identical state. `freezed` generates `copyWith`, equality and union types.

### Q63. How do you parse JSON?

In small projects, write `fromJson` and `toJson` manually. In larger ones, use `json_serializable` or `freezed` (code generation).

```dart
factory User.fromJson(Map<String, dynamic> j) => User(id: j['id'], name: j['name']);
```

### Q64. What is the difference between == and identical(), and what is hashCode?

`==` checks value equality (and can be overridden). `identical` checks whether two references point to the same object. If you override `==`, override `hashCode` as well.

## App Lifecycle and Platform

### Q65. How do you handle the app lifecycle?

Use `WidgetsBindingObserver` and `didChangeAppLifecycleState` (resumed, paused, inactive). Tasks such as disconnecting a socket or pausing timers happen here.

### Q66. How do you run background tasks?

Use `workmanager` (periodic or one-off tasks), a foreground service (for example, live location) and FCM data messages.

### Q67. How do you handle permissions? (Based on your resume: location and camera)

Check the status with `permission_handler`. If the permission is denied, show a rationale. If it is permanently denied, offer to open the settings. Entries are required in the Android Manifest and the iOS Info.plist.

### Q68. How does Flutter compare with React Native and native development?

- **Flutter:** its own rendering engine, consistent UI, one codebase
- **React Native:** native components, JavaScript ecosystem
- **Native:** best platform integration, but two codebases

The choice depends on team skills, UI complexity and the native features required.

## Firebase (Based on Your Resume)

### Q69. What is the difference between Firestore and Realtime Database?

- **Firestore:** documents and collections, powerful queries, scalable
- **Realtime Database:** one large JSON tree, simple and low-latency, with limited queries

### Q70. Why are Firebase security rules necessary?

The Firebase config is public in a client app, so data is protected by security rules. Without rules, anyone can read or write the data.

```dart
match /users/{uid} { allow read, write: if request.auth.uid == uid; }
```

### Q71. How do you paginate in Firestore?

Use `limit()` and `startAfterDocument()` (cursor-based). Do not fetch the whole collection at once, because both cost and speed suffer.

### Q72. What is the Firebase Auth flow?

The user signs in with email, phone or Google. Listen to the login state through the `authStateChanges()` stream, and send the ID token with API calls.

## Practical and Behavioural Questions

### Q73. How do you build pagination (infinite scroll)?

Use a `ScrollController` to detect when the user is near the end of the list, then fetch the next page. Keep an `isLoading` flag to prevent duplicate calls.

```dart
if (controller.position.pixels >= controller.position.maxScrollExtent - 200 && !loading) loadMore();
```

### Q74. How do you maintain code quality and handle code reviews?

Use `flutter_lints`, consistent formatting, pull request reviews, small widgets, naming conventions and architecture documentation.

### Q75. What do you check before choosing a new package?

Likes and pub points on pub.dev, the last update date, open issues, null safety and platform support, and the maintainer's activity.

### Q76. How do you work under a tight deadline?

Decide priorities (MVP first), clarify the scope, report blockers early and break the work into small tasks.

### Q77. What is your weakness, or what do you want to learn? (Preparation for you)

Be honest and pair it with improvement. For example: "Most of my work has been with GetX. I am now working on BLoC, Riverpod and testing." This shows both honesty and growth.

### Preparation Note

The most important point for you: the following topics will very likely be asked, because they are not on your resume: **BLoC and Riverpod, testing, CI/CD, Clean Architecture and Flutter Web security.** Prepare a little on each of them. For anything you do not know, saying "I am currently reading about this" is better than saying "yes".

## Publishing on the Play Store (Android)

### Step-by-step


1. **Developer account.** Create a Google Play Console account with a one-time fee of $25.

2. **App ID and version.** Keep the `applicationId` unique (for example, `com.company.app`). In `pubspec.yaml`, set `version: 1.0.0+1`, where `+1` is the build number, which must be increased on every upload.

3. **Create a signing key.**

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Store the details in `key.properties` and connect them through `signingConfigs` in `build.gradle`. Never lose the keystore or its password, and never commit them to Git.


4. **Build the release (AAB).**

```bash
flutter build appbundle --release
```

The output is at `build/app/outputs/bundle/release/app-release.aab`. The Play Store now requires an AAB, not an APK.


5. **Create the app in Play Console.** Fill in the store listing (title, description, 512x512 icon and screenshots), content rating, privacy policy URL, Data safety form, target audience and ads declaration.

6. **Testing track.** Start with Internal testing, then Closed testing. New personal developer accounts must test with a number of testers in Closed testing for some days before going to production. This rule changes over time, so check the current requirement in Play Console.

7. **Production release.** Upload the AAB, write the release notes and submit for review (it usually takes a few hours to a few days). You can also use a staged rollout, for example starting at 10%.

## Publishing on the App Store (iOS)

### Step-by-step

**Requirements.** A Mac with Xcode, and the Apple Developer Program ($99 per year).


1. **Bundle ID and signing.** Create an App ID in the Apple Developer portal. In Xcode, select the Runner target, turn on Automatically manage signing and choose your team.

2. **Create the app in App Store Connect.** Fill in the name, bundle ID, SKU and primary language.

3. **Version and icon.** Set the version and build number from `pubspec.yaml`, and add the app icon (1024x1024).

4. **Build and upload.**

```bash
flutter build ipa --release
```

Then upload it using the Xcode Organizer or the Transporter app.


5. **TestFlight.** Test with internal or external testers.

6. **Metadata.** Add screenshots (for different device sizes), description, keywords, support URL, privacy policy and App Privacy details.

7. **Submit for Review.** Review usually takes 1 to 2 days. If the app has a login, always provide a demo account for the reviewer. If the app is rejected, read the reason, fix it and submit again.

### Play Store vs App Store

| Aspect | Play Store | App Store |
|---|---|---|
| Fee | $25 (one-time) | $99 per year |
| Build file | `.aab` | `.ipa` |
| Machine | Any | Mac required |
| Test track | Internal / Closed / Open | TestFlight |
| Review | Less strict | More strict |

## Interview Questions: Publishing

### Q78. How do you publish a Flutter app on the Play Store?

Sign the app with a keystore, build the AAB with `flutter build appbundle --release`, fill in the listing, privacy policy and Data safety form in Play Console, test on a testing track, and then roll out to production.

### Q79. What is the difference between an APK and an AAB?

An APK is a complete installable file. An AAB (Android App Bundle) is the publishing format: from it, Google Play builds a smaller APK for each device, containing only the resources that device needs. This reduces the download size.

### Q80. What is a keystore, and what happens if you lose it?

The keystore signs the app so that only you can publish updates. This is why Play App Signing is used: Google holds the actual signing key, and you hold only the upload key. If you lose the upload key, it can be reset through Google support, but losing the original app signing key causes serious problems.

### Q81. What is the difference between versionName and versionCode (build number)?

`versionName` is shown to users (1.0.0). `versionCode` is internal and must be higher than the previous one on every upload.

### Q82. What do you need to publish an iOS app?

A Mac, Xcode, an Apple Developer account, a bundle ID, certificates and a provisioning profile (Xcode handles these with automatic signing), and then an upload through App Store Connect.

### Q83. What are a certificate and a provisioning profile?

A certificate identifies who the developer is. A provisioning profile defines which devices the app can run on and which capabilities (such as push notifications) it can use.

### Q84. What is TestFlight?

TestFlight is Apple's official beta testing tool. Testers (internal or external) can test the app before it goes through review.

### Q85. What are the common reasons for App Store rejection?

- Crashes or bugs
- No demo account provided
- Missing privacy policy or App Privacy details
- Incomplete features
- Violating in-app payment rules (digital goods must use Apple's IAP)
- Login rules: if the app has social login, other login options must be considered, and an option to delete the account is required

### Q86. What do you optimise for a release build?

Use obfuscation: `flutter build appbundle --obfuscate --split-debug-info=symbols/`. This makes the code harder to reverse-engineer, and the symbol files are uploaded to Crashlytics. Also remove unused assets and packages, reduce the app size, and configure ProGuard / R8 correctly.

### Q87. How do you release for different environments (dev, staging, prod)?

Use flavors or `--dart-define` to set a different base URL, keys and app ID. Only the prod configuration goes into the release build.

### Q88. How do you release an update (hotfix)?

Increase the version and build number, build and upload. Release gradually with a staged rollout and keep an eye on Crashlytics. For a force update, keep the minimum version in Remote Config.

### Q89. What are the Data Safety form and App Privacy?

Both the Play Store and the App Store require you to declare which user data the app collects (location, contacts, analytics) and why. Giving wrong information can lead to the app being rejected or removed.

### Q90. How do you set up CI/CD for releases?

Use GitHub Actions, Codemagic or Bitrise: run the tests, build, and upload automatically to the Play Store and TestFlight using Fastlane. Secrets (keystore and API keys) are kept in the pipeline's secure storage.
''';