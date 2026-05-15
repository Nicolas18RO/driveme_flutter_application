/// Entidad de dominio mínima para el hilo de conversación (extensible).
class ChatEntity {
  const ChatEntity({
    required this.id,
    required this.text,
    required this.isFromUser,
  });

  final String id;
  final String text;
  final bool isFromUser;
}
