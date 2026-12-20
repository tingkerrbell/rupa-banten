import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../controller/chat_room_controller.dart';
import 'widgets/chat_bubble.dart';

class ChatRoomView extends GetView<ChatRoomController> {
  const ChatRoomView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivoryCream,
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          switch (controller.status.value) {
            case ChatRoomStatus.loading:
              return const _LoadingState();
            case ChatRoomStatus.error:
              return _ErrorState(
                message: controller.loadError.value,
                onRetry: controller.retry,
              );
            case ChatRoomStatus.ready:
              return _ReadyState(controller: controller);
          }
        }),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.heritageBrown),
          const SizedBox(height: 16),
          Text(
            'Memuat percakapan…',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.mutedBrown,
            ),
            const SizedBox(height: 16),
            Text(
              'Percakapan gagal dibuka',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadyState extends StatelessWidget {
  const _ReadyState({required this.controller});

  final ChatRoomController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(() {
          final error = controller.messagesError.value;
          if (error == null) return const SizedBox.shrink();
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.error.withValues(alpha: 0.08),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 16,
                  color: AppColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    error,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontSize: 12, color: AppColors.charcoal),
                  ),
                ),
              ],
            ),
          );
        }),
        Expanded(
          child: Obx(() {
            final messages = controller.messages;
            if (messages.isEmpty) {
              return const _EmptyMessages();
            }
            return ListView.builder(
              reverse: true,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return Padding(
                  key: ValueKey(message.id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ChatBubble(
                    message: message,
                    isMine: controller.isMine(message),
                  ),
                );
              },
            );
          }),
        ),
        _InputBar(controller: controller),
      ],
    );
  }
}

class _EmptyMessages extends StatelessWidget {
  const _EmptyMessages();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              size: 56,
              color: AppColors.mutedBrown,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada pesan',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Kirim pesan pertama untuk memulai percakapan.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller});

  final ChatRoomController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(top: BorderSide(color: AppColors.borderSand)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() {
            final error = controller.sendError.value;
            if (error == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 16,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      error,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontSize: 12, color: AppColors.error),
                    ),
                  ),
                ],
              ),
            );
          }),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller.inputController,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: ChatRoomController.maxTextLength,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan…',
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.ivoryCream,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.borderSand),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.borderSand),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: AppColors.heritageBrown,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Obx(() {
                final canSend = controller.canSend;
                final sending = controller.isSending.value;
                return IconButton.filled(
                  onPressed: canSend ? controller.send : null,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.heritageBrown,
                    foregroundColor: AppColors.softWhite,
                    disabledBackgroundColor: AppColors.heritageBrown.withValues(
                      alpha: 0.4,
                    ),
                    minimumSize: const Size(48, 48),
                  ),
                  icon: sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.softWhite,
                          ),
                        )
                      : const Icon(Icons.send),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}
