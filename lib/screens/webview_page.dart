import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../services/auth_service.dart';
import '../services/url_service.dart';
import '../services/credentials_service.dart';
import '../services/encryption_service.dart';
import 'url_input_page.dart';
import 'credentials_page.dart';

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late final WebViewController _controller;

  final AuthService _authService = AuthService();
  final UrlService _urlService = UrlService();
  final CredentialsService _credentialsService = CredentialsService();

  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  String? _currentBaseUrl;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.white)
          ..setUserAgent(
            'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/91.0.4472.120 Mobile Safari/537.36',
          )
          ..enableZoom(true)
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (request) {
                debugPrint('➡️ Navigation: ${request.url}');
                return NavigationDecision.navigate;
              },
              onPageStarted: (_) {
                setState(() {
                  _isLoading = true;
                  _hasError = false;
                  _errorMessage = null;
                });
              },
              onPageFinished: (_) {
                setState(() => _isLoading = false);
              },
              onWebResourceError: (error) {
                if (error.errorType == WebResourceErrorType.hostLookup ||
                    error.errorType == WebResourceErrorType.connect ||
                    error.errorType == WebResourceErrorType.timeout ||
                    error.errorType == WebResourceErrorType.unknown) {
                  setState(() {
                    _isLoading = false;
                    _hasError = true;
                    _errorMessage = _mapErrorToMessage(error);
                  });
                }
              },
            ),
          );

    _loadSavedUrl();
  }

  Future<void> _loadSavedUrl() async {
    final baseUrl = await _urlService.getBaseUrl();
    final phone = await _authService.getPhoneNumber();
    final userId = await _credentialsService.getUserId();
    final password = await _credentialsService.getPassword();
    final database = await _credentialsService.getDatabase();

    if (!mounted) return;

    if (baseUrl == null || baseUrl.isEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const UrlInputPage()),
      );
      return;
    }

    _currentBaseUrl = baseUrl;

    final uri = Uri.tryParse(baseUrl);
    if (uri == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid URL')));
      return;
    }

    /// � Add ALL parameters to URL (GET) so they survive redirects
    final queryParams = <String, String>{};

    if (database != null && database.isNotEmpty) {
      queryParams['DB'] = database.toUpperCase().trim();
    }

    if (phone != null && phone.isNotEmpty) {
      queryParams['cell'] = phone;
    }

    if (userId != null && password != null) {
      queryParams['mid'] = userId;
      queryParams['muid'] = EncryptionService.encryptPassword(password);
    }

    final finalUri = uri.replace(queryParameters: queryParams);

    debugPrint('════════════════════════════════════');
    debugPrint('🔐 LOGIN REQUEST (ALL IN URL)');
    debugPrint('URL: $finalUri');
    debugPrint('════════════════════════════════════');

    /// ✅ All parameters in URL - survives redirects
    _controller.loadRequest(finalUri);
  }

  String _mapErrorToMessage(WebResourceError error) {
    if (error.errorType == WebResourceErrorType.hostLookup) {
      return 'Unable to resolve server address.';
    }
    if (error.errorType == WebResourceErrorType.connect) {
      return 'No internet connection.';
    }
    if (error.errorType == WebResourceErrorType.timeout) {
      return 'Request timed out.';
    }
    return 'Unable to load page.';
  }

  Future<void> _retry() async => _loadSavedUrl();

  Future<void> _changeCredentials() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CredentialsPage()),
    ).then((_) => _loadSavedUrl());
  }

  Future<void> _changeBaseUrl() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UrlInputPage()),
    ).then((_) => _loadSavedUrl());
  }

  Future<bool> _onWillPop() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    return true;
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('About'),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Galaxy ERP Solution Suite',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text('Version: 2.0.0'),
                SizedBox(height: 16),
                Text(
                  'A mobile application for accessing Galaxy ERP solutions.',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _onWillPop() && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: Colors.blue),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.settings, color: Colors.white, size: 48),
                    SizedBox(height: 8),
                    Text(
                      'Settings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Galaxy ERP Solution Suite',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Text(
                  'Current URL:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  _currentBaseUrl ?? 'Not set',
                  style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.link, color: Colors.blue),
                title: const Text('Change Base URL'),
                subtitle: const Text('Update the application URL'),
                onTap: () {
                  Navigator.pop(context); // Close drawer
                  _changeBaseUrl();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Change Credentials'),
                subtitle: const Text('Update login credentials'),
                onTap: () {
                  Navigator.pop(context); // Close drawer
                  _changeCredentials();
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info_outline, color: Colors.blue),
                title: const Text('About'),
                subtitle: const Text('Galaxy ERP Solution Suite v2.0.0'),
                onTap: () {
                  Navigator.pop(context); // Close drawer
                  _showAboutDialog();
                },
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_hasError)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 64),
                    const SizedBox(height: 16),
                    Text(_errorMessage ?? ''),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
          ],
        ),
        floatingActionButton: Builder(
          builder:
              (context) => FloatingActionButton(
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                backgroundColor: Colors.blue,
                child: const Icon(Icons.menu, color: Colors.white),
              ),
        ),
      ),
    );
  }
}
