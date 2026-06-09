import 'package:flutter/material.dart';
import 'dart:math';

class AtomNode {
  Offset position;
  String symbol;
  AtomNode(this.position, this.symbol);
}

class BondEdge {
  int startIndex;
  int endIndex;
  int type; // 1: single, 2: double, 3: triple
  BondEdge(this.startIndex, this.endIndex, this.type);
}

enum DrawMode { draw, addBond, erase }

class DrawingCanvasWidget extends StatefulWidget {
  final Function(String) onSmilesGenerated;

  const DrawingCanvasWidget({super.key, required this.onSmilesGenerated});

  @override
  State<DrawingCanvasWidget> createState() => DrawingCanvasWidgetState();
}

class DrawingCanvasWidgetState extends State<DrawingCanvasWidget> {
  List<AtomNode> atoms = [];
  List<BondEdge> bonds = [];
  
  String selectedElement = 'C';
  DrawMode currentMode = DrawMode.draw;
  
  int? dragStartIndex;
  Offset? currentDragPos;

  List<AtomNode> get currentAtoms => atoms;
  List<BondEdge> get currentBonds => bonds;

  void clearCanvas() {
    setState(() {
      atoms.clear();
      bonds.clear();
      dragStartIndex = null;
      currentDragPos = null;
    });
    widget.onSmilesGenerated('');
  }

  void _generateMockSmiles() {
    if (atoms.isEmpty) {
      widget.onSmilesGenerated('');
      return;
    }
    String smiles = atoms.map((a) => a.symbol).join('');
    widget.onSmilesGenerated(smiles);
  }

  int? _findAtomAtPosition(Offset pos) {
    for (int i = 0; i < atoms.length; i++) {
      if ((atoms[i].position - pos).distance < 20.0) {
        return i;
      }
    }
    return null;
  }
  
  BondEdge? _findBondAtPosition(Offset pos) {
    for (var bond in bonds) {
      Offset p1 = atoms[bond.startIndex].position;
      Offset p2 = atoms[bond.endIndex].position;
      
      double l2 = (p1 - p2).distanceSquared;
      if (l2 == 0) continue;
      
      double t = max(0, min(1, (pos.dx - p1.dx) * (p2.dx - p1.dx) + (pos.dy - p1.dy) * (p2.dy - p1.dy)) / l2);
      Offset projection = Offset(p1.dx + t * (p2.dx - p1.dx), p1.dy + t * (p2.dy - p1.dy));
      if ((pos - projection).distance < 15.0) {
        return bond;
      }
    }
    return null;
  }

  void _addBenzeneRing() {
    setState(() {
      Offset center = const Offset(150, 150);
      if (atoms.isNotEmpty) {
        center = atoms.last.position + const Offset(80, 80);
      }
      
      int startIndex = atoms.length;
      double radius = 40.0;
      for (int i = 0; i < 6; i++) {
        double angle = i * pi / 3;
        atoms.add(AtomNode(
          Offset(center.dx + radius * cos(angle), center.dy + radius * sin(angle)),
          'C'
        ));
      }
      
      for (int i = 0; i < 6; i++) {
        int next = (i + 1) % 6;
        bonds.add(BondEdge(startIndex + i, startIndex + next, (i % 2 == 0) ? 2 : 1));
      }
    });
    _generateMockSmiles();
  }

  void _handleTapDown(TapDownDetails details) {
    Offset pos = details.localPosition;
    
    if (currentMode == DrawMode.erase) {
      int? atomIndex = _findAtomAtPosition(pos);
      if (atomIndex != null) {
        setState(() {
          bonds.removeWhere((b) => b.startIndex == atomIndex || b.endIndex == atomIndex);
          atoms.removeAt(atomIndex);
          for (var b in bonds) {
            if (b.startIndex > atomIndex) b.startIndex--;
            if (b.endIndex > atomIndex) b.endIndex--;
          }
        });
        _generateMockSmiles();
        return;
      }
      
      BondEdge? bond = _findBondAtPosition(pos);
      if (bond != null) {
        setState(() {
          bonds.remove(bond);
        });
        _generateMockSmiles();
        return;
      }
    } else if (currentMode == DrawMode.addBond) {
      BondEdge? bond = _findBondAtPosition(pos);
      if (bond != null) {
        setState(() {
          bond.type = (bond.type % 3) + 1; // 1->2->3->1
        });
        _generateMockSmiles();
      }
    } else if (currentMode == DrawMode.draw) {
      int? atomIndex = _findAtomAtPosition(pos);
      if (atomIndex == null) {
        setState(() {
          atoms.add(AtomNode(pos, selectedElement));
        });
        _generateMockSmiles();
      } else {
        setState(() {
          atoms[atomIndex].symbol = selectedElement;
        });
        _generateMockSmiles();
      }
    }
  }

