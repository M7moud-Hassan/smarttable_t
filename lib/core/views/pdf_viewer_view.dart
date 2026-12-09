import 'package:flutter/material.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:smart_table_app/core/extensions/context_extensions.dart';
import 'package:smart_table_app/core/widgets/custom_error_widget.dart';

class PdfViwerView extends StatefulWidget {
  const PdfViwerView({super.key, required this.url, this.title = ''});
  final String url;
  final String title;

  @override
  State<PdfViwerView> createState() => _PdfViwerViewState();
}

class _PdfViwerViewState extends State<PdfViwerView> {
  int page = 1;
  int _attempt = 0;
  Object? _renderError;

  Widget _buildError(Object? error) => CustomErrorWidget(
        error: error,
        onTap: () => setState(() {
          _renderError = null;
          _attempt++;
        }),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
        ),
        body: _renderError != null
            ? _buildError(_renderError)
            : Stack(
                children: [
                  PDF(
                    onPageChanged: (currentPage, total) =>
                        setState(() => page = (currentPage ?? 1)),
                    backgroundColor: Colors.grey,
                    onError: (error) {
                      if (mounted) setState(() => _renderError = error);
                    },
                  ).cachedFromUrl(
                    widget.url,
                    key: ValueKey(_attempt),
                    placeholder: (progress) =>
                        Center(child: Text('$progress %')),
                    errorWidget: _buildError,
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${context.locale.page} ${page + 1}',
                            style: context.textTheme.bodyLarge),
                      ],
                    ),
                  ),
                ],
              ));
  }
}
