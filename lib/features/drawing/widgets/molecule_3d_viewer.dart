import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Molecule3DViewer extends StatefulWidget {
  final String smiles;

  const Molecule3DViewer({super.key, required this.smiles});

  @override
  State<Molecule3DViewer> createState() => _Molecule3DViewerState();
}

class _Molecule3DViewerState extends State<Molecule3DViewer> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  @override
  void didUpdateWidget(Molecule3DViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.smiles != widget.smiles) {
      _loadMolecule();
    }
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000));
    _loadMolecule();
  }

  void _loadMolecule() {
    // 3Dmol.js HTML template (Local data URI format for Webview)
    final String htmlContent = '''
      <!DOCTYPE html>
      <html>
      <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <script src="https://3Dmol.org/build/3Dmol-min.js"></script>
          <style>
            body { margin: 0; padding: 0; background-color: #f8f9fa; }
            #container { width: 100vw; height: 100vh; position: relative;}
          </style>
      </head>
      <body>
          <div id="container"></div>
          <script>
            let viewer = null;
            function loadSmiles(smilesString) {
                if (!viewer) {
                  let element = document.getElementById('container');
                  viewer = \$3Dmol.createViewer(element, { backgroundColor: 'white' });
                }
                viewer.clear();
                // We use pubchem to fetch the structure by SMILES
                // Since 3Dmol doesn't convert SMILES locally without external APIs natively,
                // we'll fetch from pubchem fast API as fallback for the 3D generation
                fetch(`https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/smiles/\${encodeURIComponent(smilesString)}/SDF?record_type=3d`)
                  .then(response => response.text())
                  .then(data => {
                      viewer.addModel(data, "sdf");
                      viewer.setStyle({}, {stick:{radius:0.2}, sphere:{scale:0.3}});
                      viewer.zoomTo();
                      viewer.render();
                  })
                  .catch(err => console.error(err));
            }
            
            // Initial load
            loadSmiles("${widget.smiles}");
          </script>
      </body>
      </html>
    ''';

    final String contentBase64 = base64Encode(const Utf8Encoder().convert(htmlContent));
    _controller.loadRequest(Uri.parse('data:text/html;base64,$contentBase64'));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Theme.of(context).primaryColor,
          width: double.infinity,
          child: Text(
            'SMILES: ${widget.smiles}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: WebViewWidget(controller: _controller),
        ),
      ],
    );
  }
}
