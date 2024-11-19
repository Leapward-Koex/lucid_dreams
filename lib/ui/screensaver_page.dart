import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucid_dreams/providers/image_manager.dart';
import 'package:lucid_dreams/providers/ken_burns_provider.dart';
import 'dart:io';
import 'dart:async';

class ScreensaverPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagesFuture = ref.watch(localImagesProvider);
    final currentIndex = useState(0);
    final kenBurnsEnabled = ref.watch(kenBurnsProvider);

    // Animation controllers for Ken Burns effect
    final animationController = useAnimationController(
      duration: Duration(seconds: 1),
    );
    final scaleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );
    final offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(-50, -50),
    ).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    useEffect(() {
      Timer? timer;

      if (imagesFuture.hasValue && imagesFuture.value!.isNotEmpty) {
        timer = Timer.periodic(Duration(seconds: 20), (_) {
          currentIndex.value =
              (currentIndex.value + 1) % imagesFuture.value!.length;
        });
      }

      if (kenBurnsEnabled) {
        animationController.repeat(reverse: true);
      } else {
        animationController.reset();
      }

      return () {
        timer?.cancel();
        animationController.stop();
      };
    }, [imagesFuture.value, kenBurnsEnabled]);

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/settings');
      },
      child: Scaffold(
        body: imagesFuture.when(
          data: (images) {
            if (images.isEmpty) {
              return Center(child: Text('No images available'));
            }
            return AnimatedSwitcher(
              duration: Duration(seconds: 1),
              switchInCurve: Curves.easeIn,
              switchOutCurve: Curves.easeOut,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              child: Container(
                key: ValueKey(images[currentIndex.value].path +
                    kenBurnsEnabled.toString()),
                width: double.infinity,
                height: double.infinity,
                child: kenBurnsEnabled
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
                        child: Image.file(
                          images[currentIndex.value],
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.file(
                        images[currentIndex.value],
                        fit: BoxFit.cover,
                      ),
              ),
            );
          },
          loading: () => Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error loading images')),
        ),
      ),
    );
  }
}
