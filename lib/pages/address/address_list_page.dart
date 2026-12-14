import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../../models/address_store.dart';
import '../../models/saved_address.dart';
import '../../services/address_service.dart';
import 'add_edit_address_page.dart';

class AddressListPage extends StatefulWidget {
  final bool selectMode;
  final AddressRepository? repository;

  const AddressListPage({super.key, this.selectMode = false, this.repository});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  late final AddressRepository _repository =
      widget.repository ?? SupabaseAddressRepository();

  List<SavedAddress> _addresses = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final addresses = await _repository.getAddresses();
      if (!mounted) return;
      setState(() => _addresses = addresses);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _form({SavedAddress? address}) async {
    final fields = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddEditAddressPage(initialAddress: address?.toFormValues()),
      ),
    );
    if (fields == null || !mounted) return;

    try {
      final saved = await _repository.saveAddress(
        id: address?.id,
        fields: fields,
      );
      await _loadAddresses();
      if (widget.selectMode && address == null && mounted) {
        Navigator.pop(context, saved);
      }
    } catch (error) {
      await _loadAddresses();
      _showError('Gagal menyimpan alamat: $error');
    }
  }

  Future<void> _setDefault(SavedAddress address) async {
    try {
      await _repository.setDefaultAddress(address.id);
      await _loadAddresses();
    } catch (error) {
      _showError('Gagal mengubah alamat utama: $error');
    }
  }

  Future<void> _delete(SavedAddress address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus alamat?'),
        content: const Text('Alamat ini akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _repository.deleteAddress(address.id);
      await _loadAddresses();
    } catch (error) {
      _showError('Gagal menghapus alamat: $error');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _body() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: TintaColors.red,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                'Gagal memuat alamat: $_error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: TintaColors.muted),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _loadAddresses,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_addresses.isEmpty) {
      return tintaEmpty(
        Icons.location_on_outlined,
        'Belum ada alamat',
        'Tambahkan alamat agar proses checkout lebih cepat.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
      itemCount: _addresses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final address = _addresses[index];
        final values = address.toFormValues();
        return InkWell(
          onTap: () => widget.selectMode
              ? Navigator.pop(context, address)
              : _form(address: address),
          borderRadius: BorderRadius.circular(20),
          child: TintaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        address.recipientName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (address.isDefault)
                      const TintaStatus('Utama', color: TintaColors.blue),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            _form(address: address);
                          case 'default':
                            _setDefault(address);
                          case 'delete':
                            _delete(address);
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Ubah')),
                        if (!address.isDefault)
                          const PopupMenuItem(
                            value: 'default',
                            child: Text('Jadikan alamat utama'),
                          ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  address.phone,
                  style: const TextStyle(
                    fontSize: 11,
                    color: TintaColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: TintaColors.blue,
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        formatFullAddress(values),
                        style: const TextStyle(fontSize: 11, height: 1.45),
                      ),
                    ),
                  ],
                ),
                if (widget.selectMode) ...[
                  const SizedBox(height: 10),
                  TintaButton(
                    label: 'Gunakan Alamat',
                    compact: true,
                    onPressed: () => Navigator.pop(context, address),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Alamat Pengiriman',
    subtitle: widget.selectMode
        ? 'Pilih alamat tujuan pesanan'
        : 'Kelola alamat yang tersimpan',
    actions: [
      IconButton(
        onPressed: _isLoading ? null : () => _form(),
        icon: const Icon(Icons.add_rounded, color: TintaColors.blue),
      ),
    ],
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _form(),
      backgroundColor: TintaColors.blue,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add_location_alt_outlined),
      label: const Text('Tambah Alamat'),
    ),
    child: _body(),
  );
}
