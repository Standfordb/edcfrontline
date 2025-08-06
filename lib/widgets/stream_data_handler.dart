import 'package:flutter/material.dart';

class StreamDataHandler<T> extends StatelessWidget {
  final Stream<T> stream;
  final Widget Function(BuildContext context, T data) builder;
  final String? errorMessage;

  const StreamDataHandler({
    super.key,
    required this.stream,
    required this.builder,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(errorMessage ?? 'An unexpected error occurred: ${snapshot.error}'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: SizedBox.shrink()); // Removed CircularProgressIndicator
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text('No data available.'));
        }

        return builder(context, snapshot.data as T);
      },
    );
  }
}
