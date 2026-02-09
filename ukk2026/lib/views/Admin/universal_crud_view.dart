import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import 'crud_template_view.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../utils/app_colors.dart';

class UniversalCrudView extends StatefulWidget {
  const UniversalCrudView({super.key});

  @override
  State<UniversalCrudView> createState() => _UniversalCrudViewState();
}

class _UniversalCrudViewState extends State<UniversalCrudView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).getKereta();
    });
  }

  void _showFormDialog({Map<String, dynamic>? item}) {
    // ... logic remains same ...
    final isEdit = item != null;

    final initialGerbong =
        item?['jumlah_gerbong'] ?? item?['jumlah_gerbong_aktif'];

    final namaCtrl = TextEditingController(text: item?['nama_kereta']);
    final deskripsiCtrl = TextEditingController(text: item?['deskripsi']);
    final kelasCtrl = TextEditingController(text: item?['kelas']);
    final jmlGerbongCtrl = TextEditingController(
      text: initialGerbong?.toString(),
    );
    final kuotaCtrl = TextEditingController(
      text: item?['kuota']?.toString() ?? '50',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          isEdit ? "Edit Kereta" : "Tambah Kereta",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryNavy,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ... fields ...
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(
                  labelText: "Nama Kereta",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deskripsiCtrl,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: kelasCtrl,
                decoration: const InputDecoration(
                  labelText: "Kelas (Eko/Bisnis/Eks)",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: jmlGerbongCtrl,
                decoration: const InputDecoration(
                  labelText: "Jumlah Gerbong",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: kuotaCtrl,
                decoration: const InputDecoration(
                  labelText: "Kuota per Gerbong",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryNavy,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final provider = Provider.of<AdminProvider>(
                context,
                listen: false,
              );
              bool success;

              if (isEdit) {
                success = await provider.updateKereta(
                  item!['id'].toString(),
                  namaCtrl.text,
                  deskripsiCtrl.text,
                  kelasCtrl.text,
                  jmlGerbongCtrl.text,
                );
              } else {
                success = await provider.addKereta(
                  namaCtrl.text,
                  deskripsiCtrl.text,
                  kelasCtrl.text,
                  jmlGerbongCtrl.text,
                  kuotaCtrl.text,
                );
              }

              if (success && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Berhasil disimpan")),
                );
                provider.getKereta();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Gagal menyimpan data"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, provider, child) {
        return GradientScaffold(
          appBar: AppBar(
            title: const Text("Manajemen Kereta"),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            titleTextStyle: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showFormDialog(),
            child: const Icon(Icons.add),
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.listKereta.length,
                  itemBuilder: (context, index) {
                    final item = provider.listKereta[index];

                    print("DEBUG DATA: $item");

                    final gerbongCount =
                        item['jumlah_gerbong_aktif'] ??
                        item['jumlah_gerbong'] ??
                        0;

                    return CrudTemplateView(
                      title: item['nama_kereta'] ?? '-',
                      subtitle: "${item['kelas']} - ${item['deskripsi']}",
                      trailingText: "$gerbongCount Gerbong",
                      onEdit: () => _showFormDialog(item: item),
                      onDelete: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Hapus Kereta?"),
                            content: const Text(
                              "Seluruh data gerbong dan kursi terkait akan ikut terhapus.",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text("Batal"),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text(
                                  "Hapus",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          final String idKereta = item['id'].toString();

                          final resultMessage = await provider.deleteKereta(
                            idKereta,
                          );

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(resultMessage),
                                backgroundColor:
                                    resultMessage.contains("success") ||
                                        resultMessage.contains("berhasil")
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            );
                          }
                        }
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
