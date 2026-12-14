import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tintaku/models/saved_address.dart';
import 'package:tintaku/pages/address/address_list_page.dart';
import 'package:tintaku/services/address_service.dart';

class _MemoryAddressRepository implements AddressRepository {
  final List<SavedAddress> addresses = [];
  int _nextId = 0;
  bool failNextLoad = false;

  @override
  Future<List<SavedAddress>> getAddresses() async {
    if (failNextLoad) {
      failNextLoad = false;
      throw StateError('database unavailable');
    }
    return List.unmodifiable(addresses);
  }

  @override
  Future<SavedAddress> saveAddress({
    String? id,
    required Map<String, String> fields,
  }) async {
    final existingIndex = addresses.indexWhere((address) => address.id == id);
    final current = existingIndex == -1 ? null : addresses[existingIndex];
    final saved = SavedAddress(
      id: id ?? 'address-${_nextId++}',
      recipientName: fields['nama']!,
      phone: fields['phone']!,
      detail: fields['detail']!,
      village: fields['kelurahan'],
      district: fields['kecamatan'],
      regency: fields['kabupaten'],
      city: fields['kota'],
      isDefault: current?.isDefault ?? addresses.isEmpty,
    );
    if (existingIndex == -1) {
      addresses.add(saved);
    } else {
      addresses[existingIndex] = saved;
    }
    return saved;
  }

  @override
  Future<void> setDefaultAddress(String id) async {
    for (var index = 0; index < addresses.length; index++) {
      final address = addresses[index];
      addresses[index] = SavedAddress(
        id: address.id,
        recipientName: address.recipientName,
        phone: address.phone,
        detail: address.detail,
        village: address.village,
        district: address.district,
        regency: address.regency,
        city: address.city,
        isDefault: address.id == id,
      );
    }
  }

  @override
  Future<void> deleteAddress(String id) async {
    addresses.removeWhere((address) => address.id == id);
  }
}

void main() {
  testWidgets('empty address list shows its empty state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AddressListPage(repository: _MemoryAddressRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada alamat'), findsOneWidget);
  });

  testWidgets('saving an address adds it to the displayed list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _MemoryAddressRepository();
    await tester.pumpWidget(
      MaterialApp(home: AddressListPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Alamat'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Anisa Contoh');
    await tester.enterText(fields.at(1), '081234567890');
    await tester.enterText(fields.at(2), 'Jalan Melati 10');
    await tester.tap(find.text('Simpan Alamat'));
    await tester.pumpAndSettle();

    expect(find.text('Anisa Contoh'), findsOneWidget);
    expect(find.text('Utama'), findsOneWidget);
    expect(repository.addresses, hasLength(1));
  });

  testWidgets('address load errors can be retried', (tester) async {
    final repository = _MemoryAddressRepository()..failNextLoad = true;
    await tester.pumpWidget(
      MaterialApp(home: AddressListPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('database unavailable'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada alamat'), findsOneWidget);
  });
}
