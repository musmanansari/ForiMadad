/// Builders for `tel:` / WhatsApp deep links used by the provider screen.
library;

Uri telUri(String phone) => Uri(scheme: 'tel', path: phone);

/// WhatsApp deep link with a pre-filled greeting message:
/// https://wa.me/92300xxxxxxx?text=...
Uri whatsAppUri({required String name, required String phone}) {
  String digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.startsWith('0')) digits = digits.substring(1);
  if (!digits.startsWith('92')) digits = '92$digits';

  final String message =
      'Salam $name! I found your profile on ForiMadad and I would '
          'like to book your service.';
  return Uri.parse('https://wa.me/$digits?text=${Uri.encodeComponent(message)}');
}

/// Opens Google Maps at the given coordinates.
Uri openMapsUri(double latitude, double longitude) {
  return Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
  );
}
