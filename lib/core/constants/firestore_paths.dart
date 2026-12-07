/// Caminhos de coleções e subcoleções no Cloud Firestore.
abstract final class FirestorePaths {
  static const String exercises = 'exercise';
  static const String users = 'user';
  static const String workoutListsSubcollection = 'workout_lists';
  static const String sessionsSubcollection = 'sessions';

  static String userDoc(String uid) => '$users/$uid';
  static String userWorkoutLists(String uid) =>
      '$users/$uid/$workoutListsSubcollection';
  static String userWorkoutListDoc(String uid, String listId) =>
      '$users/$uid/$workoutListsSubcollection/$listId';
  static String userSessions(String uid) =>
      '$users/$uid/$sessionsSubcollection';
  static String userSessionDoc(String uid, String sessionId) =>
      '$users/$uid/$sessionsSubcollection/$sessionId';
}
