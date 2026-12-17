import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

@immutable
abstract class BaseScreen<T extends GetxController> extends GetView<T> {
  const BaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HookBuilder(
      builder: (context) {
        /// Screen lifecycle
        useEffect(() {
          onInit(context);
          return () => onDispose(context);
        }, []);

        // Limit the screen width on web
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 770),
          child: Scaffold(
            extendBody: extendBody,
            extendBodyBehindAppBar: extendBodyBehindAppBar,
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            appBar: buildAppBar(context),
            body: wrapWithSafeArea
                ? SafeArea(
                    top: setTopSafeArea,
                    bottom: setBottomSafeArea,
                    child: buildBody(context),
                  )
                : buildBody(context),
            backgroundColor:
                backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
            bottomNavigationBar: buildBottomNavigationBar(context),
            floatingActionButtonLocation: floatingActionButtonLocation,
            floatingActionButton: buildFloatingActionButton,
          ),
        );
      },
    );
  }

  /// App bar configuration
  @protected
  PreferredSizeWidget? buildAppBar(BuildContext context) => null;

  /// Body configuration
  @protected
  Widget buildBody(BuildContext context);

  /// Bottom navigation bar configuration
  @protected
  Widget? buildBottomNavigationBar(BuildContext context) => null;

  /// Floating action button location
  @protected
  FloatingActionButtonLocation? get floatingActionButtonLocation => null;

  /// Floating action button configuration
  @protected
  Widget? get buildFloatingActionButton => null;

  /// Screen background colour
  @protected
  Color? get backgroundColor => null;

  /// Resize the screen when the keyboard appears
  @protected
  bool get resizeToAvoidBottomInset => true;

  /// Extend body setting
  @protected
  bool get extendBody => false;

  /// Whether the body can extend behind the app bar
  @protected
  bool get extendBodyBehindAppBar => false;

  /// Whether to use SafeArea
  @protected
  bool get wrapWithSafeArea => true;

  /// SafeArea top setting
  @protected
  bool get setTopSafeArea => true;

  /// SafeArea bottom setting
  @protected
  bool get setBottomSafeArea => true;

  /// View model
  @protected
  T get viewModel => controller;

  /// Called when the screen is created
  @protected
  void onInit(BuildContext context) {}

  /// Called when the screen is disposed
  @protected
  void onDispose(BuildContext context) {}

  /// Check that the controller is initialized
  @protected
  void checkControllerReady() {
    assert(
      Get.isRegistered<T>(),
      'GetX: controller $T is not initialized. Call Get.put<$T>() before showing $runtimeType.',
    );
  }
}
