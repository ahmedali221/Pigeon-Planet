part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String phoneNumber;
  final String password;

  const AuthLoginRequested({required this.phoneNumber, required this.password});

  @override
  List<Object?> get props => [phoneNumber, password];
}

/// "Browse as guest" from the welcome screen.
class AuthGuestLoginRequested extends AuthEvent {
  const AuthGuestLoginRequested();
}

class AuthRegisterPersonalRequested extends AuthEvent {
  final String phoneNumber;
  final String password;
  final String country;
  final String username;
  final String? loftName;
  final String? avatarPath;
  final String? referralCode;

  const AuthRegisterPersonalRequested({
    required this.phoneNumber,
    required this.password,
    required this.country,
    required this.username,
    this.loftName,
    this.avatarPath,
    this.referralCode,
  });

  @override
  List<Object?> get props => [
    phoneNumber,
    password,
    country,
    username,
    loftName,
    avatarPath,
    referralCode,
  ];
}

class AuthRegisterProviderRequested extends AuthEvent {
  final String phoneNumber;
  final String password;
  final String country;
  final String username;
  final String loftName;
  final String currency;
  final String? avatarPath;
  final String? referralCode;

  const AuthRegisterProviderRequested({
    required this.phoneNumber,
    required this.password,
    required this.country,
    required this.username,
    required this.loftName,
    required this.currency,
    this.avatarPath,
    this.referralCode,
  });

  @override
  List<Object?> get props => [
    phoneNumber,
    password,
    country,
    username,
    loftName,
    currency,
    avatarPath,
    referralCode,
  ];
}

/// Switch active profile.
/// - [profileId] non-null → switch to a specific seller room by DB id
/// - [profileId] null → switch to customer using [newProfile] = 'Customer'
class AuthSwitchProfileRequested extends AuthEvent {
  final String? newProfile;
  final int? profileId;

  const AuthSwitchProfileRequested({this.newProfile, this.profileId})
    : assert(
        newProfile != null || profileId != null,
        'Must provide either newProfile or profileId',
      );

  @override
  List<Object?> get props => [newProfile, profileId];
}

/// Fired when a customer-profile user wants to switch to Seller.
/// Creates the seller profile if it doesn't exist, then switches.
class AuthBecomeSellerRequested extends AuthEvent {
  const AuthBecomeSellerRequested();
}

class AuthProfileSwitchFailureAcknowledged extends AuthEvent {
  const AuthProfileSwitchFailureAcknowledged();
}

/// Patches the in-memory session user's avatar after a successful photo
/// upload — the avatar shown around the app (e.g. the Home top bar) comes
/// from the JWT claim captured at login/profile-switch, which doesn't
/// refresh itself until the access token is reissued, so without this the
/// new photo wouldn't appear anywhere outside the Profile page until then.
class AuthAvatarUpdated extends AuthEvent {
  final String avatarUrl;

  const AuthAvatarUpdated(this.avatarUrl);

  @override
  List<Object?> get props => [avatarUrl];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthReset extends AuthEvent {
  const AuthReset();
}
