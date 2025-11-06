import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class MerchantDetailScreen extends StatefulWidget {
  final String merchantId;
  final String merchantName;
  final String merchantSlug;

  const MerchantDetailScreen({
    super.key,
    required this.merchantId,
    required this.merchantName,
    required this.merchantSlug,
  });

  @override
  State<MerchantDetailScreen> createState() => _MerchantDetailScreenState();
}

class _MerchantDetailScreenState extends State<MerchantDetailScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.parse(request.url);

            // Interceptar esquemas especiales (whatsapp, tel, mailto, etc)
            if (uri.scheme == 'whatsapp' ||
                uri.scheme == 'tel' ||
                uri.scheme == 'mailto' ||
                uri.scheme == 'sms') {
              _launchExternalUrl(request.url);
              return NavigationDecision.prevent;
            }

            // Interceptar URLs de WhatsApp Web
            if (uri.host.contains('wa.me') ||
                uri.host.contains('web.whatsapp.com') ||
                uri.host.contains('api.whatsapp.com')) {
              _launchExternalUrl(request.url);
              return NavigationDecision.prevent;
            }

            // si es de google maps
            if (uri.host.contains('maps.app.goo.gl') ||
                uri.host.contains('maps.google.com')) {
              _launchExternalUrl(request.url);
              return NavigationDecision.prevent;
            }

            // Permitir navegación normal HTTP/HTTPS
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.parse('https://regateo.online/merchant/${widget.merchantSlug}'),
      );
  }

  Future<void> _launchExternalUrl(String urlString) async {
    try {
      final url = Uri.parse(urlString);
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al abrir: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.merchantName),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
