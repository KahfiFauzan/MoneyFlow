class CardPreset {
  const CardPreset(this.id, this.issuer, this.label, this.finish);
  final String id, issuer, label, finish;
}

abstract final class CardCatalog {
  static const styles = ['Blue','Silver','Black','Gold','Platinum','Titanium','Navy','Red','Green'];
  static const presets = [
    CardPreset('mandiri-livin','Mandiri','Livin’ by Mandiri / Virtual','Blue'),
    CardPreset('mandiri-silver','Mandiri','Debit Silver','Silver'),
    CardPreset('mandiri-gold','Mandiri','Debit Gold','Gold'),
    CardPreset('mandiri-platinum','Mandiri','Debit Platinum','Platinum'),
    CardPreset('mandiri-titanium','Mandiri','Titanium · gaya ilustrasi','Titanium'),
    CardPreset('mandiri-prioritas','Mandiri','Debit Prioritas','Black'),
    CardPreset('bca-prioritas','BCA','Prioritas · gaya ilustrasi','Black'),
    CardPreset('bca-xpresi','BCA','Tahapan Xpresi','Blue'),
    CardPreset('bca-blue','BCA','Paspor Blue','Blue'),
    CardPreset('bca-gold','BCA','Paspor Gold','Gold'),
    CardPreset('bca-platinum','BCA','Paspor Platinum','Platinum'),
    CardPreset('blu','blu by BCA Digital','Rekening blu','Blue'),
    CardPreset('bri-tokopedia','BRI','Tokopedia Card · ilustrasi','Black'),
    CardPreset('bni','BNI','Debit BNI','Navy'),
    CardPreset('bni-gold','BNI','Debit Gold','Gold'),
    CardPreset('bni-platinum','BNI','Debit Platinum','Platinum'),
    CardPreset('bri','BRI','Debit BRI','Blue'),
    CardPreset('bri-britama','BRI','BritAma · gaya ilustrasi','Navy'),
    CardPreset('bri-britama-x','BRI','BritAma X · gaya ilustrasi','Black'),
    CardPreset('bri-gold','BRI','Debit Gold','Gold'),
    CardPreset('bsi','BSI','Debit BSI','Green'),
    CardPreset('cimb','CIMB Niaga','Debit CIMB Niaga','Red'),
    CardPreset('jago','Bank Jago','Rekening Jago','Gold'),
    CardPreset('seabank','SeaBank','Rekening SeaBank','Red'),
    CardPreset('other','Bank lainnya','Kartu / rekening lainnya','Titanium'),
  ];
  static CardPreset? byId(String? id) => presets.where((p)=>p.id==id).firstOrNull;
}