  void _handlePanStart(DragStartDetails details) {
    if (currentMode == DrawMode.addBond || currentMode == DrawMode.draw) {
      int? idx = _findAtomAtPosition(details.localPosition);
      if (idx != null) {
        setState(() {
          dragStartIndex = idx;
          currentDragPos = details.localPosition;
        });
      }
    }
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (dragStartIndex != null) {
      setState(() {
        currentDragPos = details.localPosition;
      });
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    if (dragStartIndex != null && currentDragPos != null) {
      int? endIndex = _findAtomAtPosition(currentDragPos!);
      
      if (endIndex != null && endIndex != dragStartIndex) {
        bool bondExists = false;
        for (var b in bonds) {
          if ((b.startIndex == dragStartIndex && b.endIndex == endIndex) ||
              (b.endIndex == dragStartIndex && b.startIndex == endIndex)) {
            setState(() {
              b.type = (b.type % 3) + 1;
            });
            bondExists = true;
            break;
          }
        }
        if (!bondExists) {
          setState(() {
            bonds.add(BondEdge(dragStartIndex!, endIndex, 1));
          });
        }
      } else if (endIndex == null && currentMode == DrawMode.draw) {
        setState(() {
          atoms.add(AtomNode(currentDragPos!, selectedElement));
          bonds.add(BondEdge(dragStartIndex!, atoms.length - 1, 1));
        });
      }
      
      setState(() {
        dragStartIndex = null;
        currentDragPos = null;
      });
      _generateMockSmiles();
    }
  }

  Widget _buildElementButton(String symbol, Color color) {
    bool isSelected = selectedElement == symbol && currentMode == DrawMode.draw;
    return InkWell(
      onTap: () {
        setState(() {
          selectedElement = symbol;
          currentMode = DrawMode.draw;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
          border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          symbol,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          color: Theme.of(context).cardColor,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildElementButton('C', Colors.blueGrey),
                  _buildElementButton('O', Colors.red),
                  _buildElementButton('N', Colors.blue),
                  _buildElementButton('S', Colors.orange),
                  _buildElementButton('H', Colors.grey),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.hexagon_outlined),
                    tooltip: 'Benzen Halkası Ekle',
                    onPressed: _addBenzeneRing,
                    color: Colors.black87,
                  ),
                  IconButton(
                    icon: const Icon(Icons.timeline),
                    tooltip: 'Bağ Ekle/Düzenle',
                    onPressed: () => setState(() => currentMode = DrawMode.addBond),
                    color: currentMode == DrawMode.addBond ? Theme.of(context).primaryColor : Colors.black87,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Silgi',
                    onPressed: () => setState(() => currentMode = DrawMode.erase),
                    color: currentMode == DrawMode.erase ? Colors.red : Colors.black87,
                  ),
                  IconButton(
                    icon: const Icon(Icons.clear_all),
                    tooltip: 'Tümünü Temizle',
                    onPressed: clearCanvas,
                    color: Colors.black87,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onPanStart: _handlePanStart,
            onPanUpdate: _handlePanUpdate,
            onPanEnd: _handlePanEnd,
            child: Container(
              color: Colors.white,
              child: CustomPaint(
                painter: _MoleculePainter(atoms, bonds, dragStartIndex, currentDragPos),
                size: Size.infinite,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MoleculePainter extends CustomPainter {
  final List<AtomNode> atoms;
  final List<BondEdge> bonds;
  final int? dragStartIndex;
  final Offset? dragEndPos;

  _MoleculePainter(this.atoms, this.bonds, this.dragStartIndex, this.dragEndPos);

  Color _getElementColor(String symbol) {
    switch (symbol) {
      case 'O': return Colors.red;
      case 'N': return Colors.blue;
      case 'S': return Colors.orange;
      case 'H': return Colors.grey;
      case 'C': 
      default: return Colors.blueGrey;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);

    final paintBond = Paint()
      ..color = Colors.black87
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    if (dragStartIndex != null && dragEndPos != null) {
      canvas.drawLine(atoms[dragStartIndex!].position, dragEndPos!, Paint()..color=Colors.grey..strokeWidth=2.0..style=PaintingStyle.stroke);
    }

    for (var bond in bonds) {
      Offset p1 = atoms[bond.startIndex].position;
      Offset p2 = atoms[bond.endIndex].position;
      
      double angle = atan2(p2.dy - p1.dy, p2.dx - p1.dx);
      Offset offset = Offset(sin(angle), -cos(angle)) * 4.0; 
      
      if (bond.type == 1) {
        canvas.drawLine(p1, p2, paintBond);
      } else if (bond.type == 2) {
        canvas.drawLine(p1 + offset, p2 + offset, paintBond);
        canvas.drawLine(p1 - offset, p2 - offset, paintBond);
      } else if (bond.type == 3) {
        canvas.drawLine(p1, p2, paintBond);
        canvas.drawLine(p1 + offset * 2, p2 + offset * 2, paintBond);
        canvas.drawLine(p1 - offset * 2, p2 - offset * 2, paintBond);
      }
    }

    for (var atom in atoms) {
      final paintAtom = Paint()
        ..color = _getElementColor(atom.symbol)
        ..style = PaintingStyle.fill;
        
      canvas.drawCircle(atom.position, 14.0, paintAtom);
      
      final textSpan = TextSpan(
        text: atom.symbol,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(atom.position.dx - textPainter.width / 2, atom.position.dy - textPainter.height / 2));
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.15)
      ..strokeWidth = 1;
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
