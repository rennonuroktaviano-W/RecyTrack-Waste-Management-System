import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/resident_scope.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/resident_controller.dart';
import '../../shared/widgets/color_header.dart';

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

  void _send() {
    _controller.sendMessage(_input.text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final messages = ResidentScope.of(context).messages;
    return Column(
      children: [
        ColorHeader(
          color: AppColors.pink,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin RT 04', style: text.headlineMedium),
              Text('Dibalas jam 07.00–17.00', style: text.titleSmall),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            reverse: true,
            padding: const EdgeInsets.all(20),
            itemCount: messages.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) =>
                _Bubble(messages[messages.length - 1 - index]),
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
                  decoration: const InputDecoration(hintText: 'Tulis pesan'),
                ),
              ),
              IconButton.filled(
                onPressed: _send,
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
