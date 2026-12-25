import 'dart:io';

// Egy IPv6-előfizető legalább ekkora (/64-es) tartományt kap.
const int _ipv6NetworkBytes = 8;

/// Az [ip] cím hálózata a próbálkozás-korlátokhoz (ADR 0060 D4).
///
/// IPv4-nél maga a cím. IPv6-nál az első 64 bit: egy előfizető ezen belül
/// szabadon vált címet, így a teljes cím korlátja semmit nem érne. Nem
/// IP-cím szövegnél (ismeretlen kapcsolat) maga a szöveg.
String clientNetworkOf(String ip) {
  final address = InternetAddress.tryParse(ip);
  if (address == null || address.type != InternetAddressType.IPv6) return ip;
  final hex = [
    for (final byte in address.rawAddress.take(_ipv6NetworkBytes))
      byte.toRadixString(16).padLeft(2, '0'),
  ].join();
  return '$hex/64';
}
