// format rupiah
String rupiah(num value) {
  final s = value.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

String tanggal(DateTime? d) =>
    d == null ? '-' : '${d.day}/${d.month}/${d.year}';

String statusLabel(String status) => switch (status) {
  'pending' => 'Menunggu Konfirmasi',
  'processing' => 'Diproses',
  'shipped' => 'Dikirim',
  'completed' => 'Selesai',
  'cancelled' => 'Dibatalkan',
  _ => status,
};
