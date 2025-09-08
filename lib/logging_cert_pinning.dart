import 'dart:io';
import 'dart:convert';
import 'package:http_certificate_pinning/http_certificate_pinning.dart';
import 'package:crypto/crypto.dart';

class LoggingHttpCertificatePinning {
  static Future<String> checkAndLog({
    required String serverURL,
    required SHA sha,
    required List<String> allowedSHAFingerprints,
    Map<String, String>? headerHttp,
    int timeout = 50,
  }) async {
    // 1. Extract host and port
    final uri = Uri.parse(serverURL);
    final host = uri.host;
    final port = uri.port == 0 ? 443 : uri.port;

    // 2. Connect with SecureSocket to retrieve the certificate
    final socket = await SecureSocket.connect(
      host,
      port,
      timeout: Duration(seconds: timeout),
    );

    final cert = socket.peerCertificate;
    if (cert == null) {
      socket.destroy();
      throw Exception('No certificate retrieved from server.');
    }

    // 3. Print certificate details
    print('--- Certificate from $host:$port ---');
    print('Subject: ${cert.subject}');
    print('Issuer: ${cert.issuer}');
    print('Valid from: ${cert.startValidity}');
    print('Valid until: ${cert.endValidity}');
    print('DER length: ${cert.der.length} bytes');

    // 4. Compute fingerprint (SHA-256 or SHA-1)
    final digestBytes = sha == SHA.SHA256
        ? sha256.convert(cert.der).bytes
        : sha1.convert(cert.der).bytes;
    final fingerprint = digestBytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join('');
    print('Computed fingerprint (${sha.name}): $fingerprint');

    socket.destroy();

    // 5. Compare against allowed fingerprints
    final matches = allowedSHAFingerprints.any((allowed) {
      return allowed.toUpperCase() == fingerprint;
    });

    if (!matches) {
      print('Certificate fingerprint does not match allowed pins.');
    }

    // 6. Delegate to the original library to complete the check
    print('header value : $headerHttp');
    return await HttpCertificatePinning.check(
      serverURL: serverURL,
      //headerHttp: headerHttp,
      headerHttp: <String, String>{},
      sha: sha,
      allowedSHAFingerprints: allowedSHAFingerprints,
      timeout: timeout,
    );
  }
}
