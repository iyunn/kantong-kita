import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/features/wallets/data/wallet_rows.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';

void main() {
  const walletRow = <String, dynamic>{
    'id': 'w1',
    'group_id': 'g1',
    'name': 'BCA',
    'kind': 'bank',
    'currency': 'IDR',
    'opening_balance': 50000000,
    'icon': '💳',
    'color_token': 'chart2',
    'archived': false,
    'include_in_total': true,
    'sort_order': 3,
  };

  test('baris dompet → Wallet', () {
    final wallet = walletFromRow(walletRow);
    expect(wallet.id, 'w1');
    expect(wallet.groupId, 'g1');
    expect(wallet.kind, WalletKind.bank);
    expect(wallet.openingBalance, Money.units(500000));
    expect(wallet.marker, EmojiMarker.tryCreate('💳'));
    expect(wallet.includeInTotal, isTrue);
    expect(wallet.sortOrder, 3);
  });

  test('WalletInput → baris (nama dirapikan, ikon ph:)', () {
    final row = walletInputToRow(
      WalletInput(
        name: '  GoPay  ',
        kind: WalletKind.ewallet,
        openingBalance: Money.units(20000),
        marker: const IconMarker('wallet'),
      ),
    );
    expect(row, {
      'name': 'GoPay',
      'kind': 'ewallet',
      'group_id': null,
      'currency': 'IDR',
      'opening_balance': 2000000,
      'icon': 'ph:wallet',
      'color_token': null,
    });
  });

  test('"ikut dijumlah" hanya dikirim bila diisi', () {
    const base = WalletInput(name: 'Kas', kind: WalletKind.cash);
    expect(walletInputToRow(base).containsKey('include_in_total'), isFalse);
    final row = walletInputToRow(
      const WalletInput(
        name: 'Kas',
        kind: WalletKind.cash,
        colorToken: 'chart7',
        includeInTotal: false,
      ),
    );
    expect(row['include_in_total'], isFalse);
    expect(row['color_token'], 'chart7');
  });

  test('saldo awal: kartu kredit = tagihan (minus), jenis lain plus', () {
    expect(
      openingBalanceFromInput(WalletKind.credit, 45000000),
      Money.units(-450000),
    );
    expect(
      openingBalanceFromInput(WalletKind.credit, -45000000),
      Money.units(-450000),
    );
    for (final kind in WalletKind.values.where((k) => k != WalletKind.credit)) {
      expect(
        openingBalanceFromInput(kind, 45000000),
        Money.units(450000),
        reason: kind.name,
      );
    }
    expect(openingBalanceFromInput(WalletKind.credit, 0), Money.zero);
  });

  test('mata uang / jenis tidak dikenal ditolak', () {
    expect(
      () => walletFromRow({...walletRow, 'currency': 'USD'}),
      throwsFormatException,
    );
    expect(
      () => walletFromRow({...walletRow, 'kind': 'crypto'}),
      throwsArgumentError,
    );
  });

  test('baris grup dompet', () {
    final group = walletGroupFromRow(const {
      'id': 'g1',
      'name': 'Toko',
      'icon': '🏪',
      'color_token': null,
      'sort_order': 0,
    });
    expect(group.name, 'Toko');
    expect(group.marker?.stored, '🏪');
    expect(
      walletGroupToRow(name: ' Pribadi ', marker: const IconMarker('home')),
      {'name': 'Pribadi', 'icon': 'ph:home', 'color_token': null},
    );
  });

  test('saldo dari view', () {
    expect(
      walletBalancesFromRows(const [
        {'wallet_id': 'w1', 'currency': 'IDR', 'balance': 44900000},
        {'wallet_id': 'w2', 'currency': 'IDR', 'balance': -100},
      ]),
      {'w1': Money.units(449000), 'w2': const Money(-100)},
    );
    expect(
      groupBalancesFromRows(const [
        {'group_id': 'g1', 'currency': 'IDR', 'balance': 51900000},
        {'group_id': 'g2', 'currency': null, 'balance': 0},
      ]),
      {'g1': Money.units(519000), 'g2': Money.zero},
    );
    expect(
      totalFromRows(const [
        {'currency': 'IDR', 'balance': 88900000},
      ]),
      Money.units(889000),
    );
    expect(totalFromRows(const []), Money.zero);
  });
}
