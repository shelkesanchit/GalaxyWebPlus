import 'package:flutter/material.dart';
import '../services/url_service.dart';
import '../services/credentials_service.dart';
import 'credentials_page.dart';
import 'webview_page.dart';

class UrlInputPage extends StatefulWidget {
  const UrlInputPage({super.key});

  @override
  State<UrlInputPage> createState() => _UrlInputPageState();
}

class _UrlInputPageState extends State<UrlInputPage> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  bool _saving = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedUrl();
  }

  Future<void> _loadSavedUrl() async {
    final savedUrl = await UrlService().getBaseUrl();
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _urlController.text = savedUrl;
    }
    setState(() {
      _loading = false;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  String? _validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) return 'Please enter a URL';
    final text = value.trim();
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      return 'Enter a valid http or https URL';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
    });
    final url = _urlController.text.trim();
    await UrlService().setBaseUrl(url);
    if (!mounted) return;

    // Check if credentials already exist
    final hasCredentials = await CredentialsService().hasCredentials();
    if (!mounted) return;

    if (hasCredentials) {
      // Navigate back to WebView with existing credentials
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WebViewPage()),
        (route) => false,
      );
    } else {
      // Navigate to credentials page if no credentials exist
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const CredentialsPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Service URL')),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Paste the base URL to load after login. You can change this later from the menu.',
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _urlController,
                        decoration: const InputDecoration(
                          labelText: 'Base URL',
                          hintText: 'https://example.com/app',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.url,
                        validator: _validateUrl,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child:
                            _saving
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Text('Save and Continue'),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
