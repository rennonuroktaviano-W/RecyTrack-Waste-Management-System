import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/resident_controller.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/motion.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _input = TextEditingController();
  late final ResidentController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ResidentScope.read(context)..addListener(_applyDraft);
    _input.text = _controller.chatDraft;
  }

  @override
  void dispose() {
    _controller.removeListener(_applyDraft);
    _input.dispose();
    super.dispose();
  }

  /// Mengisi kolom pesan saat warga melapor dari layar lain.
  void _applyDraft() {
    final draft = _controller.chatDraft;
    if (draft.isEmpty) return;
    _controller.chatDraft = '';
    _input.text = draft;
  }

  Future<void> _send() async {
    final message = _input.text;
    if (message.trim().isEmpty) return;
    final sent = await runAction(
      context,
      () => _controller.sendMessage(message),
    );
    if (sent && mounted) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final controller = ResidentScope.of(context);
    final messages = controller.data.messages;
    return Column(
      children: [
        ColorHeader(
          color: AppColors.pink,
          child: Text(
            ['Admin', ?controller.data.area].join(' '),
            style: text.headlineMedium,
          ),
        ),
        Expanded(
          child: ListView.separated(
            reverse: true,
            padding: const EdgeInsets.all(20),
            itemCount: messages.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            // Kunci memakai urutan dari pesan pertama, jadi saat ada pesan baru
            // hanya balon baru yang bergerak.
            findItemIndexCallback: (key) =>
                messages.length - 1 - (key as ValueKey<int>).value,
            itemBuilder: (_, index) {
              final position = messages.length - 1 - index;
              final message = messages[position];
              return Entrance(
                key: ValueKey(position),
                offset: Offset(message.fromResident ? 40 : -40, 12),
                scale: 0.9,
                child: _Bubble(message),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('message'),
                  controller: _input,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    hintText: 'Tulis pesan',
                    counterText: '',
                  ),
                ),
              ),
              IconButton.filled(
                onPressed: controller.isBusy ? null : _send,
                tooltip: 'Kirim',
                icon: const Icon(Icons.arrow_forward),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.fromResident;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: mine ? AppColors.blue : AppColors.palePink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message.text,
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: mine ? Colors.white : AppColors.ink),
        ),
      ),
    );
  }
}
