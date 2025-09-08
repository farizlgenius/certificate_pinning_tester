import 'package:cert_test/logging_cert_pinning.dart';
import 'package:flutter/material.dart';
import 'package:http_certificate_pinning/http_certificate_pinning.dart';

const url =
    "https://cloud.google.com/free?utm_source=google&utm_medium=cpc&utm_campaign=japac-TH-all-en-dr-BKWS-all-core-trial-EXA-dr-1710102&utm_content=text-ad-none-none-DEV_c-CRE_602345109763-ADGP_Hybrid+%7C+BKWS+-+EXA+%7C+Txt+-GCP-General-core+brand-main-KWID_43700071562408601-kwd-6458750523&userloc_9074692-network_g&utm_term=KW_google+cloud&gclsrc=aw.ds&gad_source=1&gad_campaignid=12297519345&gclid=CjwKCAjwkvbEBhApEiwAKUz6-00oQZMFawgd446g-sJAYjwvADFRcZVUXaJIqT6a8ej4n4x_jcQ74RoCkBMQAvD_BwE&hl=en";
const List<String> certList = [
  "b8bb81876833873942045a8df8f06219e00602ebcb4384c7abc24f18379c87f5",
  "f700c97434575ebe70a70ed29ba82d44f1ce1455c3d9063f836895a1c6b57f26",
  "d263c5f65811fcf22b6cdb13d1cc4d3f160a2d0478d36d840f043feaff48e74d"
];

Future<String> checkCertificate(
    String url, List<String> allowedSHAFingerprints) async {
  try {
    final result = await LoggingHttpCertificatePinning.checkAndLog(
      serverURL: url,
      sha: SHA.SHA256,
      allowedSHAFingerprints: certList,
      timeout: 60,
    );
    print('Result from library: $result');
    return result;
  } catch (e) {
    print('Pinning failed: $e');
    return e.toString();
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Certificate Pinning Test',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Certificate Pinning Test'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _status = "Press the button to test certificate pinning";

  Future<void> _testCertificate() async {
    setState(() {
      _status = "Checking certificate...";
    });

    String isSecure = await checkCertificate(url, certList);

    setState(() {
      // _status =
      //     isSecure ? "✅ Connection is secure" : "❌ Certificate check failed";
      _status = isSecure;
      print(isSecure);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Text(
          _status,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _testCertificate,
        tooltip: 'Test Certificate',
        child: const Icon(Icons.security),
      ),
    );
  }
}
