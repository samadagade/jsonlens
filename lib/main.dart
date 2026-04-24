// import 'dart:convert';

// import 'package:flutter/material.dart';

// import 'package:flutter/foundation.dart';
// import 'package:flutter/services.dart';
// import 'package:http/http.dart' as http;
// import 'package:share_plus/share_plus.dart';
// import 'package:universal_html/html.dart' as html;

// void main() {
//   runApp(const MainApp());
// }
// class MainApp extends StatelessWidget {
//   const MainApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       home: JsonProViewerApp(),
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }











// lib/main.dart

// ✅ Single-file Flutter JSON Viewer (Mobile + Desktop + Web)
// Features:
// - Paste JSON, Parse, Pretty, Minify
// - Load JSON from URL (http)
// - Search + Tree viewer (expandable)
// - Copy input/output
// - ✅ Download JSON:
//    - Web: downloads .json file in browser
//    - Mobile/Desktop: opens Share/Save dialog with .json file (no dart:io needed)

// pubspec.yaml dependencies:
//   http: ^1.2.2
//   share_plus: ^10.0.2
//   universal_html: ^2.2.4
//   cross_file: ^0.3.4+2   (optional but recommended)



// class JsonProViewerApp extends StatelessWidget {
//   const JsonProViewerApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'JSONLens',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
//       home: const JsonProSinglePage(),
//     );
//   }
// }

// class JsonProSinglePage extends StatefulWidget {
//   const JsonProSinglePage({super.key});

//   @override
//   State<JsonProSinglePage> createState() => _JsonProSinglePageState();
// }

// class _JsonProSinglePageState extends State<JsonProSinglePage> {
//   final _jsonCtrl = TextEditingController(
//     text: const JsonEncoder.withIndent('  ').convert({
//       "user": {"id": 1, "name": "Alice", "active": true},
//       "items": [
//         {"sku": "A1", "qty": 2, "price": 9.99},
//         {"sku": "B2", "qty": 1, "price": 19.5}
//       ],
//       "meta": {"createdAt": "2026-01-09", "tags": ["new", "vip"]},
//       "nullable": null
//     }),
//   );

//   final _searchCtrl = TextEditingController();
//   final _urlCtrl =
//       TextEditingController(text: "https://jsonplaceholder.typicode.com/todos/1");

//   dynamic _parsed;
//   String? _error;

//   String _search = '';
//   bool _matchesOnly = true;
//   bool _expandAll = false;
//   bool _loadingUrl = false;

//   @override
//   void dispose() {
//     _jsonCtrl.dispose();
//     _searchCtrl.dispose();
//     _urlCtrl.dispose();
//     super.dispose();
//   }

//   // ---------- Helpers ----------
//   void _snack(String msg) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
//     );
//   }

//   Future<void> _copy(String text, {String label = "Copied"}) async {
//     await Clipboard.setData(ClipboardData(text: text));
//     _snack(label);
//   }

//   Future<void> _pasteToInput() async {
//     final data = await Clipboard.getData(Clipboard.kTextPlain);
//     final text = data?.text;
//     if (text == null || text.trim().isEmpty) {
//       _snack("Clipboard is empty");
//       return;
//     }
//     setState(() => _jsonCtrl.text = text);
//     _snack("Pasted");
//   }

//   void _clearAll() {
//     setState(() {
//       _jsonCtrl.clear();
//       _searchCtrl.clear();
//       _search = '';
//       _parsed = null;
//       _error = null;
//     });
//   }

//   void _parse() {
//     setState(() {
//       _error = null;
//       _parsed = null;
//     });

//     final raw = _jsonCtrl.text.trim();
//     if (raw.isEmpty) {
//       setState(() => _error = "Paste JSON first.");
//       return;
//     }

//     try {
//       final decoded = jsonDecode(raw);
//       setState(() => _parsed = decoded);
//       _snack("Parsed successfully");
//     } catch (e) {
//       setState(() => _error = "Invalid JSON: $e");
//     }
//   }

//   void _pretty() {
//     final raw = _jsonCtrl.text.trim();
//     if (raw.isEmpty) return;
//     try {
//       final decoded = jsonDecode(raw);
//       final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
//       setState(() => _jsonCtrl.text = pretty);
//       _snack("Pretty formatted");
//     } catch (_) {
//       _snack("Cannot format: invalid JSON");
//     }
//   }

//   void _minify() {
//     final raw = _jsonCtrl.text.trim();
//     if (raw.isEmpty) return;
//     try {
//       final decoded = jsonDecode(raw);
//       final min = jsonEncode(decoded);
//       setState(() => _jsonCtrl.text = min);
//       _snack("Minified");
//     } catch (_) {
//       _snack("Cannot minify: invalid JSON");
//     }
//   }

//   Future<void> _loadFromUrl() async {
//     final urlText = _urlCtrl.text.trim();
//     if (urlText.isEmpty) {
//       _snack("Enter a URL");
//       return;
//     }

//     Uri uri;
//     try {
//       uri = Uri.parse(urlText);
//       if (!uri.hasScheme) {
//         _snack("URL must start with http:// or https://");
//         return;
//       }
//       if (!(uri.scheme == 'http' || uri.scheme == 'https')) {
//         _snack("Only http/https URLs supported");
//         return;
//       }
//     } catch (_) {
//       _snack("Invalid URL");
//       return;
//     }

//     setState(() {
//       _loadingUrl = true;
//       _error = null;
//     });

//     try {
//       final res = await http.get(uri, headers: const {"Accept": "application/json"});

//       if (res.statusCode < 200 || res.statusCode >= 300) {
//         setState(() =>
//             _error = "HTTP ${res.statusCode}: ${res.reasonPhrase ?? ''}".trim());
//         _snack("Failed to load");
//         return;
//       }

//       final decoded = jsonDecode(res.body);
//       final pretty = const JsonEncoder.withIndent('  ').convert(decoded);

//       setState(() {
//         _jsonCtrl.text = pretty;
//         _parsed = decoded;
//         _error = null;
//       });

//       _snack("Loaded from URL");
//     } catch (e) {
//       setState(() => _error = "Load error: $e");
//       _snack("Error loading URL");
//     } finally {
//       if (mounted) setState(() => _loadingUrl = false);
//     }
//   }

//   // ✅ Download JSON cross-platform in a single file:
//   // - Web: browser download using Blob + AnchorElement
//   // - Mobile/Desktop: Share/Save dialog using XFile.fromData
//   Future<void> _downloadJson() async {
//     // Prefer parsed output; fallback to input text
//     String content;
//     String baseName;

//     if (_parsed != null) {
//       content = const JsonEncoder.withIndent('  ').convert(_parsed);
//       baseName = "parsed_json";
//     } else {
//       final raw = _jsonCtrl.text.trim();
//       if (raw.isEmpty) {
//         _snack("Nothing to download");
//         return;
//       }
//       try {
//         final decoded = jsonDecode(raw);
//         content = const JsonEncoder.withIndent('  ').convert(decoded);
//         baseName = "input_json";
//       } catch (_) {
//         content = raw; // download as-is
//         baseName = "input_text";
//       }
//     }

//     final ts = DateTime.now().toIso8601String().replaceAll(':', '-');
//     final filename = "$baseName-$ts.json";

//     try {
//       if (kIsWeb) {
//         final bytes = utf8.encode(content);
//         final blob = html.Blob([bytes], 'application/json;charset=utf-8');
//         final url = html.Url.createObjectUrlFromBlob(blob);

//         final a = html.AnchorElement(href: url)
//           ..download = filename
//           ..style.display = 'none';

//         html.document.body?.children.add(a);
//         a.click();
//         a.remove();
//         html.Url.revokeObjectUrl(url);

//         _snack("Download started");
//       } else {
//         final data = Uint8List.fromList(utf8.encode(content));
//         final xfile = XFile.fromData(
//           data,
//           mimeType: "application/json",
//           name: filename,
//         );

//         await Share.shareXFiles([xfile], text: "JSON export");
//         _snack("Export opened");
//       }
//     } catch (e) {
//       _snack("Download failed: $e");
//     }
//   }

//   int _nodeCount(dynamic v) {
//     if (v is Map) {
//       int c = 1;
//       for (final x in v.values) c += _nodeCount(x);
//       return c;
//     }
//     if (v is List) {
//       int c = 1;
//       for (final x in v) c += _nodeCount(x);
//       return c;
//     }
//     return 1;
//   }

//   bool _subtreeHasMatch(String label, dynamic value, String q) {
//     if (q.trim().isEmpty) return true;
//     final ql = q.toLowerCase();

//     bool hit(String key, dynamic val) {
//       final k = key.toLowerCase();
//       final v = (val == null ? 'null' : val.toString()).toLowerCase();
//       return k.contains(ql) || v.contains(ql);
//     }

//     if (hit(label, value)) return true;

//     if (value is Map) {
//       for (final e in value.entries) {
//         if (_subtreeHasMatch(e.key.toString(), e.value, q)) return true;
//       }
//     } else if (value is List) {
//       for (int i = 0; i < value.length; i++) {
//         if (_subtreeHasMatch("[$i]", value[i], q)) return true;
//       }
//     }
//     return false;
//   }

//   // ---------- UI ----------
//   @override
//   Widget build(BuildContext context) {
//     final isWide = MediaQuery.of(context).size.width >= 980;
//     final nodes = _parsed == null ? 0 : _nodeCount(_parsed);

//     final toolbar = _TopToolbar(
//       onParse: _parse,
//       onPretty: _pretty,
//       onMinify: _minify,
//       onDownload: _downloadJson,
//       onCopyInput: () => _copy(_jsonCtrl.text, label: "Input copied"),
//       onPasteInput: _pasteToInput,
//       onClear: _clearAll,
//       onCopyOutput: _parsed == null
//           ? null
//           : () => _copy(
//                 const JsonEncoder.withIndent('  ').convert(_parsed),
//                 label: "Output copied",
//               ),
//     );

//     final inputPane = _InputPane(
//       controller: _jsonCtrl,
//       error: _error,
//       toolbar: toolbar,
//       urlController: _urlCtrl,
//       loadingUrl: _loadingUrl,
//       onFetchUrl: _loadFromUrl,
//       onCopyUrl: () => _copy(_urlCtrl.text.trim(), label: "URL copied"),
//     );

//     final viewerPane = _ViewerPane(
//       parsed: _parsed,
//       nodes: nodes,
//       searchController: _searchCtrl,
//       search: _search,
//       onSearchChanged: (v) => setState(() => _search = v),
//       matchesOnly: _matchesOnly,
//       onMatchesOnlyChanged: (v) => setState(() => _matchesOnly = v),
//       expandAll: _expandAll,
//       onExpandAllChanged: (v) => setState(() => _expandAll = v),
//       subtreeHasMatch: _subtreeHasMatch,
//       copy: (text, {label = "Copied"}) => _copy(text, label: label),
//     );

//     return Scaffold(
//       appBar: AppBar(title: const Text("JsonLens")),
//       body: SafeArea(
//         child: isWide
//             ? Row(
//                 children: [
//                   Expanded(child: inputPane),
//                   const VerticalDivider(width: 1),
//                   Expanded(child: viewerPane),
//                 ],
//               )
//             : Column(
//                 children: [
//                   Expanded(child: inputPane),
//                   const Divider(height: 1),
//                   Expanded(child: viewerPane),
//                 ],
//               ),
//       ),
//     );
//   }
// }

