// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Train with your gym, at your pace.';

  @override
  String get startupBody =>
      'The visual foundation is ready. Member and admin screens will be added in the next steps.';

  @override
  String get themeModeLabel => 'Appearance';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeModeSystemHint => 'Follows the device theme';

  @override
  String get designGalleryTitle => 'Design gallery';

  @override
  String get designGallerySubtitle =>
      'Base components in light and dark themes.';

  @override
  String get designSectionBrand => 'Brand';

  @override
  String get designSectionButtons => 'Buttons';

  @override
  String get designSectionFields => 'Fields';

  @override
  String get designSectionCards => 'Cards and levels';

  @override
  String get designSectionFeedback => 'States';

  @override
  String get designSectionNavigation => 'Navigation';

  @override
  String get designSectionTheme => 'Theme';

  @override
  String get primaryAction => 'Continue';

  @override
  String get secondaryAction => 'Cancel';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Enter the email your gym used to register you';

  @override
  String get emailHelper => 'Use the email assigned by your gym.';

  @override
  String get emailError => 'Enter a valid email.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHelper => 'At least 8 characters.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get sampleCardTitle => 'Upper body routine';

  @override
  String get sampleCardBody =>
      'Warm-up, strength, and cool-down. Designed for 45 minutes.';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get emptyTitle => 'No routines yet';

  @override
  String get emptyMessage =>
      'When your gym publishes routines, they will show up here.';

  @override
  String get emptyAction => 'Refresh';

  @override
  String get errorTitle => 'We could not load this information';

  @override
  String get errorMessage => 'Check your connection and try again.';

  @override
  String get retryAction => 'Retry';

  @override
  String get loadingLabel => 'Loading content';

  @override
  String get sectionAction => 'See all';

  @override
  String get navHome => 'Home';

  @override
  String get navRoutines => 'Routines';

  @override
  String get navMeetups => 'Meetups';

  @override
  String get navProfile => 'Profile';

  @override
  String get themePreviewLight => 'Light theme';

  @override
  String get themePreviewDark => 'Dark theme';

  @override
  String get disabledLabel => 'Disabled';

  @override
  String get loadingButton => 'Saving';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Use the email your gym used to register you.';

  @override
  String get loginAction => 'Sign in';

  @override
  String get forgotPasswordAction => 'Forgot my password';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordBody =>
      'We will send a link if the email is registered. For security we do not confirm whether it exists.';

  @override
  String get sendResetAction => 'Send link';

  @override
  String get backToLoginAction => 'Back to sign in';

  @override
  String get createPasswordTitle => 'Create your password';

  @override
  String get createPasswordBody =>
      'This is your first sign-in. Choose a new password before continuing.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordHelper =>
      'At least 10 characters, with a reasonable mix.';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get savePasswordAction => 'Save password';

  @override
  String get passwordStrengthEmpty => 'Enter a password';

  @override
  String get passwordStrengthWeak => 'Strength: weak';

  @override
  String get passwordStrengthMedium => 'Strength: medium';

  @override
  String get passwordStrengthStrong => 'Strength: strong';

  @override
  String get gymSelectorTitle => 'Which gym do you want to enter?';

  @override
  String get noGymTitle => 'No active gym';

  @override
  String get noGymMessage =>
      'Your account has no active membership. Ask the front desk for help.';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleMember => 'Member';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get signOutAction => 'Sign out';

  @override
  String get memberHomeTitle => 'Your training space';

  @override
  String get memberHomeBody =>
      'Soon you will log workouts, see routines, and join meetups.';

  @override
  String get createMemberAction => 'Add member';

  @override
  String get createMemberTitle => 'New member';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get initialPasswordLabel => 'Initial password (optional)';

  @override
  String get initialPasswordHelper =>
      'If you leave it empty, the app generates a secure one.';

  @override
  String get initialPasswordOnce =>
      'Share this password only once. It will not be shown again.';

  @override
  String get noMembersTitle => 'No members yet';

  @override
  String get noMembersMessage =>
      'When you add someone, they will appear in this list.';

  @override
  String get backAction => 'Back';

  @override
  String get routineSearchLabel => 'Search';

  @override
  String get routineSearchHint => 'Title, goal, or description';

  @override
  String get filterAll => 'All';

  @override
  String get filterAllGoals => 'All goals';

  @override
  String get filterAllDurations => 'Any duration';

  @override
  String get durationUpTo40 => 'Up to 40 min';

  @override
  String get duration41to50 => '41 to 50 min';

  @override
  String get duration51to60 => '51 to 60 min';

  @override
  String get durationOver60 => 'Over 60 min';

  @override
  String get goalStrength => 'Strength';

  @override
  String get goalHypertrophy => 'Hypertrophy';

  @override
  String get goalEndurance => 'Endurance';

  @override
  String get goalFatLoss => 'Fat loss';

  @override
  String routineMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String routineExerciseCount(int count) {
    return '$count exercises';
  }

  @override
  String get routineFilterEmpty => 'No routines match those filters.';

  @override
  String get routineDetailTitle => 'Routine';

  @override
  String get routineTitleLabel => 'Title';

  @override
  String get routineDescriptionLabel => 'Description';

  @override
  String routineExerciseMeta(int sets, int reps, int rest) {
    return '$sets sets · $reps reps · ${rest}s rest';
  }

  @override
  String get startWorkoutAction => 'Start workout';

  @override
  String get saveAsMineAction => 'Save as my routine';

  @override
  String get editRoutineAction => 'Edit my routine';

  @override
  String get saveRoutineAction => 'Save changes';

  @override
  String get workoutStarted => 'Workout started.';

  @override
  String get routineSaved => 'Your routine was updated.';

  @override
  String get exerciseDetailTitle => 'Exercise';

  @override
  String get exerciseMuscleLabel => 'Muscle';

  @override
  String get exerciseEquipmentLabel => 'Equipment';

  @override
  String get exerciseNoEquipment => 'No equipment';

  @override
  String get exerciseVideoLabel => 'Video';

  @override
  String get exerciseNoMedia => 'This exercise has no video or image.';

  @override
  String get exerciseMediaError => 'We could not show the image.';

  @override
  String get decreaseSets => 'Remove one set';

  @override
  String get increaseSets => 'Add one set';

  @override
  String get myLevelLabel => 'My level';

  @override
  String get myLevelHelper => 'We use your level to sort the gym routines.';

  @override
  String get myLevelUnset => 'Not set';
}
