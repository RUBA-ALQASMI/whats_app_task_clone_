import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:whats_app_clone/models/chat_data_model.dart';
import 'package:whats_app_clone/models/setting_model.dart';

// نموذج داخلي بسيط لتنظيم الرسائل الصادرة والواردة
class MessageModel {
  final String text;
  final String time;
  final bool isMe; // true إذا كنت أنت المرسل، false إذا كان الطرف الآخر

  MessageModel({required this.text, required this.time, required this.isMe});
}

class ChatDetailsScreen extends StatefulWidget {
  final ChatDataModel chatData;

  const ChatDetailsScreen({Key? key, required this.chatData}) : super(key: key);

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();

  // قائمة رسائل افتراضية تظهر عند فتح المحادثة
  final List<MessageModel> _messages = [
    MessageModel(
      text: "أهلاً بك! كيف حالك اليوم؟",
      time: "2:30 م",
      isMe: false,
    ),
    MessageModel(
      text: "الحمد لله، بخير. أود الاستفسار عن التكليف البرمجي.",
      time: "2:31 م",
      isMe: true,
    ),
    MessageModel(
      text: "بالتأكيد تفضل، الأكواد أصبحت جاهزة ومتناسقة تماماً.",
      time: "2:32 م",
      isMe: false,
    ),
  ];

  // دالة إرسال الرسالة وإضافتها حياً إلى القائمة
  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      setState(() {
        _messages.add(
          MessageModel(
            text: _messageController.text.trim(),
            time: "${DateTime.now().hour}:${DateTime.now().minute}",
            isMe: true, // الرسالة صادرة منك
          ),
        );
        _messageController.clear(); // تفريغ الحقل بعد الإرسال
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // جلب بياناتك (أنت كمرسل) من الـ SettingModel
    final mySettings = Provider.of<SettingModel>(context);

    return Scaffold(
      backgroundColor: const Color(
        0xFF0F0F0F,
      ), // خلفية داكنة جداً مثل واتساب الحقيقي
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F1F1F),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        // تخصيص شريط العنوان لعرض بيانات الطرف الآخر والاتجاه
        title: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: AssetImage(widget.chatData.imagePath),
                radius: 20,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chatData.name, // اسم الشخص الآخر من القائمة
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "متصل الآن",
                    style: TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.video_call), onPressed: () {}),
          IconButton(icon: const Icon(Icons.call), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // 1. عرض قائمة الرسائل المتبادلة
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message, mySettings);
              },
            ),
          ),

          // 2. شريط إدخال وإرسال الرسائل السفلي
          _buildMessageInput(),
        ],
      ),
    );
  }

  // ودجت بناء فقاعة الرسالة (Message Bubble) بتصميم متناسق ومحاذة صحيحة
  Widget _buildMessageBubble(MessageModel message, SettingModel mySettings) {
    return Align(
      // محاذاة لليمين إذا كانت رسالتك، ولليسار إذا كانت من الطرف الآخر
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          // اللون الأخضر التقليدي لواتساب لرسائلك، والرمادي لرسائل الطرف الآخر
          color: message.isMe
              ? const Color(0xFF128C7E)
              : const Color(0xFF252525),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(message.isMe ? 12 : 0),
            bottomRight: Radius.circular(message.isMe ? 0 : 12),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  message.time,
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
                if (message.isMe) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all,
                    size: 14,
                    color: Colors.blue,
                  ), // علامة قراءة الرسالة
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ودجت حقل النص وأزرار الملحقات والإرسال
  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: const Color(0xFF1F1F1F),
      child: SafeArea(
        child: Row(
          children: [
            // زر الإرسال الدائري الأخضر
            GestureDetector(
              onTap: _sendMessage,
              child: const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFF075E54),
                child: Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 8),
            // حقل الكتابة وإضافة الملحقات
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2D2D),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.camera_alt, color: Colors.white54),
                    const SizedBox(width: 8),
                    const Icon(Icons.attach_file, color: Colors.white54),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: const TextStyle(color: Colors.white),
                        textDirection:
                            TextDirection.rtl, // الكتابة بالاتجاه العربي
                        decoration: const InputDecoration(
                          hintText: "مراسلة...",
                          hintStyle: TextStyle(color: Colors.white30),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.sentiment_satisfied_alt_outlined,
                      color: Colors.white54,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