// class _TopToolbar extends StatelessWidget {
//   final VoidCallback onParse;
//   final VoidCallback onPretty;
//   final VoidCallback onMinify;
//   final Future<void> Function() onDownload;

//   final VoidCallback onCopyInput;
//   final Future<void> Function() onPasteInput;
//   final VoidCallback onClear;
//   final VoidCallback? onCopyOutput;

//   const _TopToolbar({
//     required this.onParse,
//     required this.onPretty,
//     required this.onMinify,
//     required this.onDownload,
//     required this.onCopyInput,
//     required this.onPasteInput,
//     required this.onClear,
//     required this.onCopyOutput,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Theme.of(context).colorScheme.surface,
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         child: Row(
//           children: [
//             FilledButton.icon(
//               onPressed: onParse,
//               icon: const Icon(Icons.play_arrow),
//               label: const Text("Parse"),
//             ),
//             const SizedBox(width: 8),
//             OutlinedButton.icon(
//               onPressed: onPretty,
//               icon: const Icon(Icons.format_align_left),
//               label: const Text("Pretty"),
//             ),
//             const SizedBox(width: 8),
//             OutlinedButton.icon(
//               onPressed: onMinify,
//               icon: const Icon(Icons.compress),
//               label: const Text("Minify"),
//             ),
//             const SizedBox(width: 12),
//             FilledButton.tonalIcon(
//               onPressed: onDownload,
//               icon: const Icon(Icons.download),
//               label: const Text("Download"),
//             ),
//             const SizedBox(width: 12),
//             IconButton(
//               tooltip: "Copy input",
//               onPressed: onCopyInput,
//               icon: const Icon(Icons.copy),
//             ),
//             IconButton(
//               tooltip: "Paste",
//               onPressed: onPasteInput,
//               icon: const Icon(Icons.content_paste),
//             ),
//             IconButton(
//               tooltip: "Clear",
//               onPressed: onClear,
//               icon: const Icon(Icons.delete_outline),
//             ),
//             const SizedBox(width: 8),
//             if (onCopyOutput != null)
//               FilledButton.tonalIcon(
//                 onPressed: onCopyOutput,
//                 icon: const Icon(Icons.copy_all),
//                 label: const Text("Copy output"),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _InputPane extends StatelessWidget {
//   final TextEditingController controller;
//   final String? error;
//   final Widget toolbar;

//   final TextEditingController urlController;
//   final bool loadingUrl;
//   final VoidCallback onFetchUrl;
//   final VoidCallback onCopyUrl;

//   const _InputPane({
//     required this.controller,
//     required this.error,
//     required this.toolbar,
//     required this.urlController,
//     required this.loadingUrl,
//     required this.onFetchUrl,
//     required this.onCopyUrl,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         toolbar,
//         Expanded(
//           child: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Card(
//               clipBehavior: Clip.antiAlias,
//               child: Column(
//                 children: [
//                   ListTile(
//                     title: const Text("Input"),
//                     subtitle: Text(
//                       "Paste JSON OR fetch from URL",
//                       style: TextStyle(
//                         color: Theme.of(context).colorScheme.onSurfaceVariant,
//                       ),
//                     ),
//                     leading: const Icon(Icons.code),
//                   ),
//                   const Divider(height: 1),
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: urlController,
//                             decoration: const InputDecoration(
//                               labelText: "Load JSON from URL",
//                               hintText: "https://api.example.com/data",
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.link),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         FilledButton.icon(
//                           onPressed: loadingUrl ? null : onFetchUrl,
//                           icon: loadingUrl
//                               ? const SizedBox(
//                                   width: 18,
//                                   height: 18,
//                                   child:
//                                       CircularProgressIndicator(strokeWidth: 2),
//                                 )
//                               : const Icon(Icons.download),
//                           label: Text(loadingUrl ? "Loading" : "Fetch"),
//                         ),
//                         const SizedBox(width: 8),
//                         IconButton(
//                           tooltip: "Copy URL",
//                           onPressed: onCopyUrl,
//                           icon: const Icon(Icons.copy),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: Align(
//                       alignment: Alignment.centerLeft,
//                       child: Text(
//                         "Tip: URL should return JSON text.",
//                         style: TextStyle(
//                           color: Theme.of(context).colorScheme.onSurfaceVariant,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Expanded(
//                     child: Padding(
//                       padding: const EdgeInsets.all(12),
//                       child: TextField(
//                         controller: controller,
//                         expands: true,
//                         maxLines: null,
//                         minLines: null,
//                         style: const TextStyle(fontFamily: 'monospace'),
//                         decoration: InputDecoration(
//                           border: const OutlineInputBorder(),
//                           hintText: r'{"hello":"world"}',
//                           errorText: error,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _ViewerPane extends StatelessWidget {
//   final dynamic parsed;
//   final int nodes;

//   final TextEditingController searchController;
//   final String search;
//   final ValueChanged<String> onSearchChanged;

//   final bool matchesOnly;
//   final ValueChanged<bool> onMatchesOnlyChanged;

//   final bool expandAll;
//   final ValueChanged<bool> onExpandAllChanged;

//   final bool Function(String label, dynamic value, String q) subtreeHasMatch;
//   final void Function(String text, {String label}) copy;

//   const _ViewerPane({
//     required this.parsed,
//     required this.nodes,
//     required this.searchController,
//     required this.search,
//     required this.onSearchChanged,
//     required this.matchesOnly,
//     required this.onMatchesOnlyChanged,
//     required this.expandAll,
//     required this.onExpandAllChanged,
//     required this.subtreeHasMatch,
//     required this.copy,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(12),
//       child: Card(
//         clipBehavior: Clip.antiAlias,
//         child: Column(
//           children: [
//             ListTile(
//               leading: const Icon(Icons.account_tree_outlined),
//               title: const Text("Viewer"),
//               subtitle: Text(
//                 parsed == null
//                     ? "Parse JSON to view it."
//                     : "Browse, search, copy values & paths.",
//                 style: TextStyle(
//                   color: Theme.of(context).colorScheme.onSurfaceVariant,
//                 ),
//               ),
//               trailing: parsed == null
//                   ? null
//                   : Wrap(
//                       spacing: 8,
//                       children: [
//                         Chip(
//                           label: Text("Root: ${parsed.runtimeType}"),
//                           visualDensity: VisualDensity.compact,
//                         ),
//                         Chip(
//                           label: Text("Nodes: $nodes"),
//                           visualDensity: VisualDensity.compact,
//                         ),
//                       ],
//                     ),
//             ),
//             const Divider(height: 1),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
//               child: Column(
//                 children: [
//                   TextField(
//                     controller: searchController,
//                     onChanged: onSearchChanged,
//                     decoration: InputDecoration(
//                       prefixIcon: const Icon(Icons.search),
//                       hintText: "Search keys/values…",
//                       border: const OutlineInputBorder(),
//                       suffixIcon: search.isEmpty
//                           ? null
//                           : IconButton(
//                               tooltip: "Clear search",
//                               onPressed: () {
//                                 searchController.clear();
//                                 onSearchChanged('');
//                               },
//                               icon: const Icon(Icons.close),
//                             ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: SwitchListTile.adaptive(
//                           contentPadding: EdgeInsets.zero,
//                           title: const Text("Matches only"),
//                           subtitle: const Text("Hide non-matching branches"),
//                           value: matchesOnly,
//                           onChanged: onMatchesOnlyChanged,
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: SwitchListTile.adaptive(
//                           contentPadding: EdgeInsets.zero,
//                           title: const Text("Expand all"),
//                           subtitle: const Text("Open everything (heavy)"),
//                           value: expandAll,
//                           onChanged: onExpandAllChanged,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const Divider(height: 1),
//             Expanded(
//               child: parsed == null
//                   ? const Center(child: Text("Nothing to show yet. Parse JSON first."))
//                   : ListView(
//                       padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
//                       children: [
//                         _JsonNodePro(
//                           label: r'$',
//                           path: r'$',
//                           value: parsed,
//                           search: search,
//                           matchesOnly: matchesOnly,
//                           expandAll: expandAll,
//                           subtreeHasMatch: subtreeHasMatch,
//                           copy: copy,
//                         ),
//                       ],
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _JsonNodePro extends StatelessWidget {
//   final String label;
//   final String path;
//   final dynamic value;

//   final String search;
//   final bool matchesOnly;
//   final bool expandAll;

//   final bool Function(String label, dynamic value, String q) subtreeHasMatch;
//   final void Function(String text, {String label}) copy;

//   const _JsonNodePro({
//     required this.label,
//     required this.path,
//     required this.value,
//     required this.search,
//     required this.matchesOnly,
//     required this.expandAll,
//     required this.subtreeHasMatch,
//     required this.copy,
//   });

//   bool get _expandable => value is Map || value is List;

//   String _typeLabel(dynamic v) {
//     if (v is Map) return "object";
//     if (v is List) return "array";
//     if (v is String) return "string";
//     if (v is num) return "number";
//     if (v is bool) return "bool";
//     if (v == null) return "null";
//     return "value";
//   }

//   IconData _typeIcon(dynamic v) {
//     if (v is Map) return Icons.data_object;
//     if (v is List) return Icons.data_array;
//     if (v is String) return Icons.text_fields;
//     if (v is num) return Icons.pin;
//     if (v is bool) return Icons.toggle_on;
//     if (v == null) return Icons.block;
//     return Icons.circle;
//   }

//   String _preview(dynamic v) {
//     if (v is Map) return "{${v.length}}";
//     if (v is List) return "[${v.length}]";
//     if (v == null) return "null";
//     if (v is String) return v.length > 80 ? '"${v.substring(0, 80)}…"' : '"$v"';
//     return v.toString();
//   }

//   List<MapEntry<String, dynamic>> _sortedEntries(Map m) {
//     final entries =
//         m.entries.map((e) => MapEntry(e.key.toString(), e.value)).toList();
//     entries.sort((a, b) => a.key.compareTo(b.key));
//     return entries;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final q = search.trim();
//     final shouldHide =
//         matchesOnly && q.isNotEmpty && !subtreeHasMatch(label, value, q);
//     if (shouldHide) return const SizedBox.shrink();

//     final type = _typeLabel(value);
//     final preview = _preview(value);

//     final title = Row(
//       children: [
//         Icon(_typeIcon(value), size: 18),
//         const SizedBox(width: 8),
//         Expanded(
//           child:
//               Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
//         ),
//         const SizedBox(width: 8),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//           decoration: BoxDecoration(
//             color: Theme.of(context).colorScheme.surfaceContainerHighest,
//             borderRadius: BorderRadius.circular(999),
//           ),
//           child: Text(
//             type,
//             style: TextStyle(
//               fontSize: 12,
//               color: Theme.of(context).colorScheme.onSurfaceVariant,
//             ),
//           ),
//         ),
//       ],
//     );

//     final actions = Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         IconButton(
//           tooltip: "Copy path",
//           onPressed: () => copy(path, label: "Path copied"),
//           icon: const Icon(Icons.route),
//         ),
//         IconButton(
//           tooltip: "Copy value",
//           onPressed: () {
//             final str = (value is Map || value is List)
//                 ? const JsonEncoder.withIndent('  ').convert(value)
//                 : (value == null ? "null" : value.toString());
//             copy(str, label: "Value copied");
//           },
//           icon: const Icon(Icons.copy),
//         ),
//       ],
//     );

//     if (_expandable) {
//       final children = <Widget>[];

//       if (value is Map) {
//         for (final e in _sortedEntries(value as Map)) {
//           children.add(_JsonNodePro(
//             label: e.key,
//             path: path == r'$' ? r'$.${e.key}' : "$path.${e.key}",
//             value: e.value,
//             search: search,
//             matchesOnly: matchesOnly,
//             expandAll: expandAll,
//             subtreeHasMatch: subtreeHasMatch,
//             copy: copy,
//           ));
//         }
//       } else if (value is List) {
//         final list = value as List;
//         for (int i = 0; i < list.length; i++) {
//           children.add(_JsonNodePro(
//             label: "[$i]",
//             path: "$path[$i]",
//             value: list[i],
//             search: search,
//             matchesOnly: matchesOnly,
//             expandAll: expandAll,
//             subtreeHasMatch: subtreeHasMatch,
//             copy: copy,
//           ));
//         }
//       }

//       return Theme(
//         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
//         child: ExpansionTile(
//           initiallyExpanded:
//               expandAll || (q.isNotEmpty && subtreeHasMatch(label, value, q)),
//           tilePadding: const EdgeInsets.symmetric(horizontal: 8),
//           childrenPadding: const EdgeInsets.only(left: 14, bottom: 6),
//           title: title,
//           subtitle: Text(
//             preview,
//             style: TextStyle(
//               fontFamily: 'monospace',
//               color: Theme.of(context).colorScheme.onSurfaceVariant,
//             ),
//           ),
//           trailing: actions,
//           children:
//               children.isEmpty ? [const ListTile(title: Text("Empty"))] : children,
//         ),
//       );
//     }

//     return ListTile(
//       leading: Icon(_typeIcon(value), size: 18),
//       title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
//       subtitle: Text(
//         preview,
//         style: TextStyle(
//           fontFamily: 'monospace',
//           color: Theme.of(context).colorScheme.onSurfaceVariant,
//         ),
//       ),
//       trailing: actions,
//       dense: true,
//     );
//   }
// }



/// TODO : Implement the JSON viewer application as described in the comments above.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:universal_html/html.dart' as html;
import 'package:cross_file/cross_file.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: JsonProViewerApp(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// lib/main.dart
//
// ✅ Single-file Flutter JSON Viewer (Mobile + Desktop + Web)
// Features:
// - Paste JSON, Parse, Pretty, Minify
// - Load JSON from URL (http)
// - Search + Tree viewer (expandable)
// - Copy input/output
// - ✅ Download JSON:
//    - Web: downloads .json file in browser
//    - Mobile/Desktop: opens Share/Save dialog with .json file (no dart:io needed)
//
// pubspec.yaml dependencies:
//   http: ^1.2.2
//   share_plus: ^10.0.2
//   universal_html: ^2.2.4
//   cross_file: ^0.3.4+2

class JsonProViewerApp extends StatelessWidget {
  const JsonProViewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JSONLens',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const JsonProSinglePage(),
    );
  }
}

class JsonProSinglePage extends StatefulWidget {
  const JsonProSinglePage({super.key});

  @override
  State<JsonProSinglePage> createState() => _JsonProSinglePageState();
}

/// Breakpoints (tuned to feel good on phones/tablets/desktop/web)
enum _SizeClass { compact, medium, expanded }

_SizeClass _sizeClassForWidth(double w) {
  // Compact: phones
  if (w < 600) return _SizeClass.compact;
  // Medium: tablets / small desktop windows
  if (w < 1024) return _SizeClass.medium;
  // Expanded: large desktop/web
  return _SizeClass.expanded;
}

class _JsonProSinglePageState extends State<JsonProSinglePage> {
  final _jsonCtrl = TextEditingController(
    text: const JsonEncoder.withIndent('  ').convert({
      "user": {"id": 1, "name": "Alice", "active": true},
      "items": [
        {"sku": "A1", "qty": 2, "price": 9.99},
        {"sku": "B2", "qty": 1, "price": 19.5}
      ],
      "meta": {"createdAt": "2026-01-09", "tags": ["new", "vip"]},
      "nullable": null
    }),
  );

  final _searchCtrl = TextEditingController();
  final _urlCtrl =
      TextEditingController(text: "https://jsonplaceholder.typicode.com/todos/1");

  dynamic _parsed;
  String? _error;

  String _search = '';
  bool _matchesOnly = true;
  bool _expandAll = false;
  bool _loadingUrl = false;

  // Responsive-only state (does not touch your JSON logic)
  int _mobileIndex = 0; // 0=input, 1=viewer
  double _splitRatio = 0.50; // expanded draggable split ratio

  @override
  void dispose() {
    _jsonCtrl.dispose();
    _searchCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  // ---------- Helpers ----------
  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _copy(String text, {String label = "Copied"}) async {
    await Clipboard.setData(ClipboardData(text: text));
    _snack(label);
  }

  Future<void> _pasteToInput() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty) {
      _snack("Clipboard is empty");
      return;
    }
    setState(() => _jsonCtrl.text = text);
    _snack("Pasted");
  }

  void _clearAll() {
    setState(() {
      _jsonCtrl.clear();
      _searchCtrl.clear();
      _search = '';
      _parsed = null;
      _error = null;
    });
  }

  void _parse() {
    setState(() {
      _error = null;
      _parsed = null;
    });

    final raw = _jsonCtrl.text.trim();
    if (raw.isEmpty) {
      setState(() => _error = "Paste JSON first.");
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      setState(() => _parsed = decoded);
      _snack("Parsed successfully");
    } catch (e) {
      setState(() => _error = "Invalid JSON: $e");
    }
  }

  void _pretty() {
    final raw = _jsonCtrl.text.trim();
    if (raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
      setState(() => _jsonCtrl.text = pretty);
      _snack("Pretty formatted");
    } catch (_) {
      _snack("Cannot format: invalid JSON");
    }
  }

  void _minify() {
    final raw = _jsonCtrl.text.trim();
    if (raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      final min = jsonEncode(decoded);
      setState(() => _jsonCtrl.text = min);
      _snack("Minified");
    } catch (_) {
      _snack("Cannot minify: invalid JSON");
    }
  }

  Future<void> _loadFromUrl() async {
    final urlText = _urlCtrl.text.trim();
    if (urlText.isEmpty) {
      _snack("Enter a URL");
      return;
    }

    Uri uri;
    try {
      uri = Uri.parse(urlText);
      if (!uri.hasScheme) {
        _snack("URL must start with http:// or https://");
        return;
      }
      if (!(uri.scheme == 'http' || uri.scheme == 'https')) {
        _snack("Only http/https URLs supported");
        return;
      }
    } catch (_) {
      _snack("Invalid URL");
      return;
    }

    setState(() {
      _loadingUrl = true;
      _error = null;
    });

    try {
      final res =
          await http.get(uri, headers: const {"Accept": "application/json"});

      if (res.statusCode < 200 || res.statusCode >= 300) {
        setState(() =>
            _error = "HTTP ${res.statusCode}: ${res.reasonPhrase ?? ''}".trim());
        _snack("Failed to load");
        return;
      }

      final decoded = jsonDecode(res.body);
      final pretty = const JsonEncoder.withIndent('  ').convert(decoded);

      setState(() {
        _jsonCtrl.text = pretty;
        _parsed = decoded;
        _error = null;
      });

      _snack("Loaded from URL");
    } catch (e) {
      setState(() => _error = "Load error: $e");
      _snack("Error loading URL");
    } finally {
      if (mounted) setState(() => _loadingUrl = false);
    }
  }

  // ✅ Download JSON cross-platform in a single file:
  // - Web: browser download using Blob + AnchorElement
  // - Mobile/Desktop: Share/Save dialog using XFile.fromData
  Future<void> _downloadJson() async {
    // Prefer parsed output; fallback to input text
    String content;
    String baseName;

    if (_parsed != null) {
      content = const JsonEncoder.withIndent('  ').convert(_parsed);
      baseName = "parsed_json";
    } else {
      final raw = _jsonCtrl.text.trim();
      if (raw.isEmpty) {
        _snack("Nothing to download");
        return;
      }
      try {
        final decoded = jsonDecode(raw);
        content = const JsonEncoder.withIndent('  ').convert(decoded);
        baseName = "input_json";
      } catch (_) {
        content = raw; // download as-is
        baseName = "input_text";
      }
    }

    final ts = DateTime.now().toIso8601String().replaceAll(':', '-');
    final filename = "$baseName-$ts.json";

    try {
      if (kIsWeb) {
        final bytes = utf8.encode(content);
        final blob = html.Blob([bytes], 'application/json;charset=utf-8');
        final url = html.Url.createObjectUrlFromBlob(blob);

        final a = html.AnchorElement(href: url)
          ..download = filename
          ..style.display = 'none';

        html.document.body?.children.add(a);
        a.click();
        a.remove();
        html.Url.revokeObjectUrl(url);

        _snack("Download started");
      } else {
        final data = Uint8List.fromList(utf8.encode(content));
        final xfile = XFile.fromData(
          data,
          mimeType: "application/json",
          name: filename,
        );

        await Share.shareXFiles([xfile], text: "JSON export");
        _snack("Export opened");
      }
    } catch (e) {
      _snack("Download failed: $e");
    }
  }

  int _nodeCount(dynamic v) {
    if (v is Map) {
      int c = 1;
      for (final x in v.values) c += _nodeCount(x);
      return c;
    }
    if (v is List) {
      int c = 1;
      for (final x in v) c += _nodeCount(x);
      return c;
    }
    return 1;
  }

  bool _subtreeHasMatch(String label, dynamic value, String q) {
    if (q.trim().isEmpty) return true;
    final ql = q.toLowerCase();

    bool hit(String key, dynamic val) {
      final k = key.toLowerCase();
      final v = (val == null ? 'null' : val.toString()).toLowerCase();
      return k.contains(ql) || v.contains(ql);
    }

    if (hit(label, value)) return true;

    if (value is Map) {
      for (final e in value.entries) {
        if (_subtreeHasMatch(e.key.toString(), e.value, q)) return true;
      }
    } else if (value is List) {
      for (int i = 0; i < value.length; i++) {
        if (_subtreeHasMatch("[$i]", value[i], q)) return true;
      }
    }
    return false;
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final nodes = _parsed == null ? 0 : _nodeCount(_parsed);

    final toolbar = _TopToolbar(
      onParse: _parse,
      onPretty: _pretty,
      onMinify: _minify,
      onDownload: _downloadJson,
      onCopyInput: () => _copy(_jsonCtrl.text, label: "Input copied"),
      onPasteInput: _pasteToInput,
      onClear: _clearAll,
      onCopyOutput: _parsed == null
          ? null
          : () => _copy(
                const JsonEncoder.withIndent('  ').convert(_parsed),
                label: "Output copied",
              ),
    );

    final inputPane = _InputPane(
      controller: _jsonCtrl,
      error: _error,
      toolbar: toolbar,
      urlController: _urlCtrl,
      loadingUrl: _loadingUrl,
      onFetchUrl: _loadFromUrl,
      onCopyUrl: () => _copy(_urlCtrl.text.trim(), label: "URL copied"),
    );

    final viewerPane = _ViewerPane(
      parsed: _parsed,
      nodes: nodes,
      searchController: _searchCtrl,
      search: _search,
      onSearchChanged: (v) => setState(() => _search = v),
      matchesOnly: _matchesOnly,
      onMatchesOnlyChanged: (v) => setState(() => _matchesOnly = v),
      expandAll: _expandAll,
      onExpandAllChanged: (v) => setState(() => _expandAll = v),
      subtreeHasMatch: _subtreeHasMatch,
      copy: (text, {label = "Copied"}) => _copy(text, label: label),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = _sizeClassForWidth(constraints.maxWidth);

        // ✅ Unique responsive behavior:
        // - Compact: TabBar (Input / Viewer) with swipeable TabBarView
        // - Medium: Bottom NavigationBar with IndexedStack
        // - Expanded: Draggable split-view (resizable panes) for desktop/web
        final body = switch (sizeClass) {
          _SizeClass.compact => _CompactTabbedScaffold(
              input: inputPane,
              viewer: viewerPane,
              initialIndex: _mobileIndex,
              onIndexChanged: (i) => setState(() => _mobileIndex = i),
            ),
          _SizeClass.medium => _MediumBottomNavScaffold(
              input: inputPane,
              viewer: viewerPane,
              index: _mobileIndex,
              onIndexChanged: (i) => setState(() => _mobileIndex = i),
            ),
          _SizeClass.expanded => _ResizableSplitView(
              left: inputPane,
              right: viewerPane,
              initialRatio: _splitRatio,
              onRatioChanged: (r) => setState(() => _splitRatio = r),
            ),
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text("JsonLens"),
            // tiny helper for compact devices so user knows there are two panes
            bottom: sizeClass == _SizeClass.compact
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(0),
                    child: SizedBox.shrink(),
                  )
                : null,
          ),
          body: SafeArea(child: body),
        );
      },
    );
  }
}

