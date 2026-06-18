import 'dart:async';

class RetryTask {
  final String id;
  final Future<void> Function() task;
  int attempt;

  RetryTask({required this.id, required this.task, this.attempt = 0});
}

class RetryQueue {
  final List<RetryTask> _queue = [];
  bool _running = false;

  void add(RetryTask task) {
    _queue.add(task);
    _process();
  }

  void _process() {
    if (_running) return;
    _running = true;

    Timer.periodic(const Duration(seconds: 2), (timer) async {
      if (_queue.isEmpty) {
        timer.cancel();
        _running = false;
        return;
      }

      final task = _queue.first;

      try {
        await task.task();
        _queue.removeAt(0);
      } catch (_) {
        task.attempt++;

        if (task.attempt > 3) {
          _queue.removeAt(0);
        }
      }
    });
  }
}
