class CardMakerUser {
  const CardMakerUser({required this.name, required this.email, this.uid = ''});

  final String uid;
  final String name, email;
}
