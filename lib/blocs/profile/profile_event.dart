import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {}

class SwitchTab extends ProfileEvent {
  final int tabIndex;
  const SwitchTab(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}
