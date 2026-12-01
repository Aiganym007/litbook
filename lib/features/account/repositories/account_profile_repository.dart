import '../models/user.dart';

abstract interface class AccountProfileRepository {
  Future<User> createProfile({required String name, required String email});
}
