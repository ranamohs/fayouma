part of 'widgets.dart';

class MessageInput extends StatefulWidget {
  final String tripId;
  final String driverId;
  final String driverName;
  final String passengerId;
  final String passengerName;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final ChatRepoImpl chat;
  final VoidCallback onMessageSent;

  const MessageInput({
    super.key,
    required this.tripId,
    required this.driverId,
    required this.driverName,
    required this.passengerId,
    required this.passengerName,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.chat,
    required this.onMessageSent,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  bool isSending = false;

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();

    if (text.isEmpty || isSending) return;

    setState(() {
      isSending = true;
    });

    try {
      await widget.chat.sendMessage(
        messageContent: text,
        tripId: widget.tripId,
        driverId: widget.driverId,
        driverName: widget.driverName,
        passengerId: widget.passengerId,
        passengerName: widget.passengerName,
        senderId: widget.senderId,
        senderName: widget.senderName,
        receiverId: widget.receiverId,
        receiverName: widget.receiverName,
      );

      _controller.clear();
      widget.onMessageSent();
    } catch (e) {
      SnackBarUtil.show('Error sending message: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                onFieldSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'اكتب رسالتك...',
                  hintStyle: AppStyles.styleRegular12(context).copyWith(
                    color: Colors.grey,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              child: IconButton(
                icon: isSending
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(IconsaxPlusLinear.send_2),
                onPressed: isSending ? null : _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}