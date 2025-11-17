class Endpoints {
  static const String baseUrl = 'http://192.168.1.12:8080/api/v1';
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String notes = "$baseUrl/notes";
  static String noteById(String id) => "$notes/$id";
  static String shareNote(String noteId) => "$notes/$noteId/share/user";

  static String noteShares(String noteId) => "$notes/$noteId/shares";

  static String deleteShare(String shareId) => "$baseUrl/shares/$shareId";

  static String createPublicLink(String noteId) =>
      "$notes/$noteId/share/public";


  static String deletePublicLink(String linkId) =>
      "$baseUrl/public-links/$linkId";
}
