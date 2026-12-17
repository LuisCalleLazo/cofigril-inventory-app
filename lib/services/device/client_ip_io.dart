import 'dart:io';

/// Devuelve la IPv4 de la red local, priorizando rangos privados
/// (192.168.x.x, 10.x.x.x, 172.16-31.x.x) y descartando loopback / link-local.
Future<String?> getLocalIpv4() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
    includeLoopback: false,
    includeLinkLocal: false,
  );

  final candidates = <String>[];
  for (final interface in interfaces) {
    final name = interface.name.toLowerCase();
    // Interfaces virtuales comunes (docker, vmware, virtualbox, etc.)
    final isVirtual =
        name.startsWith('docker') ||
        name.startsWith('br-') ||
        name.startsWith('veth') ||
        name.startsWith('vmnet') ||
        name.startsWith('vbox') ||
        name.contains('virtual');
    if (isVirtual) continue;

    for (final address in interface.addresses) {
      if (!address.isLoopback) candidates.add(address.address);
    }
  }

  if (candidates.isEmpty) return null;

  int priority(String ip) {
    if (ip.startsWith('192.168.')) return 0;
    if (ip.startsWith('10.')) return 1;
    final parts = ip.split('.');
    final second = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    if (ip.startsWith('172.') && second >= 16 && second <= 31) return 2;
    return 3;
  }

  candidates.sort((a, b) => priority(a).compareTo(priority(b)));
  return candidates.first;
}
