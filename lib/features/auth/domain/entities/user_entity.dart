import 'package:equatable/equatable.dart';

/// MediBudget — User Entity
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? avatarUrl;
  final String? locality;
  final bool mfaEnabled;
  final bool biometricEnabled;

  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.avatarUrl,
    this.locality,
    this.mfaEnabled = false,
    this.biometricEnabled = false,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        phone,
        avatarUrl,
        locality,
        mfaEnabled,
        biometricEnabled,
      ];
}
