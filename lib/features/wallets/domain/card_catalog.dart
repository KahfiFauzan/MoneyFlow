class CardPreset {
  const CardPreset(this.id, this.issuer, this.label, this.finish, {this.walletType = 'Bank'});
  final String id, issuer, label, finish, walletType;
}

abstract final class CardCatalog {
  static const types = ['Bank', 'E-wallet', 'E-money', 'Tunai', 'Lainnya'];
  static const styles = ['Blue','Silver','Black','Gold','Platinum','Titanium','Navy','Red','Green',
    'Orange','Cyan','Purple','Teal','Emerald','Cream','Indigo','Yellow'];
  static const presets = [
    CardPreset('bca-xpresi','BCA','Tahapan Xpresi','Indigo'),
    CardPreset('bca-blue','BCA','Paspor Blue','Blue'),
    CardPreset('bca-gold','BCA','Paspor Gold','Gold'),
    CardPreset('bca-platinum','BCA','Paspor Platinum','Platinum'),
    CardPreset('bca-prioritas','BCA','Prioritas','Black'),
    CardPreset('bca-gpn-blue','BCA','Paspor GPN Blue','Blue'),
    CardPreset('bca-gpn-gold','BCA','Paspor GPN Gold','Gold'),
    CardPreset('bca-gpn-platinum','BCA','Paspor GPN Platinum','Platinum'),
    CardPreset('mandiri-livin','Mandiri','Livin’ · virtual','Blue'),
    CardPreset('mandiri-silver','Mandiri','Debit Silver','Silver'),
    CardPreset('mandiri-gold','Mandiri','Debit Gold','Gold'),
    CardPreset('mandiri-platinum','Mandiri','Debit Platinum','Platinum'),
    CardPreset('mandiri-titanium','Mandiri','Titanium','Titanium'),
    CardPreset('mandiri-prioritas','Mandiri','Prioritas','Black'),
    CardPreset('mandiri-gpn-silver','Mandiri','Debit GPN Silver','Silver'),
    CardPreset('mandiri-gpn-gold','Mandiri','Debit GPN Gold','Gold'),
    CardPreset('mandiri-gpn-platinum','Mandiri','Debit GPN Platinum','Platinum'),
    CardPreset('mandiri-visa-gold','Mandiri','Debit Visa Gold','Gold'),
    CardPreset('mandiri-visa-platinum','Mandiri','Debit Visa Platinum','Platinum'),
    CardPreset('bni','BNI','Taplus · debit','Orange'),
    CardPreset('bni-gold','BNI','Debit Gold','Gold'),
    CardPreset('bni-platinum','BNI','Debit Platinum','Platinum'),
    CardPreset('bri','BRI','Debit BRI','Blue'),
    CardPreset('bri-britama','BRI','BritAma','Navy'),
    CardPreset('bri-britama-x','BRI','BritAma X','Black'),
    CardPreset('bri-gold','BRI','Debit Gold','Gold'),
    CardPreset('bri-tokopedia','Tokopedia Card','Kartu kredit BRI · catatan','Black'),
    CardPreset('bsi','BSI','Debit BSI','Teal'),
    CardPreset('blu','blu by BCA Digital','Rekening blu','Cyan'),
    CardPreset('jago','Bank Jago','Rekening Jago','Orange'),
    CardPreset('seabank','SeaBank','Rekening SeaBank','Orange'),
    CardPreset('cimb','CIMB Niaga','Debit CIMB Niaga','Red'),
    CardPreset('permata','PermataBank','Rekening Permata','Emerald'),
    CardPreset('danamon','Danamon','Rekening Danamon','Orange'),
    CardPreset('ocbc','OCBC','Rekening OCBC','Red'),
    CardPreset('jenius','Jenius','Rekening Jenius','Cyan'),
    CardPreset('bank-neo','Bank Neo Commerce','Rekening neo','Gold'),
    CardPreset('superbank','Superbank','Rekening Superbank','Green'),
    CardPreset('maybank','Maybank','Debit · rekening Maybank','Yellow'),
    CardPreset('other','Bank lainnya','Rekening bank','Navy'),
    CardPreset('shopeepay','ShopeePay','Saldo ShopeePay','Orange',walletType:'E-wallet'),
    CardPreset('gopay','GoPay','Saldo GoPay','Cyan',walletType:'E-wallet'),
    CardPreset('dana','DANA','Saldo DANA','Blue',walletType:'E-wallet'),
    CardPreset('ovo','OVO','Saldo OVO','Purple',walletType:'E-wallet'),
    CardPreset('linkaja','LinkAja','Saldo LinkAja','Red',walletType:'E-wallet'),
    CardPreset('ewallet-other','E-wallet','Dompet digital','Navy',walletType:'E-wallet'),
    CardPreset('flazz','BCA','Flazz','Blue',walletType:'E-money'),
    CardPreset('mandiri-emoney','Mandiri','e-money','Gold',walletType:'E-money'),
    CardPreset('brizzi','BRI','BRIZZI','Cyan',walletType:'E-money'),
    CardPreset('tapcash','BNI','TapCash','Orange',walletType:'E-money'),
    CardPreset('emoney-other','E-money','Kartu uang elektronik','Teal',walletType:'E-money'),
    CardPreset('cash','Tunai','Uang tunai','Emerald',walletType:'Tunai'),
    CardPreset('cash-cream','Tunai','Uang tunai · krem','Cream',walletType:'Tunai'),
    CardPreset('custom','Dompet','Pencatatan manual','Silver',walletType:'Lainnya'),
  ];

  static CardPreset? byId(String? id) => presets.where((p) => p.id == id).firstOrNull;
  static List<CardPreset> forType(String type) => presets.where((p) => p.walletType == type).toList();
  static List<CardPreset> forIssuer(String type,String issuer)=>forType(type).where((p)=>p.issuer==issuer).toList();
  static bool sameIssuer(CardPreset a,CardPreset b)=>a.walletType==b.walletType&&a.issuer==b.issuer;
  static List<String> issuerFinishes(CardPreset preset)=>preset.id=='custom'
    ? const ['Silver','Titanium','Navy','Green','Cream','Indigo']
    : forIssuer(preset.walletType,preset.issuer).map((p)=>p.finish).toSet().toList();

  static CardPreset resolve(String type, String name, String? preset) {
    final stored = byId(preset);
    if (stored != null && stored.walletType == type) return stored;
    final normalized = name.trim().toLowerCase();
    final inferred = forType(type).where((p) =>
      p.issuer.toLowerCase() == normalized || p.label.toLowerCase() == normalized ||
      p.id == normalized).firstOrNull;
    if (inferred != null) return inferred;
    final fallback = switch (type) {
      'Bank' => 'other', 'E-wallet' => 'ewallet-other', 'E-money' => 'emoney-other',
      'Tunai' => 'cash', _ => 'custom',
    };
    return byId(fallback)!;
  }

  // Legacy accounts without a saved preset receive the provider's default
  // artwork instead of inheriting the old generic grey card.
  static String resolveStyle(CardPreset preset, String? savedPreset, String? savedStyle) =>
    savedPreset == preset.id && styles.contains(savedStyle) ? savedStyle! : preset.finish;
}
