import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_color.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/screens/tab/account/customer_service/customer_service_screen_controller.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerServiceScreen
    extends BaseScreen<CustomerServiceScreenController> {
  const CustomerServiceScreen({super.key});

  ChatTheme _chatTheme() {
    final base = ChatTheme.light(fontFamily: 'Pretendard');
    return base.copyWith(
      colors: base.colors.copyWith(
        // Sent messages -> black bubble
        primary: const Color(0xFF101010),
        onPrimary: Colors.white,
        // Received messages -> light gray bubble
        surface: Colors.white,
        onSurface: const Color(0xFF101010),
        surfaceContainer: const Color(0xFFF1F1F1),
        surfaceContainerLow: const Color(0xFFF6F6F6),
        surfaceContainerHigh: const Color(0xFFEDEDED),
      ),
      shape: const BorderRadius.all(Radius.circular(12)),
    );
  }

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return AppBar(
      title: AppText(
        text: context.tr('customerService.title'),
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.gray900,
      ),
      centerTitle: true,
      backgroundColor: AppColors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        onPressed: () => Get.back(),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
      ),
      actions: [
        IconButton(
          tooltip: tr('customerService.call'),
          onPressed: () {},
          icon: const Icon(Icons.phone_outlined, color: Colors.black),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: Color(0xFFEDEDED)),
      ),
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Chat(
            currentUserId: controller.me.id,
            resolveUser: controller.resolveUser,
            chatController: controller.chatController,
            theme: _chatTheme(),
            onMessageSend: controller.onSend,
            builders: Builders(
              // The package Composer builds its TextField from the material_ui
              // package, which cannot see this app's Material ancestor and
              // throws "No Material widget found". Use an app composer below
              // the chat instead.
              composerBuilder: (context) => const SizedBox.shrink(),
              systemMessageBuilder:
                  (
                    context,
                    message,
                    index, {
                    required isSentByMe,
                    groupStatus,
                  }) {
                    return Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gray100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.gray200),
                        ),
                        child: AppText(
                          text: message.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.gray600,
                        ),
                      ),
                    );
                  },
            ),
          ),
        ),
        _ChatComposer(onSend: controller.onSend),
      ],
    );
  }
}

class _ChatComposer extends StatefulWidget {
  const _ChatComposer({required this.onSend});

  final Future<void> Function(String text) onSend;

  @override
  State<_ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<_ChatComposer> {
  final TextEditingController _text = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      final hasText = _text.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final value = _text.text.trim();
    if (value.isEmpty) return;
    _text.clear();
    await widget.onSend(value);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(top: BorderSide(color: Color(0xFFEDEDED))),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                style: TextStyle(color: AppColors.gray900, fontSize: 15),
                decoration: InputDecoration(
                  hintText: tr('customerService.inputHint'),
                  hintStyle: TextStyle(color: AppColors.gray400),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.mdAll,
                    borderSide: BorderSide(color: AppColors.gray200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadii.mdAll,
                    borderSide: BorderSide(color: AppColors.gray200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadii.mdAll,
                    borderSide: BorderSide(color: AppColors.gray900),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: tr('customerService.send'),
              onPressed: _hasText ? _send : null,
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTouchTarget,
                minHeight: AppSizes.minTouchTarget,
              ),
              icon: Icon(
                Icons.send_rounded,
                color: _hasText ? AppColors.gray900 : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
