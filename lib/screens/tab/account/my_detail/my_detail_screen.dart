import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_textfield.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/auth/user_profile_model.dart';
import 'package:ecommerce_app/screens/tab/account/my_detail/my_detail_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:flutter/material.dart' hide TabController;
import 'package:get/get.dart' hide Trans;

class MyDetailScreen extends BaseScreen<MyDetailScreenController> {
  const MyDetailScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return GlobalAppBar(
      title: context.tr('account.myDetails'),
      isTitleCenter: true,
      tabType: TabType.mentors,
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final loading = controller.isLoading.value;
      final failed = controller.loadFailed.value;
      final profile = controller.profile.value;

      if (loading && profile == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (failed || profile == null) {
        return _LoadError(onRetry: controller.load);
      }

      return Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AvatarBlock(controller: controller, profile: profile),
                  const SizedBox(height: 24),
                  AuthFieldLabel(context.tr('myDetail.fullName')),
                  AppTextField(
                    hintText: context.tr('auth.signUp.fullNameHint'),
                    textController: controller.nameController,
                    keyBoardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    errorText: controller.nameError.value,
                    enabled: !controller.isSaving.value,
                    onChanged: (_) => controller.clearError(controller.nameError),
                  ),
                  const SizedBox(height: 16),
                  AuthFieldLabel(context.tr('myDetail.phone')),
                  AppTextField(
                    hintText: context.tr('auth.signUp.phoneHint'),
                    textController: controller.phoneController,
                    keyBoardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    errorText: controller.phoneError.value,
                    enabled: !controller.isSaving.value,
                    onChanged: (_) =>
                        controller.clearError(controller.phoneError),
                    onSubmmited: (_) => controller.save(),
                  ),
                  const SizedBox(height: 16),
                  AuthFieldLabel(context.tr('myDetail.email')),
                  AppTextField(
                    hintText: context.tr('myDetail.email'),
                    textController: controller.emailController,
                    readOnly: true,
                    textColor: colors.textSecondary,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('myDetail.emailReadOnly'),
                    style: context.appText.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ChangePasswordLink(onTap: controller.goToChangePassword),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: AuthSubmitButton(
              text: context.tr('myDetail.save'),
              loading: controller.isSaving.value,
              onPressed: controller.hasChanges.value ? controller.save : null,
            ),
          ),
        ],
      );
    });
  }
}

class _AvatarBlock extends StatelessWidget {
  const _AvatarBlock({required this.controller, required this.profile});

  final MyDetailScreenController controller;
  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final url = profile.avatarUrl;
    return Center(
      child: Column(
        children: [
          Semantics(
            label: context.tr('account.avatarLabel'),
            image: true,
            child: CircleAvatar(
              radius: 44,
              backgroundColor: colors.accent,
              foregroundImage: url == null ? null : NetworkImage(url),
              onForegroundImageError: url == null ? null : (error, stack) {},
              child: Text(
                profile.initial,
                style: context.appText.headlineMedium?.copyWith(
                  color: colors.onAccent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _AvatarUrlSheet.show(controller, url ?? ''),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppSizes.minTouchTarget),
              foregroundColor: colors.accent,
            ),
            icon: const Icon(Icons.photo_camera_outlined, size: AppSizes.iconSm),
            label: Text(
              context.tr('myDetail.changeAvatar'),
              style: context.appText.labelLarge?.copyWith(color: colors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordLink extends StatelessWidget {
  const _ChangePasswordLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: AppRadii.mdAll,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.lock_outline,
                  size: AppSizes.iconMd,
                  color: colors.textPrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.tr('account.changePassword'),
                    style: context.appText.titleSmall?.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: colors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small sheet with a URL field for the avatar (no image picker package).
class _AvatarUrlSheet extends StatefulWidget {
  const _AvatarUrlSheet({required this.controller, required this.initial});

  final MyDetailScreenController controller;
  final String initial;

  static Future<void> show(MyDetailScreenController controller, String url) {
    return Get.bottomSheet<void>(
      _AvatarUrlSheet(controller: controller, initial: url),
      isScrollControlled: true,
    );
  }

  @override
  State<_AvatarUrlSheet> createState() => _AvatarUrlSheetState();
}

class _AvatarUrlSheetState extends State<_AvatarUrlSheet> {
  late final TextEditingController _url = TextEditingController(
    text: widget.initial,
  );
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final error = widget.controller.avatarUrlError(_url.text);
    setState(() => _error = error);
    if (error != null) return;
    final ok = await widget.controller.saveAvatar(_url.text);
    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    final ok = await widget.controller.removeAvatar();
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasAvatar = widget.initial.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.sheetTop,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('myDetail.changeAvatar'),
                        style: context.appText.titleLarge?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.tr('checkout.close'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: colors.textPrimary),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.tr('myDetail.avatarUrlHelp'),
                        style: context.appText.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => AppTextField(
                          hintText: context.tr('myDetail.avatarUrlHint'),
                          textController: _url,
                          keyBoardType: TextInputType.url,
                          textInputAction: TextInputAction.done,
                          errorText: _error,
                          autoFocus: true,
                          enabled: !widget.controller.isSavingAvatar.value,
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                          onSubmmited: (_) => _submit(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Obx(
                        () => AuthSubmitButton(
                          text: context.tr('myDetail.saveAvatar'),
                          loading: widget.controller.isSavingAvatar.value,
                          onPressed: _submit,
                        ),
                      ),
                      if (hasAvatar) ...[
                        const SizedBox(height: 8),
                        Obx(() {
                          final busy = widget.controller.isSavingAvatar.value;
                          return SizedBox(
                            height: AppSizes.minTouchTarget,
                            child: TextButton(
                              onPressed: busy ? null : _remove,
                              style: TextButton.styleFrom(
                                foregroundColor: colors.dangerText,
                              ),
                              child: Text(
                                context.tr('myDetail.removeAvatar'),
                                style: context.appText.titleSmall?.copyWith(
                                  color: busy
                                      ? colors.textMuted
                                      : colors.dangerText,
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('myDetail.loadFailed'),
              textAlign: TextAlign.center,
              style: context.appText.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppSizes.minTouchTarget),
                foregroundColor: colors.textPrimary,
                side: BorderSide(color: colors.borderStrong),
                shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
              ),
              child: Text(context.tr('common.retry')),
            ),
          ],
        ),
      ),
    );
  }
}
