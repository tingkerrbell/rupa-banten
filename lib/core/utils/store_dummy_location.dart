/// Koordinat dummy per nama toko (huruf kecil). Ganti dengan data Firestore nanti.
const dummyStoreCoords = <String, List<double>>{
  'baduy shop': [-6.1201, 106.1503],            // Serang
  'bucket': [-5.9930, 106.0260],                // Cilegon
  'toko oleh-oleh banten': [-6.1100, 106.1640], // Serang
};

List<double>? coordsFor(String storeName) =>
    dummyStoreCoords[storeName.trim().toLowerCase()];