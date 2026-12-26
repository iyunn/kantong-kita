// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kantong Kita';

  @override
  String get signInEmailLabel => 'Email';

  @override
  String get signInPasswordLabel => 'Password';

  @override
  String get signInShowPassword => 'Show password';

  @override
  String get signInHidePassword => 'Hide password';

  @override
  String get signInSubmit => 'Sign in';

  @override
  String get signInEmailRequired => 'Enter your email';

  @override
  String get signInEmailInvalid => 'Invalid email format';

  @override
  String get signInPasswordRequired => 'Enter your password';

  @override
  String get signInErrorInvalidCredentials => 'Wrong email or password';

  @override
  String get signInErrorEmailNotConfirmed => 'Email not confirmed yet';

  @override
  String get signInErrorRateLimited => 'Too many attempts. Please wait.';

  @override
  String get signInErrorNetwork => 'No connection. Try again.';

  @override
  String get signInErrorUnknown => 'Couldn\'t sign in. Try again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get languageSystem => 'Use device language';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navAdd => 'Add';

  @override
  String get navReports => 'Reports';

  @override
  String get navMore => 'More';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get addSheetTitle => 'Record transaction';

  @override
  String get moreBudget => 'Budget';

  @override
  String get moreRecurring => 'Recurring';

  @override
  String get moreDebts => 'Debts';

  @override
  String get moreGoals => 'Goals';

  @override
  String get moreSectionApp => 'App';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get aboutTitle => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAccount => 'Account';

  @override
  String get aboutTagline => 'Track personal and business money in one app.';

  @override
  String get aboutLicenses => 'Licenses';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String amountIncomeSemantics(String amount) {
    return 'Income $amount';
  }

  @override
  String amountExpenseSemantics(String amount) {
    return 'Expense $amount';
  }

  @override
  String amountNegativeSemantics(String amount) {
    return 'Minus $amount';
  }

  @override
  String get categoryFood => 'Food & Drinks';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryHousing => 'Housing';

  @override
  String get categoryBills => 'Bills';

  @override
  String get categoryPhoneInternet => 'Phone & Internet';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryClothingCare => 'Clothing & Care';

  @override
  String get categoryGiftsSocial => 'Gifts & Social';

  @override
  String get categoryCharity => 'Charity & Donations';

  @override
  String get categoryInstallments => 'Installments';

  @override
  String get categoryInventory => 'Inventory';

  @override
  String get categoryBusinessOperations => 'Business Operations';

  @override
  String get categoryOtherExpense => 'Other';

  @override
  String get categorySalary => 'Salary';

  @override
  String get categorySales => 'Sales';

  @override
  String get categoryBonusGifts => 'Bonus & Gifts';

  @override
  String get categoryInvestment => 'Investment';

  @override
  String get categoryRefund => 'Refund';

  @override
  String get categoryOtherIncome => 'Other';

  @override
  String get groupPersonal => 'Personal';

  @override
  String get groupSideBusiness => 'Side Business';

  @override
  String get onboardingTitle => 'Welcome';

  @override
  String get onboardingSubtitle => 'Create your first pocket';

  @override
  String get walletNameLabel => 'Pocket name';

  @override
  String get onboardingWalletNameDefault => 'Main Pocket';

  @override
  String get walletKindCash => 'Cash';

  @override
  String get walletKindBank => 'Bank';

  @override
  String get walletKindEwallet => 'E-wallet';

  @override
  String get walletKindCredit => 'Credit card';

  @override
  String get walletKindOther => 'Other';

  @override
  String get openingBalanceLabel => 'Starting balance';

  @override
  String get onboardingStart => 'Start';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get walletNameRequired => 'Enter a pocket name';

  @override
  String get amountInvalid => 'Invalid amount';

  @override
  String get errorNetwork => 'No connection. Try again.';

  @override
  String get errorSaveFailed => 'Couldn\'t save. Try again.';

  @override
  String get pocketsTitle => 'Pockets';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get totalLabel => 'Total';

  @override
  String get ungroupedLabel => 'No group';

  @override
  String get notCountedLabel => 'Not counted';

  @override
  String get groupEmpty => 'No pockets yet';

  @override
  String get pocketsEmpty => 'No pockets yet';

  @override
  String get errorLoadFailed => 'Couldn\'t load';

  @override
  String get retry => 'Try again';

  @override
  String archivedSection(int count) {
    return 'Archived · $count';
  }
}
