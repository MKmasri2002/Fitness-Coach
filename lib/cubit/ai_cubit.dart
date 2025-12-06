import 'package:ai_chat_boot/ai_service.dart';
import 'package:ai_chat_boot/cubit/ai_state.dart';
import 'package:ai_chat_boot/models/message_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AiCubit extends Cubit<AiState> {
  AiCubit() : super(AiInitial());
  final List<MessageModel> messages = [];

  Future<void> askAi({required String message, required Role role}) async {
    emit(AiLoading());
    if (checkMessages(message) == false) {
      return;
    }
    final isUser = role == Role.user;
    final messageModel = MessageModel(content: message, isUser: isUser);
    addMessage(messageModel);
    try {
      final response = await AiService.ask(message);
      final aiMessage = MessageModel(content: response, isUser: false);
      addMessage(aiMessage);
      emit(AiSuccess(response));
    } catch (e) {
      emit(AiFailure(e.toString()));
    }
  }

  bool checkMessages(String message) {
    if (message.isEmpty) {
      emit(EmptyMessageState());
      return false;
    }
    return true;
  }

  void addMessage(MessageModel message) {
    messages.add(message);
  }

  void clearChat() {
    messages.clear();
    emit(AiInitial());
  }
}
