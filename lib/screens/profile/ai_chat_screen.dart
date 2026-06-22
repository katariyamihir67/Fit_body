import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({Key? key}) : super(key: key);

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [
    ChatMessage(text: 'Hello! I am your AI Fitness Coach. How can I help you today? Ask me about workouts, diets, or app support!', isUser: false),
  ];
  bool _isTyping = false;

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;
    
    final userText = _controller.text.trim();
    setState(() {
      _messages.add(ChatMessage(text: userText, isUser: true));
      _controller.clear();
      _isTyping = true;
    });

    // Simulate AI network delay
    await Future.delayed(const Duration(seconds: 2));

    final aiResponse = _generateAIResponse(userText.toLowerCase());

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add(ChatMessage(text: aiResponse, isUser: false));
      });
    }
  }

  String _generateAIResponse(String input) {
    if (input.contains('weight') || input.contains('lose') || input.contains('fat')) {
      return 'To lose weight effectively, you must be in a caloric deficit. Focus on a high-protein diet, and aim for at least 3 days of cardio or HIIT training. Make sure you log your meals in the Nutrition tab!';
    } else if (input.contains('muscle') || input.contains('gain') || input.contains('bulk')) {
      return 'Building muscle requires a caloric surplus and progressive overload. Eat 1.6-2.2g of protein per kg of bodyweight, and focus on heavy compound lifts (squats, deadlifts, bench press).';
    } else if (input.contains('diet') || input.contains('food') || input.contains('nutrition') || input.contains('eat')) {
      return 'Nutrition is 80% of the battle! Ensure you hit your protein goals, eat plenty of complex carbs for energy, and healthy fats for hormone regulation. You can track your calories right here in the app.';
    } else if (input.contains('hello') || input.contains('hi') || input.contains('hey')) {
      return 'Hi there! Ready to crush your goals today? Let me know if you need specific advice on your workout plan or diet.';
    } else if (input.contains('password') || input.contains('account') || input.contains('help')) {
      return 'For app support, you can go to your Profile > Privacy & Security to reset your password. You can also reach our real human team via the Email or Phone buttons on the previous screen.';
    } else {
      return 'That\'s a great question! While I am a simulated local AI Coach, I suggest staying consistent with your workouts and tracking your calories daily. Can I help you with specific diet or exercise tips?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.smart_toy_outlined, color: AppColors.primary),
            SizedBox(width: 8),
            Text('AI Coach'),
          ],
        ),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildMessageBubble(msg);
              },
            ),
          ),
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('AI Coach is typing...', style: TextStyle(color: AppColors.primary, fontStyle: FontStyle.italic)),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: const BoxDecoration(
              color: AppColors.surfaceHighlight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Ask me anything...',
                        hintStyle: const TextStyle(color: AppColors.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(16.0),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: msg.isUser ? AppColors.primary : AppColors.surfaceHighlight,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: msg.isUser ? const Radius.circular(20) : Radius.zero,
            bottomRight: msg.isUser ? Radius.zero : const Radius.circular(20),
          ),
        ),
        child: Text(
          msg.text,
          style: TextStyle(
            color: msg.isUser ? Colors.black : Colors.white,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
