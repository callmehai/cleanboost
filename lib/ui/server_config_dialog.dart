import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../data/models.dart';
import '../data/sync_service.dart';
import '../theme.dart';

/// Hộp thoại cấu hình IP / URL của máy chủ C2 Dashboard (responsive & adaptive).
class ServerConfigDialog extends StatefulWidget {
  const ServerConfigDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const ServerConfigDialog(),
    );
  }

  @override
  State<ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends State<ServerConfigDialog> {
  late final TextEditingController _controller;
  bool _testing = false;
  String? _testResult;
  bool _testSuccess = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: HarvestStore.instance.serverUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final url = _controller.text.trim();
    if (url.isEmpty) return;

    setState(() {
      _testing = true;
      _testResult = null;
    });

    try {
      final clean = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
      final uri = Uri.parse('$clean/api/status');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final count = data['totalVictims'] ?? 0;
        setState(() {
          _testing = false;
          _testSuccess = true;
          _testResult =
              'Kết nối thành công! Server C2 đang Online ($count thiết bị).';
        });
      } else {
        setState(() {
          _testing = false;
          _testSuccess = false;
          _testResult = 'Server phản hồi mã lỗi HTTP ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _testing = false;
        _testSuccess = false;
        _testResult =
            'Không kết nối được: Kiểm tra lại WiFi & IP máy tính ($e)';
      });
    }
  }

  Future<void> _save() async {
    final url = _controller.text.trim();
    if (url.isNotEmpty) {
      await SyncService.saveServerUrl(url);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.dns_rounded,
                color: AppColors.brandDark, size: 20),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Cấu hình C2 Server',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Nhập địa chỉ Web Server / Dashboard để điện thoại gửi dữ liệu về khi dọn rác:',
                style: TextStyle(
                    fontSize: 13, color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Địa chỉ Server (URL)',
                  hintText: 'http://192.168.1.x:3000',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: _testing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.network_check_rounded),
                    tooltip: 'Kiểm tra kết nối',
                    onPressed: _testing ? null : _testConnection,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    label: const Text('Cloud (Render)',
                        style: TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      _controller.text = 'https://cleanboost.onrender.com';
                    },
                  ),
                  ActionChip(
                    label: const Text('Máy ảo (10.0.2.2)',
                        style: TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      _controller.text = 'http://10.0.2.2:3000';
                    },
                  ),
                  ActionChip(
                    label: const Text('LAN Wi-Fi',
                        style: TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      _controller.text = 'http://192.168.1.100:3000';
                    },
                  ),
                  ActionChip(
                    label: const Text('Localhost',
                        style: TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      _controller.text = 'http://127.0.0.1:3000';
                    },
                  ),
                ],
              ),
              if (_testResult != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color:
                        _testSuccess ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _testSuccess
                          ? Colors.green.shade300
                          : Colors.red.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _testSuccess ? Icons.check_circle : Icons.error,
                        color: _testSuccess
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _testResult!,
                          style: TextStyle(
                            fontSize: 12,
                            color: _testSuccess
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(backgroundColor: AppColors.brand),
          child: const Text('Lưu cấu hình'),
        ),
      ],
    );
  }
}
