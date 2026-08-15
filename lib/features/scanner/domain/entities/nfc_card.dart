enum NfcTechnology {
  nfcA,
  nfcB,
  nfcF,
  nfcV,
  iso7816,
  mifareClassic,
  mifareUltralight,
  mifareDesfire,
  mifarePlus,
  webusb,
  unknown,
}

enum CardBrand {
  brizzi,
  mandiriEmoney,
  flazz,
  tapCash,
  kmt,
  jakCard,
  other,
  unknown,
}

extension CardBrandX on CardBrand {
  String get displayName => switch (this) {
    CardBrand.brizzi => 'BRIZZI',
    CardBrand.mandiriEmoney => 'Mandiri e-Money',
    CardBrand.flazz => 'BCA Flazz',
    CardBrand.tapCash => 'BNI TapCash',
    CardBrand.kmt => 'KMT',
    CardBrand.jakCard => 'JakCard',
    CardBrand.other => 'Other NFC Card',
    CardBrand.unknown => 'Unknown NFC Card',
  };

  String get issuerLabel => switch (this) {
    CardBrand.brizzi => 'BRI',
    CardBrand.mandiriEmoney => 'Mandiri',
    CardBrand.flazz => 'BCA',
    CardBrand.tapCash => 'BNI',
    CardBrand.kmt => 'KCI',
    CardBrand.jakCard => 'JakLingko',
    CardBrand.other => 'NFC',
    CardBrand.unknown => 'Unknown',
  };
}

class NfcCard {
  const NfcCard({
    required this.id,
    required this.type,
    required this.standard,
    required this.technology,
    this.manufacturer,
    this.atqa,
    this.sak,
    this.historicalBytes,
    this.systemCode,
    this.protocolInfo,
    this.applicationData,
    this.ndefAvailable,
    this.ndefType,
    this.ndefCapacity,
    this.mifareType,
    this.availableTechnologies = const [],
    this.rawMetadata = const {},
  });

  final String id;
  final String type;
  final String standard;
  final NfcTechnology technology;
  final String? manufacturer;
  final String? atqa;
  final String? sak;
  final String? historicalBytes;
  final String? systemCode;
  final String? protocolInfo;
  final String? applicationData;
  final bool? ndefAvailable;
  final String? ndefType;
  final int? ndefCapacity;
  final String? mifareType;
  final List<String> availableTechnologies;
  final Map<String, String> rawMetadata;

  bool get isNfcA =>
      technology == NfcTechnology.nfcA ||
      technology == NfcTechnology.mifareClassic ||
      technology == NfcTechnology.mifareUltralight ||
      technology == NfcTechnology.mifarePlus ||
      technology == NfcTechnology.mifareDesfire;

  bool get isNfcF => technology == NfcTechnology.nfcF;

  bool get isIso7816 => technology == NfcTechnology.iso7816;

  NfcCard copyWith({
    String? id,
    String? type,
    String? standard,
    NfcTechnology? technology,
    String? manufacturer,
    String? atqa,
    String? sak,
    String? historicalBytes,
    String? systemCode,
    String? protocolInfo,
    String? applicationData,
    bool? ndefAvailable,
    String? ndefType,
    int? ndefCapacity,
    String? mifareType,
    List<String>? availableTechnologies,
    Map<String, String>? rawMetadata,
  }) {
    return NfcCard(
      id: id ?? this.id,
      type: type ?? this.type,
      standard: standard ?? this.standard,
      technology: technology ?? this.technology,
      manufacturer: manufacturer ?? this.manufacturer,
      atqa: atqa ?? this.atqa,
      sak: sak ?? this.sak,
      historicalBytes: historicalBytes ?? this.historicalBytes,
      systemCode: systemCode ?? this.systemCode,
      protocolInfo: protocolInfo ?? this.protocolInfo,
      applicationData: applicationData ?? this.applicationData,
      ndefAvailable: ndefAvailable ?? this.ndefAvailable,
      ndefType: ndefType ?? this.ndefType,
      ndefCapacity: ndefCapacity ?? this.ndefCapacity,
      mifareType: mifareType ?? this.mifareType,
      availableTechnologies:
          availableTechnologies ?? this.availableTechnologies,
      rawMetadata: rawMetadata ?? this.rawMetadata,
    );
  }
}
