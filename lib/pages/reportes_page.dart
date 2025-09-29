// lib/pages/reportes_page.dart
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportesPage extends StatefulWidget {
  const ReportesPage({super.key});

  @override
  State<ReportesPage> createState() => _ReportesPageState();
}

class _ReportesPageState extends State<ReportesPage> {
  String _tipoReporte = "Empleados";
  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  final List<Map<String, dynamic>> _reportesGenerados = [];

  String _formatDate(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

  // --- Streams desde Firestore (convierte Timestamp a DateTime)
  Stream<List<Map<String, dynamic>>> _streamCollection(String path) {
    final coll = FirebaseFirestore.instance.collection(path);
    return coll.snapshots().map((snap) {
      return snap.docs.map((doc) {
        final raw = Map<String, dynamic>.from(doc.data() as Map<String, dynamic>);
        raw.updateAll((k, v) {
          if (v is Timestamp) return v.toDate();
          return v;
        });
        raw['id'] = doc.id;
        return raw;
      }).toList();
    });
  }

  Future<void> _seleccionarFecha(BuildContext context, bool esInicio) async {
    final sel = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (sel != null) {
      setState(() {
        if (esInicio) {
          _fechaInicio = sel;
        } else {
          _fechaFin = sel;
        }
      });
    }
  }

  // ----------------------------- TABLA --------------------------------
  Widget _tablaFromDocs(List<Map<String, dynamic>> docs) {
    if (_tipoReporte == "Empleados") {
      return _tablaWrapper(
        columns: const [
          DataColumn(label: Text("Nombre")),
          DataColumn(label: Text("Departamento")),
        ],
        rows: docs
            .map((d) => DataRow(cells: [
                  DataCell(Text(d['nombre']?.toString() ?? '—')),
                  DataCell(Text(d['departamento']?.toString() ?? '—')),
                ]))
            .toList(),
      );
    } else if (_tipoReporte == "Contrataciones") {
      return _tablaWrapper(
        columns: const [
          DataColumn(label: Text("Empleado")),
          DataColumn(label: Text("Cargo")),
          DataColumn(label: Text("Inicio")),
          DataColumn(label: Text("Fin")),
        ],
        rows: docs.map((d) {
          final inicio = d['fechaInicio'];
          final fin = d['fechaFin'];
          final inicioStr =
              inicio is DateTime ? _formatDate(inicio) : inicio?.toString() ?? '—';
          final finStr = fin is DateTime ? _formatDate(fin) : fin?.toString() ?? '—';
          return DataRow(cells: [
            DataCell(Text(d['empleado']?.toString() ?? '—')),
            DataCell(Text(d['cargo']?.toString() ?? '—')),
            DataCell(Text(inicioStr)),
            DataCell(Text(finStr)),
          ]);
        }).toList(),
      );
    } else if (_tipoReporte == "Nómina") {
      return _tablaWrapper(
        columns: const [
          DataColumn(label: Text("Empleado")),
          DataColumn(label: Text("Monto (Bs)")),
          DataColumn(label: Text("Fecha")),
          DataColumn(label: Text("Estado")),
        ],
        rows: docs.map((d) {
          final fecha = d['fecha'] is DateTime
              ? _formatDate(d['fecha'])
              : d['fecha']?.toString() ?? '—';
          final monto = (d['monto'] is num)
              ? (d['monto'] as num).toDouble().toStringAsFixed(2)
              : d['monto']?.toString() ?? '0.00';
          return DataRow(cells: [
            DataCell(Text(d['empleado']?.toString() ?? '—')),
            DataCell(Text(monto)),
            DataCell(Text(fecha)),
            DataCell(Text(d['estado']?.toString() ?? '—')),
          ]);
        }).toList(),
      );
    } else if (_tipoReporte == "Sanciones") {
      return _tablaWrapper(
        columns: const [
          DataColumn(label: Text("Empleado")),
          DataColumn(label: Text("Tipo")),
          DataColumn(label: Text("Fecha")),
          DataColumn(label: Text("Motivo")),
        ],
        rows: docs.map((d) {
          final fecha = d['fecha'] is DateTime ? _formatDate(d['fecha']) : d['fecha']?.toString() ?? '—';
          return DataRow(cells: [
            DataCell(Text(d['empleado']?.toString() ?? '—')),
            DataCell(Text(d['tipo']?.toString() ?? '—')),
            DataCell(Text(fecha)),
            DataCell(Text(d['motivo']?.toString() ?? '—')),
          ]);
        }).toList(),
      );
    } else {
      return const Text("Seleccione un tipo de reporte");
    }
  }

  Widget _tablaWrapper({
    required List<DataColumn> columns,
    required List<DataRow> rows,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: columns,
        rows: rows,
        headingRowColor:
            MaterialStateProperty.all(const Color(0xFF2A5298).withOpacity(0.08)),
        headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A2E44)),
        dataRowHeight: 48,
        columnSpacing: 22,
        border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade300, width: 0.5)),
      ),
    );
  }

  // ----------------------------- GRÁFICOS --------------------------------
  Widget _graficoFromDocs(List<Map<String, dynamic>> docs) {
    if (_tipoReporte == "Empleados") {
      final counts = <String, int>{};
      for (var d in docs) {
        final dept = (d['departamento'] ?? 'Sin área').toString();
        counts[dept] = (counts[dept] ?? 0) + 1;
      }
      final entries = counts.entries.toList();
      if (entries.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: 240,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i >= 0 && i < entries.length) {
                    return Text(entries[i].key, style: const TextStyle(fontSize: 10));
                  }
                  return const Text('');
                }, reservedSize: 60),
              ),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            ),
            borderData: FlBorderData(show: false),
            barGroups: entries.asMap().entries.map((entry) {
              final idx = entry.key;
              final val = entry.value.value.toDouble();
              return BarChartGroupData(x: idx, barRods: [BarChartRodData(toY: val, color: const Color(0xFFF6AD55), width: 20)]);
            }).toList(),
          ),
        ),
      );
    } else if (_tipoReporte == "Sanciones") {
      final counts = <String, int>{};
      for (var d in docs) {
        final tipo = (d['tipo'] ?? 'Otro').toString();
        counts[tipo] = (counts[tipo] ?? 0) + 1;
      }
      final sections = counts.entries.map((e) {
        final idx = counts.keys.toList().indexOf(e.key);
        final color = Colors.primaries[idx % Colors.primaries.length].shade300;
        return PieChartSectionData(
          value: e.value.toDouble(),
          title: '${e.key} (${e.value})',
          color: color,
          radius: 60,
          titleStyle: const TextStyle(fontSize: 12),
        );
      }).toList();

      if (sections.isEmpty) return const SizedBox.shrink();
      return SizedBox(height: 240, child: PieChart(PieChartData(sections: sections, sectionsSpace: 6)));
    } else if (_tipoReporte == "Nómina") {
      final spots = docs.asMap().entries.map((e) {
        final idx = e.key.toDouble();
        final monto = (e.value['monto'] is num) ? (e.value['monto'] as num).toDouble() : 0.0;
        return FlSpot(idx, monto);
      }).toList();
      if (spots.isEmpty) return const SizedBox.shrink();
      return SizedBox(
        height: 240,
        child: LineChart(LineChartData(
          titlesData: FlTitlesData(leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))),
          lineBarsData: [LineChartBarData(spots: spots, isCurved: true, barWidth: 3, color: const Color(0xFFF6AD55))],
        )),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  // ----------------------------- PDF / CSV / IMPRIMIR ------------------
  Future<Uint8List> _generarPdfBytesFromDocs(List<Map<String, dynamic>> docs) async {
    final doc = pw.Document();
    final title = 'Reporte: $_tipoReporte';
    final filtro = 'Filtros: ${_fechaInicio != null ? _formatDate(_fechaInicio!) : '-'} → ${_fechaFin != null ? _formatDate(_fechaFin!) : '-'}';

    final rows = <List<String>>[];

    if (_tipoReporte == "Empleados") {
      rows.add(['Nombre', 'Departamento']);
      for (var d in docs) {
        rows.add([d['nombre']?.toString() ?? '', d['departamento']?.toString() ?? '']);
      }
    } else if (_tipoReporte == "Contrataciones") {
      rows.add(['Empleado', 'Cargo', 'Inicio', 'Fin']);
      for (var d in docs) {
        final inicio = d['fechaInicio'] is DateTime ? _formatDate(d['fechaInicio']) : d['fechaInicio']?.toString() ?? '';
        final fin = d['fechaFin'] is DateTime ? _formatDate(d['fechaFin']) : d['fechaFin']?.toString() ?? '';
        rows.add([d['empleado']?.toString() ?? '', d['cargo']?.toString() ?? '', inicio, fin]);
      }
    } else if (_tipoReporte == "Nómina") {
      rows.add(['Empleado', 'Monto', 'Fecha', 'Estado']);
      for (var d in docs) {
        final fecha = d['fecha'] is DateTime ? _formatDate(d['fecha']) : d['fecha']?.toString() ?? '';
        final monto = (d['monto'] is num) ? (d['monto'] as num).toDouble().toStringAsFixed(2) : d['monto']?.toString() ?? '';
        rows.add([d['empleado']?.toString() ?? '', monto, fecha, d['estado']?.toString() ?? '']);
      }
    } else if (_tipoReporte == "Sanciones") {
      rows.add(['Empleado', 'Tipo', 'Fecha', 'Motivo']);
      for (var d in docs) {
        final fecha = d['fecha'] is DateTime ? _formatDate(d['fecha']) : d['fecha']?.toString() ?? '';
        rows.add([d['empleado']?.toString() ?? '', d['tipo']?.toString() ?? '', fecha, d['motivo']?.toString() ?? '']);
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            pw.Header(level: 0, child: pw.Text(title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold))),
            pw.Text(filtro),
            pw.SizedBox(height: 10),
            if (rows.isNotEmpty)
              pw.Table.fromTextArray(
                headers: rows.first,
                data: rows.length > 1 ? rows.sublist(1) : [],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            pw.SizedBox(height: 12),
            pw.Text('Generado: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
          ];
        },
      ),
    );

    return await doc.save();
  }

  Future<void> _onGenerarPdfPressed(List<Map<String, dynamic>> docs) async {
    try {
      final bytes = await _generarPdfBytesFromDocs(docs);
      // guardar en memoria local para historial
      setState(() {
        _reportesGenerados.insert(0, {
          'tipo': _tipoReporte,
          'fecha': DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
          'bytes': bytes,
        });
      });

      // abrir diálogo de impresión/guardar (printing se encargará de lanzar diálogo)
      await Printing.layoutPdf(onLayout: (format) => bytes);

      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PDF generado ($_tipoReporte)')));
    } catch (e) {
      debugPrint('Error generando PDF: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al generar PDF')));
    }
  }

  Future<void> _onImprimirPressed(List<Map<String, dynamic>> docs) async {
    try {
      final bytes = await _generarPdfBytesFromDocs(docs);
      await Printing.layoutPdf(onLayout: (format) => bytes);
    } catch (e) {
      debugPrint('Error imprimiendo: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error enviando a impresión')));
    }
  }

  Future<void> _exportCsvToClipboard(List<Map<String, dynamic>> docs) async {
    final rows = <List<String>>[];
    if (_tipoReporte == "Empleados") {
      rows.add(['Nombre', 'Departamento']);
      for (var d in docs) rows.add([d['nombre']?.toString() ?? '', d['departamento']?.toString() ?? '']);
    } else if (_tipoReporte == "Contrataciones") {
      rows.add(['Empleado', 'Cargo', 'Inicio', 'Fin']);
      for (var d in docs) {
        final inicio = d['fechaInicio'] is DateTime ? _formatDate(d['fechaInicio']) : d['fechaInicio']?.toString() ?? '';
        final fin = d['fechaFin'] is DateTime ? _formatDate(d['fechaFin']) : d['fechaFin']?.toString() ?? '';
        rows.add([d['empleado']?.toString() ?? '', d['cargo']?.toString() ?? '', inicio, fin]);
      }
    } else if (_tipoReporte == "Nómina") {
      rows.add(['Empleado', 'Monto', 'Fecha', 'Estado']);
      for (var d in docs) {
        final fecha = d['fecha'] is DateTime ? _formatDate(d['fecha']) : d['fecha']?.toString() ?? '';
        final monto = (d['monto'] is num) ? (d['monto'] as num).toDouble().toStringAsFixed(2) : d['monto']?.toString() ?? '';
        rows.add([d['empleado']?.toString() ?? '', monto, fecha, d['estado']?.toString() ?? '']);
      }
    } else if (_tipoReporte == "Sanciones") {
      rows.add(['Empleado', 'Tipo', 'Fecha', 'Motivo']);
      for (var d in docs) {
        final fecha = d['fecha'] is DateTime ? _formatDate(d['fecha']) : d['fecha']?.toString() ?? '';
        rows.add([d['empleado']?.toString() ?? '', d['tipo']?.toString() ?? '', fecha, d['motivo']?.toString() ?? '']);
      }
    }

    final buffer = StringBuffer();
    for (final row in rows) {
      final csvRow = row.map((cell) {
        final cellStr = cell.replaceAll('"', '""');
        if (cellStr.contains(',') || cellStr.contains('"') || cellStr.contains('\n')) return '"$cellStr"';
        return cellStr;
      }).join(',');
      buffer.writeln(csvRow);
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copiado al portapapeles')));
  }

  // ----------------------------- UI --------------------------------
  Widget _kpiCardLive(String titulo, Stream<List<Map<String, dynamic>>> stream) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        final count = snap.hasData ? snap.data!.length : 0;
        return _kpiCard(titulo, count);
      },
    );
  }

  Widget _kpiCard(String titulo, int valor) {
    return Container(
      width: 200,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFFFFAF0), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text("$valor", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
          const SizedBox(height: 6),
          Text(titulo, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fechaInicioLabel = _fechaInicio == null ? 'Inicio' : _formatDate(_fechaInicio!);
    final fechaFinLabel = _fechaFin == null ? 'Fin' : _formatDate(_fechaFin!);

    Stream<List<Map<String, dynamic>>> selectedStream;
    if (_tipoReporte == 'Empleados') {
      selectedStream = _streamCollection('empleados');
    } else if (_tipoReporte == 'Contrataciones') {
      selectedStream = _streamCollection('contrataciones');
    } else if (_tipoReporte == 'Nómina') {
      selectedStream = _streamCollection('nominas');
    } else {
      selectedStream = _streamCollection('sanciones');
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reportes", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2A5298),
      ),
      body: Row(
        children: [
          // Sidebar con KPIs (vivo)
          Container(
            width: 240,
            color: const Color(0xFF1A2E44),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _kpiCardLive("Empleados", _streamCollection('empleados')),
                _kpiCardLive("Contrataciones", _streamCollection('contrataciones')),
                _kpiCardLive("Nómina", _streamCollection('nominas')),
                _kpiCardLive("Sanciones", _streamCollection('sanciones')),
              ],
            ),
          ),

          // Contenido principal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: selectedStream,
                builder: (context, snapshot) {
                  final docs = snapshot.data ?? <Map<String, dynamic>>[];
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // FILTROS
                        const Text('Filtros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _tipoReporte,
                                items: const [
                                  DropdownMenuItem(value: "Empleados", child: Text("Empleados")),
                                  DropdownMenuItem(value: "Contrataciones", child: Text("Contrataciones")),
                                  DropdownMenuItem(value: "Nómina", child: Text("Nómina")),
                                  DropdownMenuItem(value: "Sanciones", child: Text("Sanciones")),
                                ],
                                onChanged: (v) => setState(() => _tipoReporte = v ?? "Empleados"),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () => _seleccionarFecha(context, true),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF6AD55)),
                              child: Text(fechaInicioLabel, style: const TextStyle(color: Colors.white)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _seleccionarFecha(context, false),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF6AD55)),
                              child: Text(fechaFinLabel, style: const TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Text('Resultados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
                        const SizedBox(height: 8),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          child: Padding(padding: const EdgeInsets.all(12.0), child: _tablaFromDocs(docs)),
                        ),

                        const SizedBox(height: 18),
                        const Text('Visualización', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
                        const SizedBox(height: 8),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          child: Padding(padding: const EdgeInsets.all(12.0), child: _graficoFromDocs(docs)),
                        ),

                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _onGenerarPdfPressed(docs),
                              icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                              label: const Text('Generar PDF'),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFCF6679)),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () => _exportCsvToClipboard(docs),
                              icon: const Icon(Icons.table_chart, color: Colors.white),
                              label: const Text('Exportar CSV'),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () => _onImprimirPressed(docs),
                              icon: const Icon(Icons.print, color: Colors.white),
                              label: const Text('Imprimir'),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF455A64)),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 12),

                        const Text('Reportes generados', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E44))),
                        const SizedBox(height: 8),
                        if (_reportesGenerados.isEmpty)
                          const Text('No hay reportes generados aún.', style: TextStyle(color: Color(0xFF757575)))
                        else
                          Column(
                            children: _reportesGenerados.asMap().entries.map((e) {
                              final i = e.key;
                              final item = e.value;
                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                child: ListTile(
                                  leading: const Icon(Icons.insert_drive_file, color: Color(0xFF2A5298)),
                                  title: Text('${item['tipo']}'),
                                  subtitle: Text('Generado: ${item['fecha']}'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.download, color: Color(0xFFF6AD55)),
                                    onPressed: () async {
                                      final bytes = item['bytes'] as Uint8List?;
                                      if (bytes != null) {
                                        await Printing.layoutPdf(onLayout: (_) => bytes);
                                      } else {
                                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No hay datos para descargar')));
                                      }
                                    },
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