/// Compact layout: Tabs (nice on phones; no cramped split)
class _CompactTabbedScaffold extends StatelessWidget {
  final Widget input;
  final Widget viewer;
  final int initialIndex;
  final ValueChanged<int> onIndexChanged;

  const _CompactTabbedScaffold({
    required this.input,
    required this.viewer,
    required this.initialIndex,
    required this.onIndexChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialIndex.clamp(0, 1),
      child: Builder(
        builder: (context) {
          final controller = DefaultTabController.of(context);
          controller.addListener(() {
            if (!controller.indexIsChanging) onIndexChanged(controller.index);
          });

          return Column(
            children: [
              Material(
                color: Theme.of(context).colorScheme.surface,
                child: TabBar(
                  tabs: const [
                    Tab(icon: Icon(Icons.code), text: "Input"),
                    Tab(icon: Icon(Icons.account_tree_outlined), text: "Viewer"),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: TabBarView(
                  children: [
                    input,
                    viewer,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Medium layout: Bottom navigation with IndexedStack (keeps state alive)
class _MediumBottomNavScaffold extends StatelessWidget {
  final Widget input;
  final Widget viewer;
  final int index;
  final ValueChanged<int> onIndexChanged;

  const _MediumBottomNavScaffold({
    required this.input,
    required this.viewer,
    required this.index,
    required this.onIndexChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: IndexedStack(
            index: index.clamp(0, 1),
            children: [
              input,
              viewer,
            ],
          ),
        ),
        const Divider(height: 1),
        NavigationBar(
          selectedIndex: index.clamp(0, 1),
          onDestinationSelected: onIndexChanged,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.code),
              label: "Input",
            ),
            NavigationDestination(
              icon: Icon(Icons.account_tree_outlined),
              label: "Viewer",
            ),
          ],
        ),
      ],
    );
  }
}

/// Expanded layout: Draggable split view (desktop/web “power user” feel)
class _ResizableSplitView extends StatefulWidget {
  final Widget left;
  final Widget right;
  final double initialRatio; // 0.2..0.8 recommended
  final ValueChanged<double> onRatioChanged;

  const _ResizableSplitView({
    required this.left,
    required this.right,
    required this.initialRatio,
    required this.onRatioChanged,
  });

  @override
  State<_ResizableSplitView> createState() => _ResizableSplitViewState();
}

class _ResizableSplitViewState extends State<_ResizableSplitView> {
  late double _ratio;

  @override
  void initState() {
    super.initState();
    _ratio = widget.initialRatio.clamp(0.25, 0.75);
  }

  @override
  void didUpdateWidget(covariant _ResizableSplitView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // keep current ratio; only clamp on resize
    _ratio = _ratio.clamp(0.25, 0.75);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final total = c.maxWidth;
        const handleW = 10.0;

        final leftW = (total * _ratio).clamp(320.0, total - 320.0);
        final rightW = total - leftW - handleW;

        return Row(
          children: [
            SizedBox(width: leftW, child: widget.left),
            _SplitHandle(
              onDragDelta: (dx) {
                final nextLeft = (leftW + dx).clamp(320.0, total - 320.0);
                final nextRatio = (nextLeft / total).clamp(0.25, 0.75);
                setState(() => _ratio = nextRatio);
                widget.onRatioChanged(_ratio);
              },
            ),
            SizedBox(width: rightW, child: widget.right),
          ],
        );
      },
    );
  }
}

class _SplitHandle extends StatelessWidget {
  final ValueChanged<double> onDragDelta;

  const _SplitHandle({required this.onDragDelta});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragUpdate: (d) => onDragDelta(d.delta.dx),
        child: SizedBox(
          width: 10,
          child: Center(
            child: Container(
              width: 3,
              height: 56,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopToolbar extends StatelessWidget {
  final VoidCallback onParse;
  final VoidCallback onPretty;
  final VoidCallback onMinify;
  final Future<void> Function() onDownload;

  final VoidCallback onCopyInput;
  final Future<void> Function() onPasteInput;
  final VoidCallback onClear;
  final VoidCallback? onCopyOutput;

  const _TopToolbar({
    required this.onParse,
    required this.onPretty,
    required this.onMinify,
    required this.onDownload,
    required this.onCopyInput,
    required this.onPasteInput,
    required this.onClear,
    required this.onCopyOutput,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            FilledButton.icon(
              onPressed: onParse,
              icon: const Icon(Icons.play_arrow),
              label: const Text("Parse"),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onPretty,
              icon: const Icon(Icons.format_align_left),
              label: const Text("Pretty"),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onMinify,
              icon: const Icon(Icons.compress),
              label: const Text("Minify"),
            ),
            const SizedBox(width: 12),
            FilledButton.tonalIcon(
              onPressed: onDownload,
              icon: const Icon(Icons.download),
              label: const Text("Download"),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: "Copy input",
              onPressed: onCopyInput,
              icon: const Icon(Icons.copy),
            ),
            IconButton(
              tooltip: "Paste",
              onPressed: onPasteInput,
              icon: const Icon(Icons.content_paste),
            ),
            IconButton(
              tooltip: "Clear",
              onPressed: onClear,
              icon: const Icon(Icons.delete_outline),
            ),
            const SizedBox(width: 8),
            if (onCopyOutput != null)
              FilledButton.tonalIcon(
                onPressed: onCopyOutput,
                icon: const Icon(Icons.copy_all),
                label: const Text("Copy output"),
              ),
          ],
        ),
      ),
    );
  }
}

class _InputPane extends StatelessWidget {
  final TextEditingController controller;
  final String? error;
  final Widget toolbar;

  final TextEditingController urlController;
  final bool loadingUrl;
  final VoidCallback onFetchUrl;
  final VoidCallback onCopyUrl;

  const _InputPane({
    required this.controller,
    required this.error,
    required this.toolbar,
    required this.urlController,
    required this.loadingUrl,
    required this.onFetchUrl,
    required this.onCopyUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        toolbar,
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    title: const Text("Input"),
                    subtitle: Text(
                      "Paste JSON OR fetch from URL",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    leading: const Icon(Icons.code),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: urlController,
                            decoration: const InputDecoration(
                              labelText: "Load JSON from URL",
                              hintText: "https://api.example.com/data",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.link),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          onPressed: loadingUrl ? null : onFetchUrl,
                          icon: loadingUrl
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.download),
                          label: Text(loadingUrl ? "Loading" : "Fetch"),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: "Copy URL",
                          onPressed: onCopyUrl,
                          icon: const Icon(Icons.copy),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Tip: URL should return JSON text.",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: controller,
                        expands: true,
                        maxLines: null,
                        minLines: null,
                        style: const TextStyle(fontFamily: 'monospace'),
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          hintText: r'{"hello":"world"}',
                          errorText: error,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewerPane extends StatelessWidget {
  final dynamic parsed;
  final int nodes;

  final TextEditingController searchController;
  final String search;
  final ValueChanged<String> onSearchChanged;

  final bool matchesOnly;
  final ValueChanged<bool> onMatchesOnlyChanged;

  final bool expandAll;
  final ValueChanged<bool> onExpandAllChanged;

  final bool Function(String label, dynamic value, String q) subtreeHasMatch;
  final void Function(String text, {String label}) copy;

  const _ViewerPane({
    required this.parsed,
    required this.nodes,
    required this.searchController,
    required this.search,
    required this.onSearchChanged,
    required this.matchesOnly,
    required this.onMatchesOnlyChanged,
    required this.expandAll,
    required this.onExpandAllChanged,
    required this.subtreeHasMatch,
    required this.copy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.account_tree_outlined),
              title: const Text("Viewer"),
              subtitle: Text(
                parsed == null
                    ? "Parse JSON to view it."
                    : "Browse, search, copy values & paths.",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: parsed == null
                  ? null
                  : Wrap(
                      spacing: 8,
                      children: [
                        Chip(
                          label: Text("Root: ${parsed.runtimeType}"),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text("Nodes: $nodes"),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: "Search keys/values…",
                      border: const OutlineInputBorder(),
                      suffixIcon: search.isEmpty
                          ? null
                          : IconButton(
                              tooltip: "Clear search",
                              onPressed: () {
                                searchController.clear();
                                onSearchChanged('');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text("Matches only"),
                          subtitle: const Text("Hide non-matching branches"),
                          value: matchesOnly,
                          onChanged: onMatchesOnlyChanged,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text("Expand all"),
                          subtitle: const Text("Open everything (heavy)"),
                          value: expandAll,
                          onChanged: onExpandAllChanged,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: parsed == null
                  ? const Center(
                      child: Text("Nothing to show yet. Parse JSON first."))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
                      children: [
                        _JsonNodePro(
                          label: r'$',
                          path: r'$',
                          value: parsed,
                          search: search,
                          matchesOnly: matchesOnly,
                          expandAll: expandAll,
                          subtreeHasMatch: subtreeHasMatch,
                          copy: copy,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JsonNodePro extends StatelessWidget {
  final String label;
  final String path;
  final dynamic value;

  final String search;
  final bool matchesOnly;
  final bool expandAll;

  final bool Function(String label, dynamic value, String q) subtreeHasMatch;
  final void Function(String text, {String label}) copy;

  const _JsonNodePro({
    required this.label,
    required this.path,
    required this.value,
    required this.search,
    required this.matchesOnly,
    required this.expandAll,
    required this.subtreeHasMatch,
    required this.copy,
  });

  bool get _expandable => value is Map || value is List;

  String _typeLabel(dynamic v) {
    if (v is Map) return "object";
    if (v is List) return "array";
    if (v is String) return "string";
    if (v is num) return "number";
    if (v is bool) return "bool";
    if (v == null) return "null";
    return "value";
  }

  IconData _typeIcon(dynamic v) {
    if (v is Map) return Icons.data_object;
    if (v is List) return Icons.data_array;
    if (v is String) return Icons.text_fields;
    if (v is num) return Icons.pin;
    if (v is bool) return Icons.toggle_on;
    if (v == null) return Icons.block;
    return Icons.circle;
  }

  String _preview(dynamic v) {
    if (v is Map) return "{${v.length}}";
    if (v is List) return "[${v.length}]";
    if (v == null) return "null";
    if (v is String) return v.length > 80 ? '"${v.substring(0, 80)}…"' : '"$v"';
    return v.toString();
  }

  List<MapEntry<String, dynamic>> _sortedEntries(Map m) {
    final entries =
        m.entries.map((e) => MapEntry(e.key.toString(), e.value)).toList();
    entries.sort((a, b) => a.key.compareTo(b.key));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final q = search.trim();
    final shouldHide =
        matchesOnly && q.isNotEmpty && !subtreeHasMatch(label, value, q);
    if (shouldHide) return const SizedBox.shrink();

    final type = _typeLabel(value);
    final preview = _preview(value);

    final title = Row(
      children: [
        Icon(_typeIcon(value), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child:
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            type,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: "Copy path",
          onPressed: () => copy(path, label: "Path copied"),
          icon: const Icon(Icons.route),
        ),
        IconButton(
          tooltip: "Copy value",
          onPressed: () {
            final str = (value is Map || value is List)
                ? const JsonEncoder.withIndent('  ').convert(value)
                : (value == null ? "null" : value.toString());
            copy(str, label: "Value copied");
          },
          icon: const Icon(Icons.copy),
        ),
      ],
    );

    if (_expandable) {
      final children = <Widget>[];

      if (value is Map) {
        for (final e in _sortedEntries(value as Map)) {
          children.add(_JsonNodePro(
            label: e.key,
            path: path == r'$' ? r'$.${e.key}' : "$path.${e.key}",
            value: e.value,
            search: search,
            matchesOnly: matchesOnly,
            expandAll: expandAll,
            subtreeHasMatch: subtreeHasMatch,
            copy: copy,
          ));
        }
      } else if (value is List) {
        final list = value as List;
        for (int i = 0; i < list.length; i++) {
          children.add(_JsonNodePro(
            label: "[$i]",
            path: "$path[$i]",
            value: list[i],
            search: search,
            matchesOnly: matchesOnly,
            expandAll: expandAll,
            subtreeHasMatch: subtreeHasMatch,
            copy: copy,
          ));
        }
      }

      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded:
              expandAll || (q.isNotEmpty && subtreeHasMatch(label, value, q)),
          tilePadding: const EdgeInsets.symmetric(horizontal: 8),
          childrenPadding: const EdgeInsets.only(left: 14, bottom: 6),
          title: title,
          subtitle: Text(
            preview,
            style: TextStyle(
              fontFamily: 'monospace',
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: actions,
          children: children.isEmpty
              ? [const ListTile(title: Text("Empty"))]
              : children,
        ),
      );
    }

    return ListTile(
      leading: Icon(_typeIcon(value), size: 18),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        preview,
        style: TextStyle(
          fontFamily: 'monospace',
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: actions,
      dense: true,
    );
  }
}



/// TODO : Implemented graph view widget here
// import 'dart:convert';
// import 'dart:typed_data';
// import 'dart:math' as math;

// import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/services.dart';

// import 'package:http/http.dart' as http;
// import 'package:share_plus/share_plus.dart';
// import 'package:universal_html/html.dart' as html;
// import 'package:cross_file/cross_file.dart';

// void main() {
//   runApp(const MainApp());
// }

// class MainApp extends StatelessWidget {
//   const MainApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       home: JsonProViewerApp(),
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }

// // lib/main.dart

// // ✅ Single-file Flutter JSON Viewer (Mobile + Desktop + Web)
// // Features:
// // - Paste JSON, Parse, Pretty, Minify
// // - Load JSON from URL (http)
// // - Search + Tree viewer (expandable)
// // - Copy input/output
// // - ✅ Download JSON:
// //    - Web: downloads .json file in browser
// //    - Mobile/Desktop: opens Share/Save dialog with .json file (no dart:io needed)
// // - ✅ Graph view (new):
// //    - Visualize JSON as a simple tree graph (pan/zoom)
// //    - Click nodes to copy path

// // pubspec.yaml dependencies:
// //   http: ^1.2.2
// //   share_plus: ^10.0.2
// //   universal_html: ^2.2.4
// //   cross_file: ^0.3.4+2

// class JsonProViewerApp extends StatelessWidget {
//   const JsonProViewerApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'JSONLens',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
//       home: const JsonProSinglePage(),
//     );
//   }
// }

// class JsonProSinglePage extends StatefulWidget {
//   const JsonProSinglePage({super.key});

//   @override
//   State<JsonProSinglePage> createState() => _JsonProSinglePageState();
// }

// /// Breakpoints (tuned to feel good on phones/tablets/desktop/web)
// enum _SizeClass { compact, medium, expanded }

// _SizeClass _sizeClassForWidth(double w) {
//   if (w < 600) return _SizeClass.compact;
//   if (w < 1024) return _SizeClass.medium;
//   return _SizeClass.expanded;
// }

// class _JsonProSinglePageState extends State<JsonProSinglePage> {
//   final _jsonCtrl = TextEditingController(
//     text: const JsonEncoder.withIndent('  ').convert({
//       "user": {"id": 1, "name": "Alice", "active": true},
//       "items": [
//         {"sku": "A1", "qty": 2, "price": 9.99},
//         {"sku": "B2", "qty": 1, "price": 19.5}
//       ],
//       "meta": {"createdAt": "2026-01-09", "tags": ["new", "vip"]},
//       "nullable": null
//     }),
//   );

//   final _searchCtrl = TextEditingController();
//   final _urlCtrl =
//       TextEditingController(text: "https://jsonplaceholder.typicode.com/todos/1");

//   dynamic _parsed;
//   String? _error;

//   String _search = '';
//   bool _matchesOnly = true;
//   bool _expandAll = false;
//   bool _loadingUrl = false;

//   // Responsive-only state
//   int _mobileIndex = 0; // 0=input, 1=viewer
//   double _splitRatio = 0.50;

//   // ✅ Graph view toggle (viewer only)
//   bool _graphView = false;

//   @override
//   void dispose() {
//     _jsonCtrl.dispose();
//     _searchCtrl.dispose();
//     _urlCtrl.dispose();
//     super.dispose();
//   }

//   // ---------- Helpers ----------
//   void _snack(String msg) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
//     );
//   }

//   Future<void> _copy(String text, {String label = "Copied"}) async {
//     await Clipboard.setData(ClipboardData(text: text));
//     _snack(label);
//   }

//   Future<void> _pasteToInput() async {
//     final data = await Clipboard.getData(Clipboard.kTextPlain);
//     final text = data?.text;
//     if (text == null || text.trim().isEmpty) {
//       _snack("Clipboard is empty");
//       return;
//     }
//     setState(() => _jsonCtrl.text = text);
//     _snack("Pasted");
//   }

//   void _clearAll() {
//     setState(() {
//       _jsonCtrl.clear();
//       _searchCtrl.clear();
//       _search = '';
//       _parsed = null;
//       _error = null;
//       _graphView = false;
//     });
//   }

//   void _parse() {
//     setState(() {
//       _error = null;
//       _parsed = null;
//     });

//     final raw = _jsonCtrl.text.trim();
//     if (raw.isEmpty) {
//       setState(() => _error = "Paste JSON first.");
//       return;
//     }

//     try {
//       final decoded = jsonDecode(raw);
//       setState(() => _parsed = decoded);
//       _snack("Parsed successfully");
//     } catch (e) {
//       setState(() => _error = "Invalid JSON: $e");
//     }
//   }

//   void _pretty() {
//     final raw = _jsonCtrl.text.trim();
//     if (raw.isEmpty) return;
//     try {
//       final decoded = jsonDecode(raw);
//       final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
//       setState(() => _jsonCtrl.text = pretty);
//       _snack("Pretty formatted");
//     } catch (_) {
//       _snack("Cannot format: invalid JSON");
//     }
//   }

//   void _minify() {
//     final raw = _jsonCtrl.text.trim();
//     if (raw.isEmpty) return;
//     try {
//       final decoded = jsonDecode(raw);
//       final min = jsonEncode(decoded);
//       setState(() => _jsonCtrl.text = min);
//       _snack("Minified");
//     } catch (_) {
//       _snack("Cannot minify: invalid JSON");
//     }
//   }

//   Future<void> _loadFromUrl() async {
//     final urlText = _urlCtrl.text.trim();
//     if (urlText.isEmpty) {
//       _snack("Enter a URL");
//       return;
//     }

//     Uri uri;
//     try {
//       uri = Uri.parse(urlText);
//       if (!uri.hasScheme) {
//         _snack("URL must start with http:// or https://");
//         return;
//       }
//       if (!(uri.scheme == 'http' || uri.scheme == 'https')) {
//         _snack("Only http/https URLs supported");
//         return;
//       }
//     } catch (_) {
//       _snack("Invalid URL");
//       return;
//     }

//     setState(() {
//       _loadingUrl = true;
//       _error = null;
//     });

//     try {
//       final res =
//           await http.get(uri, headers: const {"Accept": "application/json"});

//       if (res.statusCode < 200 || res.statusCode >= 300) {
//         setState(() =>
//             _error = "HTTP ${res.statusCode}: ${res.reasonPhrase ?? ''}".trim());
//         _snack("Failed to load");
//         return;
//       }

//       final decoded = jsonDecode(res.body);
//       final pretty = const JsonEncoder.withIndent('  ').convert(decoded);

//       setState(() {
//         _jsonCtrl.text = pretty;
//         _parsed = decoded;
//         _error = null;
//       });

//       _snack("Loaded from URL");
//     } catch (e) {
//       setState(() => _error = "Load error: $e");
//       _snack("Error loading URL");
//     } finally {
//       if (mounted) setState(() => _loadingUrl = false);
//     }
//   }

//   Future<void> _downloadJson() async {
//     String content;
//     String baseName;

//     if (_parsed != null) {
//       content = const JsonEncoder.withIndent('  ').convert(_parsed);
//       baseName = "parsed_json";
//     } else {
//       final raw = _jsonCtrl.text.trim();
//       if (raw.isEmpty) {
//         _snack("Nothing to download");
//         return;
//       }
//       try {
//         final decoded = jsonDecode(raw);
//         content = const JsonEncoder.withIndent('  ').convert(decoded);
//         baseName = "input_json";
//       } catch (_) {
//         content = raw;
//         baseName = "input_text";
//       }
//     }

//     final ts = DateTime.now().toIso8601String().replaceAll(':', '-');
//     final filename = "$baseName-$ts.json";

//     try {
//       if (kIsWeb) {
//         final bytes = utf8.encode(content);
//         final blob = html.Blob([bytes], 'application/json;charset=utf-8');
//         final url = html.Url.createObjectUrlFromBlob(blob);

//         final a = html.AnchorElement(href: url)
//           ..download = filename
//           ..style.display = 'none';

//         html.document.body?.children.add(a);
//         a.click();
//         a.remove();
//         html.Url.revokeObjectUrl(url);

//         _snack("Download started");
//       } else {
//         final data = Uint8List.fromList(utf8.encode(content));
//         final xfile = XFile.fromData(
//           data,
//           mimeType: "application/json",
//           name: filename,
//         );

//         await Share.shareXFiles([xfile], text: "JSON export");
//         _snack("Export opened");
//       }
//     } catch (e) {
//       _snack("Download failed: $e");
//     }
//   }

//   int _nodeCount(dynamic v) {
//     if (v is Map) {
//       int c = 1;
//       for (final x in v.values) c += _nodeCount(x);
//       return c;
//     }
//     if (v is List) {
//       int c = 1;
//       for (final x in v) c += _nodeCount(x);
//       return c;
//     }
//     return 1;
//   }

//   bool _subtreeHasMatch(String label, dynamic value, String q) {
//     if (q.trim().isEmpty) return true;
//     final ql = q.toLowerCase();

//     bool hit(String key, dynamic val) {
//       final k = key.toLowerCase();
//       final v = (val == null ? 'null' : val.toString()).toLowerCase();
//       return k.contains(ql) || v.contains(ql);
//     }

//     if (hit(label, value)) return true;

//     if (value is Map) {
//       for (final e in value.entries) {
//         if (_subtreeHasMatch(e.key.toString(), e.value, q)) return true;
//       }
//     } else if (value is List) {
//       for (int i = 0; i < value.length; i++) {
//         if (_subtreeHasMatch("[$i]", value[i], q)) return true;
//       }
//     }
//     return false;
//   }

//   // ---------- UI ----------
//   @override
//   Widget build(BuildContext context) {
//     final nodes = _parsed == null ? 0 : _nodeCount(_parsed);

//     final toolbar = _TopToolbar(
//       onParse: _parse,
//       onPretty: _pretty,
//       onMinify: _minify,
//       onDownload: _downloadJson,
//       onCopyInput: () => _copy(_jsonCtrl.text, label: "Input copied"),
//       onPasteInput: _pasteToInput,
//       onClear: _clearAll,
//       onCopyOutput: _parsed == null
//           ? null
//           : () => _copy(
//                 const JsonEncoder.withIndent('  ').convert(_parsed),
//                 label: "Output copied",
//               ),
//     );

//     final inputPane = _InputPane(
//       controller: _jsonCtrl,
//       error: _error,
//       toolbar: toolbar,
//       urlController: _urlCtrl,
//       loadingUrl: _loadingUrl,
//       onFetchUrl: _loadFromUrl,
//       onCopyUrl: () => _copy(_urlCtrl.text.trim(), label: "URL copied"),
//     );

//     final viewerPane = _ViewerPane(
//       parsed: _parsed,
//       nodes: nodes,
//       searchController: _searchCtrl,
//       search: _search,
//       onSearchChanged: (v) => setState(() => _search = v),
//       matchesOnly: _matchesOnly,
//       onMatchesOnlyChanged: (v) => setState(() => _matchesOnly = v),
//       expandAll: _expandAll,
//       onExpandAllChanged: (v) => setState(() => _expandAll = v),
//       subtreeHasMatch: _subtreeHasMatch,
//       copy: (text, {label = "Copied"}) => _copy(text, label: label),
//       graphView: _graphView,
//       onGraphViewChanged: (v) => setState(() => _graphView = v),
//     );

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final sizeClass = _sizeClassForWidth(constraints.maxWidth);

//         final body = switch (sizeClass) {
//           _SizeClass.compact => _CompactTabbedScaffold(
//               input: inputPane,
//               viewer: viewerPane,
//               initialIndex: _mobileIndex,
//               onIndexChanged: (i) => setState(() => _mobileIndex = i),
//             ),
//           _SizeClass.medium => _MediumBottomNavScaffold(
//               input: inputPane,
//               viewer: viewerPane,
//               index: _mobileIndex,
//               onIndexChanged: (i) => setState(() => _mobileIndex = i),
//             ),
//           _SizeClass.expanded => _ResizableSplitView(
//               left: inputPane,
//               right: viewerPane,
//               initialRatio: _splitRatio,
//               onRatioChanged: (r) => setState(() => _splitRatio = r),
//             ),
//         };

//         return Scaffold(
//           appBar: AppBar(title: const Text("JsonLens")),
//           body: SafeArea(child: body),
//         );
//       },
//     );
//   }
// }

// /// Compact layout: Tabs
// class _CompactTabbedScaffold extends StatelessWidget {
//   final Widget input;
//   final Widget viewer;
//   final int initialIndex;
//   final ValueChanged<int> onIndexChanged;

//   const _CompactTabbedScaffold({
//     required this.input,
//     required this.viewer,
//     required this.initialIndex,
//     required this.onIndexChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 2,
//       initialIndex: initialIndex.clamp(0, 1),
//       child: Builder(
//         builder: (context) {
//           final controller = DefaultTabController.of(context);
//           controller.addListener(() {
//             if (!controller.indexIsChanging) onIndexChanged(controller.index);
//           });

//           return Column(
//             children: [
//               Material(
//                 color: Theme.of(context).colorScheme.surface,
//                 child: TabBar(
//                   tabs: const [
//                     Tab(icon: Icon(Icons.code), text: "Input"),
//                     Tab(icon: Icon(Icons.account_tree_outlined), text: "Viewer"),
//                   ],
//                 ),
//               ),
//               const Divider(height: 1),
//               Expanded(
//                 child: TabBarView(
//                   children: [
//                     input,
//                     viewer,
//                   ],
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

// /// Medium layout: Bottom nav
// class _MediumBottomNavScaffold extends StatelessWidget {
//   final Widget input;
//   final Widget viewer;
//   final int index;
//   final ValueChanged<int> onIndexChanged;

//   const _MediumBottomNavScaffold({
//     required this.input,
//     required this.viewer,
//     required this.index,
//     required this.onIndexChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Expanded(
//           child: IndexedStack(
//             index: index.clamp(0, 1),
//             children: [
//               input,
//               viewer,
//             ],
//           ),
//         ),
//         const Divider(height: 1),
//         NavigationBar(
//           selectedIndex: index.clamp(0, 1),
//           onDestinationSelected: onIndexChanged,
//           destinations: const [
//             NavigationDestination(icon: Icon(Icons.code), label: "Input"),
//             NavigationDestination(
//                 icon: Icon(Icons.account_tree_outlined), label: "Viewer"),
//           ],
//         ),
//       ],
//     );
//   }
// }

// /// Expanded layout: Draggable split
// class _ResizableSplitView extends StatefulWidget {
//   final Widget left;
//   final Widget right;
//   final double initialRatio;
//   final ValueChanged<double> onRatioChanged;

//   const _ResizableSplitView({
//     required this.left,
//     required this.right,
//     required this.initialRatio,
//     required this.onRatioChanged,
//   });

//   @override
//   State<_ResizableSplitView> createState() => _ResizableSplitViewState();
// }

// class _ResizableSplitViewState extends State<_ResizableSplitView> {
//   late double _ratio;

//   @override
//   void initState() {
//     super.initState();
//     _ratio = widget.initialRatio.clamp(0.25, 0.75);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, c) {
//         final total = c.maxWidth;
//         const handleW = 10.0;

//         final leftW = (total * _ratio).clamp(320.0, total - 320.0);
//         final rightW = total - leftW - handleW;

//         return Row(
//           children: [
//             SizedBox(width: leftW, child: widget.left),
//             _SplitHandle(
//               onDragDelta: (dx) {
//                 final nextLeft = (leftW + dx).clamp(320.0, total - 320.0);
//                 final nextRatio = (nextLeft / total).clamp(0.25, 0.75);
//                 setState(() => _ratio = nextRatio);
//                 widget.onRatioChanged(_ratio);
//               },
//             ),
//             SizedBox(width: rightW, child: widget.right),
//           ],
//         );
//       },
//     );
//   }
// }

// class _SplitHandle extends StatelessWidget {
//   final ValueChanged<double> onDragDelta;
//   const _SplitHandle({required this.onDragDelta});

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       cursor: SystemMouseCursors.resizeColumn,
//       child: GestureDetector(
//         behavior: HitTestBehavior.translucent,
//         onHorizontalDragUpdate: (d) => onDragDelta(d.delta.dx),
//         child: SizedBox(
//           width: 10,
//           child: Center(
//             child: Container(
//               width: 3,
//               height: 56,
//               decoration: BoxDecoration(
//                 color: Theme.of(context).colorScheme.outlineVariant,
//                 borderRadius: BorderRadius.circular(999),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _TopToolbar extends StatelessWidget {
//   final VoidCallback onParse;
//   final VoidCallback onPretty;
//   final VoidCallback onMinify;
//   final Future<void> Function() onDownload;

//   final VoidCallback onCopyInput;
//   final Future<void> Function() onPasteInput;
//   final VoidCallback onClear;
//   final VoidCallback? onCopyOutput;

//   const _TopToolbar({
//     required this.onParse,
//     required this.onPretty,
//     required this.onMinify,
//     required this.onDownload,
//     required this.onCopyInput,
//     required this.onPasteInput,
//     required this.onClear,
//     required this.onCopyOutput,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Theme.of(context).colorScheme.surface,
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//         child: Row(
//           children: [
//             FilledButton.icon(
//               onPressed: onParse,
//               icon: const Icon(Icons.play_arrow),
//               label: const Text("Parse"),
//             ),
//             const SizedBox(width: 8),
//             OutlinedButton.icon(
//               onPressed: onPretty,
//               icon: const Icon(Icons.format_align_left),
//               label: const Text("Pretty"),
//             ),
//             const SizedBox(width: 8),
//             OutlinedButton.icon(
//               onPressed: onMinify,
//               icon: const Icon(Icons.compress),
//               label: const Text("Minify"),
//             ),
//             const SizedBox(width: 12),
//             FilledButton.tonalIcon(
//               onPressed: onDownload,
//               icon: const Icon(Icons.download),
//               label: const Text("Download"),
//             ),
//             const SizedBox(width: 12),
//             IconButton(
//               tooltip: "Copy input",
//               onPressed: onCopyInput,
//               icon: const Icon(Icons.copy),
//             ),
//             IconButton(
//               tooltip: "Paste",
//               onPressed: onPasteInput,
//               icon: const Icon(Icons.content_paste),
//             ),
//             IconButton(
//               tooltip: "Clear",
//               onPressed: onClear,
//               icon: const Icon(Icons.delete_outline),
//             ),
//             const SizedBox(width: 8),
//             if (onCopyOutput != null)
//               FilledButton.tonalIcon(
//                 onPressed: onCopyOutput,
//                 icon: const Icon(Icons.copy_all),
//                 label: const Text("Copy output"),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _InputPane extends StatelessWidget {
//   final TextEditingController controller;
//   final String? error;
//   final Widget toolbar;

//   final TextEditingController urlController;
//   final bool loadingUrl;
//   final VoidCallback onFetchUrl;
//   final VoidCallback onCopyUrl;

//   const _InputPane({
//     required this.controller,
//     required this.error,
//     required this.toolbar,
//     required this.urlController,
//     required this.loadingUrl,
//     required this.onFetchUrl,
//     required this.onCopyUrl,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         toolbar,
//         Expanded(
//           child: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Card(
//               clipBehavior: Clip.antiAlias,
//               child: Column(
//                 children: [
//                   ListTile(
//                     title: const Text("Input"),
//                     subtitle: Text(
//                       "Paste JSON OR fetch from URL",
//                       style: TextStyle(
//                         color: Theme.of(context).colorScheme.onSurfaceVariant,
//                       ),
//                     ),
//                     leading: const Icon(Icons.code),
//                   ),
//                   const Divider(height: 1),
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: urlController,
//                             decoration: const InputDecoration(
//                               labelText: "Load JSON from URL",
//                               hintText: "https://api.example.com/data",
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.link),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         FilledButton.icon(
//                           onPressed: loadingUrl ? null : onFetchUrl,
//                           icon: loadingUrl
//                               ? const SizedBox(
//                                   width: 18,
//                                   height: 18,
//                                   child:
//                                       CircularProgressIndicator(strokeWidth: 2),
//                                 )
//                               : const Icon(Icons.download),
//                           label: Text(loadingUrl ? "Loading" : "Fetch"),
//                         ),
//                         const SizedBox(width: 8),
//                         IconButton(
//                           tooltip: "Copy URL",
//                           onPressed: onCopyUrl,
//                           icon: const Icon(Icons.copy),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: Align(
//                       alignment: Alignment.centerLeft,
//                       child: Text(
//                         "Tip: URL should return JSON text.",
//                         style: TextStyle(
//                           color: Theme.of(context).colorScheme.onSurfaceVariant,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Expanded(
//                     child: Padding(
//                       padding: const EdgeInsets.all(12),
//                       child: TextField(
//                         controller: controller,
//                         expands: true,
//                         maxLines: null,
//                         minLines: null,
//                         style: const TextStyle(fontFamily: 'monospace'),
//                         decoration: InputDecoration(
//                           border: const OutlineInputBorder(),
//                           hintText: r'{"hello":"world"}',
//                           errorText: error,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _ViewerPane extends StatelessWidget {
//   final dynamic parsed;
//   final int nodes;

//   final TextEditingController searchController;
//   final String search;
//   final ValueChanged<String> onSearchChanged;

//   final bool matchesOnly;
//   final ValueChanged<bool> onMatchesOnlyChanged;

//   final bool expandAll;
//   final ValueChanged<bool> onExpandAllChanged;

//   final bool Function(String label, dynamic value, String q) subtreeHasMatch;
//   final void Function(String text, {String label}) copy;

//   // ✅ Graph view toggle
//   final bool graphView;
//   final ValueChanged<bool> onGraphViewChanged;

//   const _ViewerPane({
//     required this.parsed,
//     required this.nodes,
//     required this.searchController,
//     required this.search,
//     required this.onSearchChanged,
//     required this.matchesOnly,
//     required this.onMatchesOnlyChanged,
//     required this.expandAll,
//     required this.onExpandAllChanged,
//     required this.subtreeHasMatch,
//     required this.copy,
//     required this.graphView,
//     required this.onGraphViewChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final canShow = parsed != null;

//     return Padding(
//       padding: const EdgeInsets.all(12),
//       child: Card(
//         clipBehavior: Clip.antiAlias,
//         child: Column(
//           children: [
//             ListTile(
//               leading: const Icon(Icons.account_tree_outlined),
//               title: const Text("Viewer"),
//               subtitle: Text(
//                 parsed == null
//                     ? "Parse JSON to view it."
//                     : "Browse, search, copy values & paths.",
//                 style: TextStyle(
//                   color: Theme.of(context).colorScheme.onSurfaceVariant,
//                 ),
//               ),
//               trailing: parsed == null
//                   ? null
//                   : Wrap(
//                       spacing: 8,
//                       crossAxisAlignment: WrapCrossAlignment.center,
//                       children: [
//                         Chip(
//                           label: Text("Root: ${parsed.runtimeType}"),
//                           visualDensity: VisualDensity.compact,
//                         ),
//                         Chip(
//                           label: Text("Nodes: $nodes"),
//                           visualDensity: VisualDensity.compact,
//                         ),
//                         const SizedBox(width: 4),
//                         SegmentedButton<bool>(
//                           segments: const [
//                             ButtonSegment(
//                               value: false,
//                               icon: Icon(Icons.account_tree_outlined),
//                               label: Text("Tree"),
//                             ),
//                             ButtonSegment(
//                               value: true,
//                               icon: Icon(Icons.hub_outlined),
//                               label: Text("Graph"),
//                             ),
//                           ],
//                           selected: {graphView},
//                           onSelectionChanged: (s) =>
//                               onGraphViewChanged(s.first),
//                         ),
//                       ],
//                     ),
//             ),
//             const Divider(height: 1),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
//               child: Column(
//                 children: [
//                   TextField(
//                     controller: searchController,
//                     onChanged: onSearchChanged,
//                     decoration: InputDecoration(
//                       prefixIcon: const Icon(Icons.search),
//                       hintText: "Search keys/values…",
//                       border: const OutlineInputBorder(),
//                       suffixIcon: search.isEmpty
//                           ? null
//                           : IconButton(
//                               tooltip: "Clear search",
//                               onPressed: () {
//                                 searchController.clear();
//                                 onSearchChanged('');
//                               },
//                               icon: const Icon(Icons.close),
//                             ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: SwitchListTile.adaptive(
//                           contentPadding: EdgeInsets.zero,
//                           title: const Text("Matches only"),
//                           subtitle: const Text("Hide non-matching branches"),
//                           value: matchesOnly,
//                           onChanged: onMatchesOnlyChanged,
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: SwitchListTile.adaptive(
//                           contentPadding: EdgeInsets.zero,
//                           title: const Text("Expand all"),
//                           subtitle: const Text("Open everything (heavy)"),
//                           value: expandAll,
//                           onChanged: onExpandAllChanged,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const Divider(height: 1),
//             Expanded(
//               child: !canShow
//                   ? const Center(
//                       child: Text("Nothing to show yet. Parse JSON first."))
//                   : (graphView
//                       ? _JsonGraphView(
//                           rootValue: parsed,
//                           search: search,
//                           matchesOnly: matchesOnly,
//                           subtreeHasMatch: subtreeHasMatch,
//                           onCopyPath: (p) => copy(p, label: "Path copied"),
//                         )
//                       : ListView(
//                           padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
//                           children: [
//                             _JsonNodePro(
//                               label: r'$',
//                               path: r'$',
//                               value: parsed,
//                               search: search,
//                               matchesOnly: matchesOnly,
//                               expandAll: expandAll,
//                               subtreeHasMatch: subtreeHasMatch,
//                               copy: copy,
//                             ),
//                           ],
//                         )),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// /* ----------------------- GRAPH VIEW (NEW) ----------------------- */

// class _GraphNode {
//   final String id; // unique
//   final String label;
//   final String path;
//   final dynamic value;
//   final int depth;

//   _GraphNode({
//     required this.id,
//     required this.label,
//     required this.path,
//     required this.value,
//     required this.depth,
//   });
// }

// class _GraphEdge {
//   final String fromId;
//   final String toId;
//   _GraphEdge(this.fromId, this.toId);
// }

// class _JsonGraphView extends StatefulWidget {
//   final dynamic rootValue;
//   final String search;
//   final bool matchesOnly;
//   final bool Function(String label, dynamic value, String q) subtreeHasMatch;
//   final ValueChanged<String> onCopyPath;

//   const _JsonGraphView({
//     required this.rootValue,
//     required this.search,
//     required this.matchesOnly,
//     required this.subtreeHasMatch,
//     required this.onCopyPath,
//   });

//   @override
//   State<_JsonGraphView> createState() => _JsonGraphViewState();
// }

// class _JsonGraphViewState extends State<_JsonGraphView> {
//   late final List<_GraphNode> _nodes;
//   late final List<_GraphEdge> _edges;

//   // Simple layout: depth rows + evenly spaced columns per depth
//   late final Map<String, Offset> _pos;

//   @override
//   void initState() {
//     super.initState();
//     final built = _buildGraph(widget.rootValue);
//     _nodes = built.$1;
//     _edges = built.$2;
//     _pos = {};
//   }

//   @override
//   void didUpdateWidget(covariant _JsonGraphView oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.rootValue != widget.rootValue) {
//       final built = _buildGraph(widget.rootValue);
//       _nodes
//         ..clear()
//         ..addAll(built.$1);
//       _edges
//         ..clear()
//         ..addAll(built.$2);
//       _pos.clear();
//     }
//   }

//   (List<_GraphNode>, List<_GraphEdge>) _buildGraph(dynamic root) {
//     final nodes = <_GraphNode>[];
//     final edges = <_GraphEdge>[];
//     int autoId = 0;

//     String nextId() => "n${autoId++}";

//     void walk({
//       required String label,
//       required String path,
//       required dynamic value,
//       required int depth,
//       String? parentId,
//     }) {
//       final id = nextId();
//       nodes.add(_GraphNode(
//         id: id,
//         label: label,
//         path: path,
//         value: value,
//         depth: depth,
//       ));
//       if (parentId != null) edges.add(_GraphEdge(parentId, id));

//       if (value is Map) {
//         final entries = value.entries
//             .map((e) => MapEntry(e.key.toString(), e.value))
//             .toList()
//           ..sort((a, b) => a.key.compareTo(b.key));
//         for (final e in entries) {
//           final childPath = path == r'$' ? r'$.${e.key}' : "$path.${e.key}";
//           walk(
//             label: e.key,
//             path: childPath,
//             value: e.value,
//             depth: depth + 1,
//             parentId: id,
//           );
//         }
//       } else if (value is List) {
//         for (int i = 0; i < value.length; i++) {
//           final childPath = "$path[$i]";
//           walk(
//             label: "[$i]",
//             path: childPath,
//             value: value[i],
//             depth: depth + 1,
//             parentId: id,
//           );
//         }
//       }
//     }

//     walk(label: r'$', path: r'$', value: root, depth: 0, parentId: null);
//     return (nodes, edges);
//   }

//   bool _nodeVisible(_GraphNode n) {
//     final q = widget.search.trim();
//     if (!widget.matchesOnly || q.isEmpty) return true;
//     return widget.subtreeHasMatch(n.label, n.value, q);
//   }

//   bool _nodeHit(_GraphNode n, String q) {
//     if (q.trim().isEmpty) return false;
//     final ql = q.toLowerCase();
//     final k = n.label.toLowerCase();
//     final v = (n.value == null ? 'null' : n.value.toString()).toLowerCase();
//     return k.contains(ql) || v.contains(ql);
//   }

//   String _preview(dynamic v) {
//     if (v is Map) return "{${v.length}}";
//     if (v is List) return "[${v.length}]";
//     if (v == null) return "null";
//     if (v is String) return v.length > 26 ? '"${v.substring(0, 26)}…"' : '"$v"';
//     return v.toString();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final q = widget.search;

//     return LayoutBuilder(
//       builder: (context, c) {
//         // Compute layout once per size (store in _pos)
//         if (_pos.isEmpty) {
//           final visible = _nodes.where(_nodeVisible).toList();
//           final byDepth = <int, List<_GraphNode>>{};
//           for (final n in visible) {
//             byDepth.putIfAbsent(n.depth, () => []).add(n);
//           }

//           // Canvas size: enough space for depth + max width at any depth
//           final maxDepth = byDepth.keys.isEmpty ? 0 : byDepth.keys.reduce(math.max);
//           int maxCount = 1;
//           for (final d in byDepth.keys) {
//             maxCount = math.max(maxCount, byDepth[d]!.length);
//           }

//           // Spacing (simple + stable)
//           const dx = 170.0;
//           const dy = 120.0;
//           final width = math.max(c.maxWidth, (maxCount * dx) + 200);
//           final height = math.max(c.maxHeight, ((maxDepth + 1) * dy) + 200);

//           // Place each depth layer evenly across width
//           for (final entry in byDepth.entries) {
//             final depth = entry.key;
//             final list = entry.value;
//             for (int i = 0; i < list.length; i++) {
//               final n = list[i];
//               final x = (width / (list.length + 1)) * (i + 1);
//               final y = 100 + (depth * dy);
//               _pos[n.id] = Offset(x, y);
//             }
//           }

//           // Store canvas bounds via a node (hack-free): use a hidden key
//           _pos["_canvas"] = Offset(width, height);
//         }

//         final canvas = _pos["_canvas"] ?? Offset(c.maxWidth, c.maxHeight);
//         final visibleIds = _nodes.where(_nodeVisible).map((e) => e.id).toSet();

//         return InteractiveViewer(
//           boundaryMargin: const EdgeInsets.all(200),
//           minScale: 0.2,
//           maxScale: 3.0,
//           child: SizedBox(
//             width: canvas.dx,
//             height: canvas.dy,
//             child: Stack(
//               children: [
//                 // edges
//                 CustomPaint(
//                   size: Size(canvas.dx, canvas.dy),
//                   painter: _GraphPainter(
//                     nodes: _nodes,
//                     edges: _edges,
//                     positions: _pos,
//                     visibleIds: visibleIds,
//                     theme: Theme.of(context),
//                   ),
//                 ),
//                 // nodes (tap targets)
//                 for (final n in _nodes)
//                   if (visibleIds.contains(n.id))
//                     Positioned(
//                       left: (_pos[n.id]!.dx - 60),
//                       top: (_pos[n.id]!.dy - 22),
//                       width: 120,
//                       child: _GraphNodeChip(
//                         label: n.label,
//                         preview: _preview(n.value),
//                         highlight: _nodeHit(n, q),
//                         onTap: () => widget.onCopyPath(n.path),
//                       ),
//                     ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class _GraphPainter extends CustomPainter {
//   final List<_GraphNode> nodes;
//   final List<_GraphEdge> edges;
//   final Map<String, Offset> positions;
//   final Set<String> visibleIds;
//   final ThemeData theme;

//   _GraphPainter({
//     required this.nodes,
//     required this.edges,
//     required this.positions,
//     required this.visibleIds,
//     required this.theme,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     final linePaint = Paint()
//       ..color = theme.colorScheme.outlineVariant
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;

//     for (final e in edges) {
//       if (!visibleIds.contains(e.fromId) || !visibleIds.contains(e.toId)) continue;
//       final a = positions[e.fromId];
//       final b = positions[e.toId];
//       if (a == null || b == null) continue;

//       // draw a soft curve
//       final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
//       final ctrl = Offset(mid.dx, math.min(a.dy, b.dy) - 30);

//       final path = Path()
//         ..moveTo(a.dx, a.dy)
//         ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);

//       canvas.drawPath(path, linePaint);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _GraphPainter oldDelegate) {
//     return oldDelegate.positions != positions ||
//         oldDelegate.visibleIds != visibleIds ||
//         oldDelegate.theme != theme;
//   }
// }

// class _GraphNodeChip extends StatelessWidget {
//   final String label;
//   final String preview;
//   final bool highlight;
//   final VoidCallback onTap;

//   const _GraphNodeChip({
//     required this.label,
//     required this.preview,
//     required this.highlight,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final cs = Theme.of(context).colorScheme;

//     return Material(
//       color: highlight ? cs.primaryContainer : cs.surfaceContainerHighest,
//       borderRadius: BorderRadius.circular(14),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(14),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   fontWeight: FontWeight.w700,
//                   color: highlight ? cs.onPrimaryContainer : cs.onSurface,
//                 ),
//               ),
//               const SizedBox(height: 3),
//               Text(
//                 preview,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   fontFamily: 'monospace',
//                   fontSize: 12,
//                   color: highlight ? cs.onPrimaryContainer : cs.onSurfaceVariant,
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 "Tap to copy path",
//                 style: TextStyle(
//                   fontSize: 10,
//                   color: highlight ? cs.onPrimaryContainer : cs.onSurfaceVariant,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// /* ----------------------- TREE VIEW (EXISTING) ----------------------- */

// class _JsonNodePro extends StatelessWidget {
//   final String label;
//   final String path;
//   final dynamic value;

//   final String search;
//   final bool matchesOnly;
//   final bool expandAll;

//   final bool Function(String label, dynamic value, String q) subtreeHasMatch;
//   final void Function(String text, {String label}) copy;

//   const _JsonNodePro({
//     required this.label,
//     required this.path,
//     required this.value,
//     required this.search,
//     required this.matchesOnly,
//     required this.expandAll,
//     required this.subtreeHasMatch,
//     required this.copy,
//   });

//   bool get _expandable => value is Map || value is List;

//   String _typeLabel(dynamic v) {
//     if (v is Map) return "object";
//     if (v is List) return "array";
//     if (v is String) return "string";
//     if (v is num) return "number";
//     if (v is bool) return "bool";
//     if (v == null) return "null";
//     return "value";
//   }

//   IconData _typeIcon(dynamic v) {
//     if (v is Map) return Icons.data_object;
//     if (v is List) return Icons.data_array;
//     if (v is String) return Icons.text_fields;
//     if (v is num) return Icons.pin;
//     if (v is bool) return Icons.toggle_on;
//     if (v == null) return Icons.block;
//     return Icons.circle;
//   }

//   String _preview(dynamic v) {
//     if (v is Map) return "{${v.length}}";
//     if (v is List) return "[${v.length}]";
//     if (v == null) return "null";
//     if (v is String) return v.length > 80 ? '"${v.substring(0, 80)}…"' : '"$v"';
//     return v.toString();
//   }

//   List<MapEntry<String, dynamic>> _sortedEntries(Map m) {
//     final entries =
//         m.entries.map((e) => MapEntry(e.key.toString(), e.value)).toList();
//     entries.sort((a, b) => a.key.compareTo(b.key));
//     return entries;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final q = search.trim();
//     final shouldHide =
//         matchesOnly && q.isNotEmpty && !subtreeHasMatch(label, value, q);
//     if (shouldHide) return const SizedBox.shrink();

//     final type = _typeLabel(value);
//     final preview = _preview(value);

//     final title = Row(
//       children: [
//         Icon(_typeIcon(value), size: 18),
//         const SizedBox(width: 8),
//         Expanded(
//           child:
//               Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
//         ),
//         const SizedBox(width: 8),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//           decoration: BoxDecoration(
//             color: Theme.of(context).colorScheme.surfaceContainerHighest,
//             borderRadius: BorderRadius.circular(999),
//           ),
//           child: Text(
//             type,
//             style: TextStyle(
//               fontSize: 12,
//               color: Theme.of(context).colorScheme.onSurfaceVariant,
//             ),
//           ),
//         ),
//       ],
//     );

//     final actions = Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         IconButton(
//           tooltip: "Copy path",
//           onPressed: () => copy(path, label: "Path copied"),
//           icon: const Icon(Icons.route),
//         ),
//         IconButton(
//           tooltip: "Copy value",
//           onPressed: () {
//             final str = (value is Map || value is List)
//                 ? const JsonEncoder.withIndent('  ').convert(value)
//                 : (value == null ? "null" : value.toString());
//             copy(str, label: "Value copied");
//           },
//           icon: const Icon(Icons.copy),
//         ),
//       ],
//     );

//     if (_expandable) {
//       final children = <Widget>[];

//       if (value is Map) {
//         for (final e in _sortedEntries(value as Map)) {
//           children.add(_JsonNodePro(
//             label: e.key,
//             path: path == r'$' ? r'$.${e.key}' : "$path.${e.key}",
//             value: e.value,
//             search: search,
//             matchesOnly: matchesOnly,
//             expandAll: expandAll,
//             subtreeHasMatch: subtreeHasMatch,
//             copy: copy,
//           ));
//         }
//       } else if (value is List) {
//         final list = value as List;
//         for (int i = 0; i < list.length; i++) {
//           children.add(_JsonNodePro(
//             label: "[$i]",
//             path: "$path[$i]",
//             value: list[i],
//             search: search,
//             matchesOnly: matchesOnly,
//             expandAll: expandAll,
//             subtreeHasMatch: subtreeHasMatch,
//             copy: copy,
//           ));
//         }
//       }

//       return Theme(
//         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
//         child: ExpansionTile(
//           initiallyExpanded:
//               expandAll || (q.isNotEmpty && subtreeHasMatch(label, value, q)),
//           tilePadding: const EdgeInsets.symmetric(horizontal: 8),
//           childrenPadding: const EdgeInsets.only(left: 14, bottom: 6),
//           title: title,
//           subtitle: Text(
//             preview,
//             style: TextStyle(
//               fontFamily: 'monospace',
//               color: Theme.of(context).colorScheme.onSurfaceVariant,
//             ),
//           ),
//           trailing: actions,
//           children: children.isEmpty
//               ? [const ListTile(title: Text("Empty"))]
//               : children,
//         ),
//       );
//     }

//     return ListTile(
//       leading: Icon(_typeIcon(value), size: 18),
//       title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
//       subtitle: Text(
//         preview,
//         style: TextStyle(
//           fontFamily: 'monospace',
//           color: Theme.of(context).colorScheme.onSurfaceVariant,
//         ),
//       ),
//       trailing: actions,
//       dense: true,
//     );
//   }
// }