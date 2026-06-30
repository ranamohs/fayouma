part of 'widgets.dart';

class ChatDate extends StatelessWidget {
  const ChatDate({
    super.key,
    required this.timestamp,
  });

  final Timestamp timestamp;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          timestamp.toDate().toDateString2(),
          style:  TextStyle(
            fontSize: 10.sp,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}