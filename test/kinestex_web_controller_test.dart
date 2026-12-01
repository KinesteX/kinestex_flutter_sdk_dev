import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinestex_sdk_flutter/src/core/kinestex_web_controller.dart';

/// A WebView whose canGoBack() answers when the test says so.
class _FakeWebView extends Fake implements InAppWebViewController {
  final canGoBackAnswer = Completer<bool>();
  int goBackCalls = 0;

  @override
  void addJavaScriptHandler(
      {required String handlerName,
      required JavaScriptHandlerCallback callback}) {}

  @override
  Future<bool> canGoBack() => canGoBackAnswer.future;

  @override
  Future<void> goBack() async => goBackCalls++;
}

void main() {
  final controller = KinesteXWebViewController();

  tearDown(() => controller.dispose());

  test('lets the route pop when there is no WebView', () async {
    expect(await controller.onBackPressed(), isTrue);
  });

  test('goes back in the WebView history when it can, instead of popping',
      () async {
    final webView = _FakeWebView();
    controller.onWebViewCreated(webView);
    webView.canGoBackAnswer.complete(true);

    expect(await controller.onBackPressed(), isFalse);
    expect(webView.goBackCalls, 1);
  });

  test(
      'lets the route pop, without throwing, when the WebView is disposed '
      'while canGoBack() is pending', () async {
    final webView = _FakeWebView();
    controller.onWebViewCreated(webView);

    final pressed = controller.onBackPressed();
    // A second back press or the host closing the view disposes the WebView.
    controller.onWebViewDisposed(webView);
    webView.canGoBackAnswer.complete(true);

    expect(await pressed, isTrue);
    expect(webView.goBackCalls, 0);
  });

  test('lets the route pop when the WebView platform call fails', () async {
    final webView = _FakeWebView();
    controller.onWebViewCreated(webView);
    webView.canGoBackAnswer
        .completeError(PlatformException(code: 'disposed'));

    expect(await controller.onBackPressed(), isTrue);
  });
}
