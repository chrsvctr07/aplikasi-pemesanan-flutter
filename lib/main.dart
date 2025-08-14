import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

// Model Menu
class Menu {
  final String nama;
  final int harga;
  final String emoji;

  Menu({required this.nama, required this.harga, required this.emoji});
}

// Model Pesanan
class Pesanan {
  final Menu menu;
  int jumlah;

  Pesanan({required this.menu, this.jumlah = 1});

  int get totalHarga => menu.harga * jumlah;
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Data menu dengan emoji
  List<Menu> daftarMenu = [
    Menu(nama: "Nasi Goreng", harga: 15000, emoji: "🍚"),
    Menu(nama: "Mie Ayam", harga: 12000, emoji: "🍜"),
    Menu(nama: "Es Teh", harga: 5000, emoji: "🥤"),
  ];

  // List pesanan
  List<Pesanan> keranjang = [];

  void tambahPesanan(Menu menu) {
    setState(() {
      final index = keranjang.indexWhere((p) => p.menu.nama == menu.nama);
      if (index >= 0) {
        keranjang[index].jumlah++;
      } else {
        keranjang.add(Pesanan(menu: menu));
      }
    });
  }

  void kurangPesanan(Pesanan pesanan) {
    setState(() {
      pesanan.jumlah--;
      if (pesanan.jumlah <= 0) {
        keranjang.remove(pesanan);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Pemesanan',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MenuPage(
        daftarMenu: daftarMenu,
        keranjang: keranjang,
        tambahPesanan: tambahPesanan,
        kurangPesanan: kurangPesanan,
      ),
    );
  }
}

// View Menu
class MenuPage extends StatelessWidget {
  final List<Menu> daftarMenu;
  final List<Pesanan> keranjang;
  final Function(Menu) tambahPesanan;
  final Function(Pesanan) kurangPesanan;

  MenuPage({
    required this.daftarMenu,
    required this.keranjang,
    required this.tambahPesanan,
    required this.kurangPesanan,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Menu"),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => PesananPage(
                        keranjang: keranjang,
                        tambahPesanan: tambahPesanan,
                        kurangPesanan: kurangPesanan,
                      ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: daftarMenu.length,
        itemBuilder: (context, index) {
          final menu = daftarMenu[index];
          return Card(
            child: ListTile(
              leading: Text(menu.emoji, style: TextStyle(fontSize: 40)),
              title: Text(menu.nama),
              subtitle: Text("Rp ${menu.harga}"),
              trailing: ElevatedButton(
                child: Text("Tambah"),
                onPressed: () => tambahPesanan(menu),
              ),
            ),
          );
        },
      ),
    );
  }
}

// View Pesanan
class PesananPage extends StatelessWidget {
  final List<Pesanan> keranjang;
  final Function(Menu) tambahPesanan;
  final Function(Pesanan) kurangPesanan;

  PesananPage({
    required this.keranjang,
    required this.tambahPesanan,
    required this.kurangPesanan,
  });

  @override
  Widget build(BuildContext context) {
    int totalJumlahMenu = keranjang.fold(0, (sum, item) => sum + item.jumlah);
    int totalHargaMenu = keranjang.fold(
      0,
      (sum, item) => sum + item.totalHarga,
    );

    return Scaffold(
      appBar: AppBar(title: Text("Pesanan")),
      body:
          keranjang.isEmpty
              ? Center(child: Text("Belum ada pesanan"))
              : ListView(
                children: [
                  ...keranjang.map((pesanan) {
                    return Card(
                      child: ListTile(
                        leading: Text(
                          pesanan.menu.emoji,
                          style: TextStyle(fontSize: 40),
                        ),
                        title: Text(pesanan.menu.nama),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Harga: Rp ${pesanan.menu.harga}"),
                            Text("Jumlah: ${pesanan.jumlah}"),
                            Text("Total: Rp ${pesanan.totalHarga}"),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove),
                              onPressed: () => kurangPesanan(pesanan),
                            ),
                            IconButton(
                              icon: Icon(Icons.add),
                              onPressed: () => tambahPesanan(pesanan.menu),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  Divider(),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Total Jumlah Menu: $totalJumlahMenu"),
                        Text("Total Harga Pesanan: Rp $totalHargaMenu"),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
