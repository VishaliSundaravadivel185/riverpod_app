// ignore_for_file: avoid_print, camel_case_types, unused_result

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final nameProvider = Provider<String>((ref) => "Vishali");
final countProvider = StateProvider<int>((ref) => 0);
final numValue = StateProvider<int>((ref) => 10);
final timeProvider = Provider<String>((ref) {
  return DateTime.now().toString();
});
final randomNumberProvider = FutureProvider<int>((ref) async {
  await Future.delayed(Duration(seconds: 1));
  return DateTime.now().millisecond;
});
final demoProvider = Provider<String>((ref) {
  ref.onDispose(() {
    print("Provider is being disposed");
  });
  return "Hello, Riverpod!";
});

class CounterNotifier extends StateNotifier<int> {
  CounterNotifier() : super(0);
  void inc() => state++;
}

final counterNotifierProvider = StateNotifierProvider<CounterNotifier, int>((
  ref,
) {
  return CounterNotifier();
});

void main() {
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: refOnDispose(),
    );
  }
}

class MyHomePage extends ConsumerWidget {
  // consumer widget in stateless widget, ref.watch method is used in build method,
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(nameProvider);
    return Scaffold(
      body: Center(
        child: Text(
          "Welcome $name!",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ),
    );
  }
}

class SecondMethod extends StatelessWidget {
  //ref.watch method used in inside the consumer widget, which is a child of the stateless widget
  const SecondMethod({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Consumer(
          builder: (context, ref, child) {
            final getName = ref.watch(nameProvider);
            return Text(
              "Hi $getName!",
              style: TextStyle(color: Colors.green, fontSize: 25),
            );
          },
        ),
      ),
    );
  }
}

class ThirdMethod extends ConsumerStatefulWidget {
  //ref.read method used in the initState method of the stateful widget, and ref.watch method used in the build method of the stateful widget
  const ThirdMethod({super.key});

  @override
  ConsumerState<ThirdMethod> createState() => _ThirdMethodState();
}

class _ThirdMethodState extends ConsumerState<ThirdMethod> {
  
  @override
  void initState() {
    super.initState();
    final getName = ref.read(
      nameProvider,
    ); //  using ref.read to access the provider in the flutter life cycle method
    print("Helloooooooooooooooooooooooooooooo $getName!");
  }

  @override
  Widget build(BuildContext context) {
    final putName = ref.watch(
      nameProvider,
    ); //using ref.watch to access the provider in the build method
    return Scaffold(
      body: Center(
        child: Text(
          "Hello $putName!",
          style: TextStyle(color: Colors.red, fontSize: 25),
        ),
      ),
    );
  }
}

class ListenExample extends ConsumerStatefulWidget {
  //ref.listen method used in the build method of the stateful widget to listen to the changes in the provider and print the previous and next value of the provider
  const ListenExample({super.key});

  @override
  ConsumerState<ListenExample> createState() => _ListenExampleState();
}

class _ListenExampleState extends ConsumerState<ListenExample> {
  @override
  Widget build(BuildContext context) {
    ref.listen<int>(countProvider, (previous, next) {
      print("Value changed from $previous to $next");
    });
    final count = ref.watch(countProvider);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Count: $count"),
            ElevatedButton(
              onPressed: () {
                ref.read(countProvider.notifier).state++;
              },
              child: Text("Increase"),
            ),
          ],
        ),
      ),
    );
  }
}

class refReadMethod extends ConsumerWidget {
  //ref.read method used in the onPressed method of the button to update the value of the provider, and ref.watch method used in the build method to read the value of the provider and print it
  const refReadMethod({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(numValue);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Count: $value"),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(numValue.notifier)
                    .state++; // using ref.read to update the value of the provider
                print("Value read from provider: $value");
              },
              child: Text("Read Provider Value"),
            ),
          ],
        ),
      ),
    );
  }
}

class watchNotifierProvider extends ConsumerWidget {
  //ref.watch method used to watch the state of the StateNotifierProvider and ref.watch method used to watch the notifier of the StateNotifierProvider to call the inc method of the CounterNotifier class
  const watchNotifierProvider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(counterNotifierProvider);
    final controller = ref.watch(counterNotifierProvider.notifier);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Value: $value"),
            ElevatedButton(onPressed: controller.inc, child: Text("Add")),
          ],
        ),
      ),
    );
  }
}

class refRefreshMethod extends ConsumerWidget {
  //ref.refresh method used in the onPressed method of the button to refresh the value of the provider, and ref.watch method used in the build method to read the value of the provider and print it
  const refRefreshMethod({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newTime = ref.watch(timeProvider);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Current Time: $newTime"),
            ElevatedButton(
              onPressed: () {
                ref.refresh(
                  timeProvider,
                ); // using ref.refresh to refresh the value of the provider and print the new value
              },
              child: Text("Refresh Time Provider"),
            ),
          ],
        ),
      ),
    );
  }
}

class refInvalidateMethod extends ConsumerWidget {
  //ref.invalidate method used in the onPressed method of the button to invalidate the value of the provider, and ref.watch method used in the build method to read the value of the provider and print it
  const refInvalidateMethod({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final number = ref.watch(randomNumberProvider);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            number.when(
              data: (value) => Text("Random: $value"),
              loading: () => CircularProgressIndicator(),
              error: (e, _) => Text("Error"),
            ),
            ElevatedButton(
              onPressed: () => ref.invalidate(randomNumberProvider),
              child: Text("Reset Provider"),
            ),
          ],
        ),
      ),
    );
  }
}

class refOnDispose extends ConsumerWidget {
  const refOnDispose({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(demoProvider);
    return Scaffold(body: Center(child: Text(message)));
  }
}
