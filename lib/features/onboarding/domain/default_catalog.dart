import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';

/// Kategori bawaan yang dibuat saat onboarding (PRD Q3, disetujui Fillian
/// 27 Des). Urutan enum = urutan tampil per jenis.
///
/// [systemKey] disimpan di `categories.system_key`; selama terisi, nama tampil
/// mengikuti bahasa app. **Jangan mengganti systemKey** tanpa migrasi data.
enum DefaultCategory {
  food('food', CategoryKind.expense, '🍜'),
  groceries('groceries', CategoryKind.expense, '🛒'),
  transport('transport', CategoryKind.expense, '🚗'),
  housing('housing', CategoryKind.expense, '🏠'),
  bills('bills', CategoryKind.expense, '💡'),
  phoneInternet('phone_internet', CategoryKind.expense, '📱'),
  health('health', CategoryKind.expense, '🩺'),
  education('education', CategoryKind.expense, '🎓'),
  entertainment('entertainment', CategoryKind.expense, '🎉'),
  clothingCare('clothing_care', CategoryKind.expense, '👕'),
  giftsSocial('gifts_social', CategoryKind.expense, '🎁'),
  charity('charity', CategoryKind.expense, '🤲'),
  installments('installments', CategoryKind.expense, '💳'),
  inventory('inventory', CategoryKind.expense, '📦'),
  businessOperations('business_operations', CategoryKind.expense, '🧾'),
  otherExpense('other_expense', CategoryKind.expense, '🧩'),
  salary('salary', CategoryKind.income, '💰'),
  sales('sales', CategoryKind.income, '🏪'),
  bonusGifts('bonus_gifts', CategoryKind.income, '🎁'),
  investment('investment', CategoryKind.income, '📈'),
  refund('refund', CategoryKind.income, '🔄'),
  otherIncome('other_income', CategoryKind.income, '🧩');

  const DefaultCategory(this.systemKey, this.kind, this.emoji);

  final String systemKey;
  final CategoryKind kind;
  final String emoji;

  String label(AppLocalizations l10n) => switch (this) {
    DefaultCategory.food => l10n.categoryFood,
    DefaultCategory.groceries => l10n.categoryGroceries,
    DefaultCategory.transport => l10n.categoryTransport,
    DefaultCategory.housing => l10n.categoryHousing,
    DefaultCategory.bills => l10n.categoryBills,
    DefaultCategory.phoneInternet => l10n.categoryPhoneInternet,
    DefaultCategory.health => l10n.categoryHealth,
    DefaultCategory.education => l10n.categoryEducation,
    DefaultCategory.entertainment => l10n.categoryEntertainment,
    DefaultCategory.clothingCare => l10n.categoryClothingCare,
    DefaultCategory.giftsSocial => l10n.categoryGiftsSocial,
    DefaultCategory.charity => l10n.categoryCharity,
    DefaultCategory.installments => l10n.categoryInstallments,
    DefaultCategory.inventory => l10n.categoryInventory,
    DefaultCategory.businessOperations => l10n.categoryBusinessOperations,
    DefaultCategory.otherExpense => l10n.categoryOtherExpense,
    DefaultCategory.salary => l10n.categorySalary,
    DefaultCategory.sales => l10n.categorySales,
    DefaultCategory.bonusGifts => l10n.categoryBonusGifts,
    DefaultCategory.investment => l10n.categoryInvestment,
    DefaultCategory.refund => l10n.categoryRefund,
    DefaultCategory.otherIncome => l10n.categoryOtherIncome,
  };

  static DefaultCategory? bySystemKey(String? key) {
    if (key == null) return null;
    for (final category in DefaultCategory.values) {
      if (category.systemKey == key) return category;
    }
    return null;
  }
}

/// Nama tampil kategori: kategori bawaan (system_key dikenal) memakai
/// terjemahan bahasa app; selain itu nama dari user.
String categoryDisplayName(Category category, AppLocalizations l10n) =>
    DefaultCategory.bySystemKey(category.systemKey)?.label(l10n) ??
    category.name;
