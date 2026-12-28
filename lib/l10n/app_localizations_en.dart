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

  @override
  String get markerTitle => 'Marker';

  @override
  String get markerEmojiLabel => 'Emoji';

  @override
  String get markerEmojiHint => 'Type 1 emoji from your keyboard';

  @override
  String get markerEmojiInvalid => 'Enter exactly 1 emoji';

  @override
  String get markerUseEmoji => 'Use';

  @override
  String get markerIconsLabel => 'Icons';

  @override
  String get markerRemove => 'Remove marker';

  @override
  String get markerColorLabel => 'Color';

  @override
  String get catalogFinance => 'Finance';

  @override
  String get catalogFoodShopping => 'Food & shopping';

  @override
  String get catalogTransport => 'Transport';

  @override
  String get catalogHome => 'Home & bills';

  @override
  String get catalogFamilyHealth => 'Family & health';

  @override
  String get catalogLifestyle => 'Fun & lifestyle';

  @override
  String get catalogBusiness => 'Business';

  @override
  String get catalogOther => 'Other';

  @override
  String get iconWallet => 'Wallet';

  @override
  String get iconBank => 'Bank';

  @override
  String get iconMoney => 'Cash';

  @override
  String get iconCoins => 'Coins';

  @override
  String get iconCreditCard => 'Card';

  @override
  String get iconPiggyBank => 'Piggy bank';

  @override
  String get iconVault => 'Safe';

  @override
  String get iconHandCoins => 'Loan';

  @override
  String get iconReceipt => 'Receipt';

  @override
  String get iconChartLineUp => 'Investment';

  @override
  String get iconForkKnife => 'Meals';

  @override
  String get iconCoffee => 'Coffee';

  @override
  String get iconHamburger => 'Snacks';

  @override
  String get iconBowlFood => 'Bowl';

  @override
  String get iconCookingPot => 'Cooking';

  @override
  String get iconShoppingCart => 'Groceries';

  @override
  String get iconShoppingBag => 'Shopping';

  @override
  String get iconBasket => 'Basket';

  @override
  String get iconTShirt => 'Clothes';

  @override
  String get iconGift => 'Gift';

  @override
  String get iconCar => 'Car';

  @override
  String get iconMotorcycle => 'Motorbike';

  @override
  String get iconGasPump => 'Fuel';

  @override
  String get iconBus => 'Bus';

  @override
  String get iconTrain => 'Train';

  @override
  String get iconAirplane => 'Plane';

  @override
  String get iconBicycle => 'Bicycle';

  @override
  String get iconHouse => 'Home';

  @override
  String get iconLightning => 'Electricity';

  @override
  String get iconDrop => 'Water';

  @override
  String get iconWifiHigh => 'Internet';

  @override
  String get iconDeviceMobile => 'Phone';

  @override
  String get iconTelevision => 'TV';

  @override
  String get iconWrench => 'Repairs';

  @override
  String get iconFirstAid => 'Health';

  @override
  String get iconHeartbeat => 'Heartbeat';

  @override
  String get iconPill => 'Medicine';

  @override
  String get iconBaby => 'Kids';

  @override
  String get iconPawPrint => 'Pets';

  @override
  String get iconUsers => 'Family';

  @override
  String get iconGraduationCap => 'Education';

  @override
  String get iconBookOpen => 'Books';

  @override
  String get iconGameController => 'Games';

  @override
  String get iconFilmSlate => 'Movies';

  @override
  String get iconMusicNotes => 'Music';

  @override
  String get iconTicket => 'Tickets';

  @override
  String get iconUmbrella => 'Holiday';

  @override
  String get iconBarbell => 'Fitness';

  @override
  String get iconScissors => 'Personal care';

  @override
  String get iconCake => 'Celebration';

  @override
  String get iconPottedPlant => 'Plants';

  @override
  String get iconStorefront => 'Shop';

  @override
  String get iconBriefcase => 'Work';

  @override
  String get iconPackage => 'Parcel';

  @override
  String get iconTruck => 'Delivery';

  @override
  String get iconHandshake => 'Partnership';

  @override
  String get iconLaptop => 'Laptop';

  @override
  String get iconHandHeart => 'Donation';

  @override
  String get iconStar => 'Star';

  @override
  String get iconHeart => 'Heart';

  @override
  String get iconSparkle => 'Sparkle';

  @override
  String get iconTag => 'Tag';

  @override
  String get iconBookmarkSimple => 'Bookmark';

  @override
  String get colorNone => 'No color';

  @override
  String get colorViolet => 'Violet';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorSky => 'Sky blue';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorLime => 'Lime';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorRed => 'Red';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorOrchid => 'Orchid';

  @override
  String get colorBrown => 'Brown';

  @override
  String get pocketAdd => 'Add pocket';

  @override
  String get pocketNewTitle => 'New pocket';

  @override
  String get pocketEditTitle => 'Edit pocket';

  @override
  String get pocketMarkerChange => 'Change marker';

  @override
  String get pocketKindLabel => 'Type';

  @override
  String get pocketGroupQuestion => 'Which group?';

  @override
  String get pocketGroupRequired => 'Choose a group first';

  @override
  String get creditOpeningLabel => 'Starting bill';

  @override
  String get creditOpeningHelper =>
      'Current card debt, saved as a negative balance';

  @override
  String get includeInTotalLabel => 'Count in total';

  @override
  String get includeInTotalHelper =>
      'When off, its balance is left out of group and overall totals';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get archiveAction => 'Archive';

  @override
  String get unarchiveAction => 'Unarchive';

  @override
  String get pocketDelete => 'Delete pocket';

  @override
  String get deleteAction => 'Delete';

  @override
  String get pocketDeleteTitle => 'Delete pocket?';

  @override
  String pocketDeleteBody(String name) {
    return '\"$name\" will be removed from the list.';
  }

  @override
  String get pocketHasTransactionsTitle => 'This pocket has transactions';

  @override
  String get pocketHasTransactionsBody =>
      'To keep your history and reports intact, it can\'t be deleted. Archive it instead?';

  @override
  String get pocketNotFound => 'Pocket not found';

  @override
  String get pocketGroupHint => 'Choose a group';

  @override
  String get groupsManageTitle => 'Manage groups';

  @override
  String get groupAdd => 'Add group';

  @override
  String get groupNewTitle => 'New group';

  @override
  String get groupEditTitle => 'Edit group';

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get groupNameRequired => 'Group name is required';

  @override
  String get groupDelete => 'Delete group';

  @override
  String get groupDeleteTitle => 'Delete group?';

  @override
  String groupDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pockets in it move to \"No group\". Their balances stay the same.',
      one: '1 pocket in it moves to \"No group\". Its balance stays the same.',
      zero: 'This group has no pockets.',
    );
    return '$_temp0';
  }

  @override
  String groupWalletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pockets',
      one: '1 pocket',
      zero: 'No pockets yet',
    );
    return '$_temp0';
  }

  @override
  String get groupsReorderHint => 'Press and hold, then drag to reorder';

  @override
  String get groupsEmpty => 'No groups yet';

  @override
  String get groupNotFound => 'Group not found';

  @override
  String groupEditSemantics(String name) {
    return 'Edit group $name';
  }

  @override
  String get dragHandleLabel => 'Drag to reorder';

  @override
  String get categoryKindExpense => 'Expense';

  @override
  String get categoryKindIncome => 'Income';

  @override
  String get categoryAdd => 'Add category';

  @override
  String get categoryNewTitle => 'New category';

  @override
  String get categoryEditTitle => 'Edit category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoryNameRequired => 'Category name is required';

  @override
  String get categoryParentLabel => 'Subcategory of';

  @override
  String get categoryParentNone => 'None (main category)';

  @override
  String get categoryParentLocked =>
      'Has subcategories, so it stays a main category';

  @override
  String get categoryDelete => 'Delete category';

  @override
  String get categoryDeleteTitle => 'Delete category?';

  @override
  String categoryDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Its $count subcategories become main categories. Past transactions keep this category.',
      one: 'Its 1 subcategory becomes a main category. Past transactions keep this category.',
      zero: 'Past transactions keep this category.',
    );
    return '$_temp0';
  }

  @override
  String get categoryArchiveHelper =>
      'Archived categories don\'t appear when recording transactions';

  @override
  String get categoriesEmpty => 'No categories yet';

  @override
  String categorySubCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories',
      one: '1 subcategory',
      zero: 'No subcategories yet',
    );
    return '$_temp0';
  }

  @override
  String get categorySubsEmpty => 'No subcategories yet';

  @override
  String get categorySubAdd => 'Add subcategory';

  @override
  String get categoryEditAction => 'Edit';

  @override
  String get categoryRowHint =>
      'Tap to see subcategories · press and hold, then drag to reorder';

  @override
  String get categoryNotFound => 'Category not found';

  @override
  String get transactionTypeExpense => 'Expense';

  @override
  String get transactionTypeIncome => 'Income';

  @override
  String get transactionTypeTransfer => 'Transfer';

  @override
  String get transactionTypeAdjustment => 'Adjustment';

  @override
  String get transactionWalletLabel => 'Pocket';

  @override
  String get transactionFromLabel => 'From pocket';

  @override
  String get transactionToLabel => 'To pocket';

  @override
  String get transactionFeeLabel => 'Admin fee (optional)';

  @override
  String get transactionCategoryLabel => 'Category';

  @override
  String get transactionDateLabel => 'Date';

  @override
  String get transactionDateToday => 'Today';

  @override
  String get transactionDateYesterday => 'Yesterday';

  @override
  String get transactionDatePick => 'Pick a date';

  @override
  String get transactionTimeLabel => 'Time';

  @override
  String get transactionAffectsBalanceLabel => 'Count toward balance';

  @override
  String get transactionAffectsBalanceHelper =>
      'When off, it\'s only recorded — the pocket balance stays the same';

  @override
  String get transactionActualBalanceLabel => 'Actual balance';

  @override
  String get transactionActualBillLabel => 'Actual bill';

  @override
  String transactionAdjustmentInfo(String balance, String difference) {
    return 'In app $balance · difference $difference';
  }

  @override
  String get transactionAdjustmentSame =>
      'The balance already matches — nothing to adjust';

  @override
  String get transactionAmountRequired => 'Enter an amount first';

  @override
  String get transactionWalletRequired => 'Choose a pocket first';

  @override
  String get transactionToWalletRequired => 'Choose the destination pocket';

  @override
  String get transactionSameWallet =>
      'The destination must be a different pocket';

  @override
  String get transactionCategoryRequired => 'Choose a category first';

  @override
  String get transactionSaved => 'Saved';

  @override
  String get transactionNoWallets =>
      'Create a pocket first to record transactions';

  @override
  String get keypadBackspace => 'Delete digit';

  @override
  String get transactionAmountInvalid =>
      'Invalid result (negative or too large)';

  @override
  String get transactionNoteHint => 'Note…';

  @override
  String get transactionNoteOptionalLabel => 'Note (optional)';

  @override
  String get transactionInputEnlarge => 'Enlarge';

  @override
  String get transactionInputShrink => 'Shrink';

  @override
  String get transactionTypeShortExpense => 'Out';

  @override
  String get transactionTypeShortIncome => 'In';

  @override
  String get transactionAmountLabel => 'Amount';

  @override
  String get transactionNoteLabel => 'Note';

  @override
  String get transactionTagLabel => 'Tag';

  @override
  String get transactionPickCategoryHint => 'Choose a category';

  @override
  String get transactionPickWalletHint => 'Choose a pocket';

  @override
  String get transactionNext => 'Next';

  @override
  String transactionDateFull(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'EEEE, d MMM y',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String transactionWeekOf(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat('d MMM', localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Week of $dateString';
  }

  @override
  String get transactionSubCategoryLabel => 'Subcategory';

  @override
  String get transactionPickCategoryFirst => 'Pick a category on the left';

  @override
  String get transactionNoSubCategories => 'No subcategories';

  @override
  String get transactionManageCategories => 'Manage categories';

  @override
  String get transactionsPreviousMonth => 'Previous month';

  @override
  String get transactionsNextMonth => 'Next month';

  @override
  String get transactionsMonthIncome => 'Income';

  @override
  String get transactionsMonthExpense => 'Expenses';

  @override
  String get transactionsMonthNet => 'Net';

  @override
  String get transactionsEmptyMonth => 'No transactions this month';

  @override
  String get transactionsDeletedCategory => 'Deleted category';

  @override
  String get transactionsUnknownWallet => 'Unknown pocket';

  @override
  String transactionsTransferRoute(String from, String to) {
    return '$from → $to';
  }

  @override
  String transactionsTransferFee(String amount) {
    return 'fee $amount';
  }

  @override
  String get transactionEditTitle => 'Edit transaction';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get undoAction => 'Undo';

  @override
  String get transactionsAdjustmentNotEditable =>
      'Adjustments are edited from the pocket page';

  @override
  String get walletBalanceLabel => 'Balance';

  @override
  String get walletAdjustAction => 'Adjust balance';

  @override
  String get walletArchivedBadge => 'Archived';

  @override
  String get walletFlowIncome => 'In';

  @override
  String get walletFlowExpense => 'Out';

  @override
  String get walletFlowTransferIn => 'Transfers in';

  @override
  String get walletFlowTransferOut => 'Transfers out';

  @override
  String get walletMonthOpening => 'Opening balance';

  @override
  String get walletMonthClosing => 'Closing balance';

  @override
  String get walletAdjustmentNoteOnly => 'note only';

  @override
  String walletTransferTo(String wallet) {
    return 'To $wallet';
  }

  @override
  String walletTransferFrom(String wallet) {
    return 'From $wallet';
  }

  @override
  String walletAdjustCurrent(String balance) {
    return 'Balance in app $balance';
  }

  @override
  String get walletChartTitle => 'Daily balance';

  @override
  String get walletCategoryTitle => 'Spending by category';

  @override
  String get walletCategoryEmpty => 'No spending yet';

  @override
  String walletChartPoint(String date, String balance) {
    return '$date · $balance';
  }

  @override
  String get settingsPeriod => 'Monthly period';

  @override
  String get settingsMonthStart => 'Month starts on';

  @override
  String settingsMonthStartValue(int day) {
    return 'Day $day';
  }

  @override
  String settingsMonthStartCurrent(String name, String range) {
    return 'Now: $name ($range)';
  }

  @override
  String get settingsMonthStartSheetTitle => 'Month starts on day';

  @override
  String get settingsMonthStartInfo =>
      'A period is named after the month it ends in. Example: starting on the 25th → \"December\" = 25 Nov – 24 Dec. Day 1 = the normal calendar month.';

  @override
  String periodRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get periodViewDaily => 'Daily';

  @override
  String get periodViewCalendar => 'Calendar';

  @override
  String get calendarAddOnDay => 'Add on this day';

  @override
  String get calendarDayEmpty => 'No transactions on this day yet.';

  @override
  String calendarCellLabel(String date, String income, String expense) {
    return '$date: in $income, out $expense';
  }
}
