import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucid_dreams/providers/image_state_providers/current_image_index_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_list_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_meta_data_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/local_image_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/ken_burns_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/image_duration_provider.dart';
import 'package:lucid_dreams/ui/author_widget.dart';
import 'package:lucid_dreams/ui/clock_widget.dart';

class ScreensaverPage extends HookConsumerWidget {
  const ScreensaverPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(localImagesProvider);
    final kenBurnsEnabled = ref.watch(kenBurnsProvider);
    final imageDuration = ref.watch(imageDurationProvider);
    final currentIndex = ref.watch(currentImageIndexProvider);
    final timerRef = useRef<Timer?>(null);
    final localImageDuration = useState(imageDuration);
    final currentImageData = ref.watch(currentImageMetaDataProvider);

    final animationController = useAnimationController(
      duration: const Duration(seconds: 90),
    );

    final scaleAnimation = useMemoized(() {
      return Tween<double>(begin: 1.0, end: 1.1).animate(
        CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
      );
    }, [animationController]);

    final offsetAnimation = useMemoized(() {
      return Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-50, -50),
      ).animate(
        CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
      );
    }, [animationController]);

    final focusNode = useFocusNode();

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusScope.of(context).requestFocus(focusNode);
      });
      return null;
    }, []);

    useEffect(() {
      if (kenBurnsEnabled) {
        animationController.repeat(reverse: true);
      } else {
        animationController.stop();
        animationController.reset();
      }
      return null;
    }, [kenBurnsEnabled]);

    useEffect(() {
      if ((timerRef.value == null || localImageDuration.value != imageDuration) && images.isNotEmpty) {
        timerRef.value?.cancel();
        timerRef.value = Timer.periodic(Duration(seconds: imageDuration), (_) {
          var timerImages = ref.read(localImagesProvider);
          ref.read(currentImageIndexProvider.notifier).update((state) => (state + 1) % timerImages.length);
        });
        localImageDuration.value = imageDuration;
      }
      return null;
    }, [imageDuration, images, currentIndex]);

    return KeyboardListener(
        focusNode: focusNode,
        autofocus: true,
        onKeyEvent: (KeyEvent event) {
          // Handle key events
          if (event is KeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.select || event.logicalKey == LogicalKeyboardKey.enter) {
              // The center D-pad button was pressed
              Navigator.pushNamed(context, '/settings');
            }
          }
        },
        child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/settings');
            },
            child: Stack(fit: StackFit.expand, children: [
              Scaffold(
                  body: images.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : AnimatedSwitcher(
                          duration: const Duration(seconds: 1),
                          switchInCurve: Curves.easeInOut,
                          switchOutCurve: Curves.easeInOut,
                          child: SizedBox(
                            key: ValueKey(images[currentIndex].path + kenBurnsEnabled.toString()),
                            width: double.infinity,
                            height: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.file(
                                  images[currentIndex],
                                  fit: BoxFit.cover,
                                ),
                                BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                  child: Container(
                                    color: Colors.black.withOpacity(0.3),
                                  ),
                                ),
                                kenBurnsEnabled
                                    ? AnimatedBuilder(
                                        animation: animationController,
                                        builder: (context, child) {
                                          return Transform(
                                            transform: Matrix4.identity()
                                              ..translate(
                                                offsetAnimation.value.dx,
                                                offsetAnimation.value.dy,
                                              )
                                              ..scale(scaleAnimation.value),
                                            child: child,
                                          );
                                        },
                                        child: Center(
                                          child: Image.file(
                                            images[currentIndex],
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: Image.file(
                                          images[currentIndex],
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                        ),
                                      ),
                                Positioned(left: 16.0, bottom: 16.0, child: AuthorWidget(imageData: currentImageData))
                              ],
                            ),
                          ),
                        )),
              const Positioned(
                right: 16.0,
                bottom: 16.0,
                child: ClockWidget(),
              ),
            ])));
  }
}
