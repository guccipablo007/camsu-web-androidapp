class Announcement {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final String authorId;
  final String authorName;
  final bool isPublic; // Public or Group specific

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.authorId,
    required this.authorName,
    this.isPublic = true,
  });
}
