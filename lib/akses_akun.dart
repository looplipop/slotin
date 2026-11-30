import 'package:flutter/material.dart';

class AksesAkun extends StatelessWidget {
  final bool daftar;
  final Widget form;
  const AksesAkun({super.key, required this.daftar, required this.form});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff064c45),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, ruang) {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    minHeight: ruang.maxHeight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
                        child: Row(
                          children: [
                            if (daftar)
                              BackButton(
                                color: Colors.white,
                                onPressed: () => Navigator.pop(context),
                              ),
                            const Icon(
                              Icons.confirmation_number_outlined,
                              color: Color(0xffffce75),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Slotin',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                fontSize: 23,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                        child: Text(
                          daftar
                              ? 'Buat akun mahasiswa'
                              : 'Temukan kegiatan,\namankan slotmu.',
                          style: const TextStyle(
                            fontSize: 32,
                            height: 1.08,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                        decoration: BoxDecoration(
                          color: const Color(0xfffffefd),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              daftar
                                  ? 'Identitas akun'
                                  : 'Selamat datang kembali',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: Color(0xff123c36),
                              ),
                            ),
                            if (daftar)
                              const Text(
                                'Gunakan identitas uji untuk mencoba aplikasi.',
                                style: TextStyle(color: Color(0xff506661)),
                              ),
                            form,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
