part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
}

class ProfileStarted extends ProfileEvent {
  final String profileType; // 'Seller' | 'Customer'
  const ProfileStarted(this.profileType);
  @override
  List<Object?> get props => [profileType];
}

class ProfileUpdateRequested extends ProfileEvent {
  final ProfileModel profile;
  const ProfileUpdateRequested(this.profile);
  @override
  List<Object?> get props => [profile];
}

class ProfileDeleteRequested extends ProfileEvent {
  final ProfileModel profile;
  const ProfileDeleteRequested(this.profile);
  @override
  List<Object?> get props => [profile];
}

class ProfileRoomsLoadRequested extends ProfileEvent {
  const ProfileRoomsLoadRequested();
  @override
  List<Object?> get props => [];
}

class ProfileCreateRoomRequested extends ProfileEvent {
  final String nickname;
  final String country;
  final String currency;
  const ProfileCreateRoomRequested({
    required this.nickname,
    required this.country,
    required this.currency,
  });
  @override
  List<Object?> get props => [nickname, country, currency];
}

class ProfilePhotoUpdateRequested extends ProfileEvent {
  final int profileId;
  final String profileType;
  final String filePath;
  const ProfilePhotoUpdateRequested({
    required this.profileId,
    required this.profileType,
    required this.filePath,
  });
  @override
  List<Object?> get props => [profileId, profileType, filePath];
}

class ProfilePhoneUpdateRequested extends ProfileEvent {
  final String phoneNumber;
  const ProfilePhoneUpdateRequested(this.phoneNumber);
  @override
  List<Object?> get props => [phoneNumber];
}
