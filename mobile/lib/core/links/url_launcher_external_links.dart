import 'package:url_launcher/url_launcher.dart';
import 'external_links.dart';

class UrlLauncherExternalLinks implements ExternalLinks {
  const UrlLauncherExternalLinks();

  // Il n'existe pas de lien universel « boîte mail » : Gmail sur le web.
  static final _mailbox = Uri.parse('https://mail.google.com/');

  @override
  Future<void> openMailbox() => _open(_mailbox);

  @override
  Future<void> call(String phoneNumber) => _open(Uri(scheme: 'tel', path: phoneNumber));

  @override
  Future<void> directions(String destination) => _open(Uri.https(
      'www.google.com', '/maps/dir/', {'api': '1', 'destination': destination}));

  @override
  Future<void> openWeb(String url) => _open(Uri.parse(url));

  Future<void> _open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
