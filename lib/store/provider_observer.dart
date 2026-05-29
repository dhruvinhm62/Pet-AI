// Project: 	   rise_real_estate
// File:    	   provider_observer
// Path:    	   lib/core/loggers/provider_observer.dart
// Author:       Ali Akbar
// Date:        07-09-25 22:35:18 -- Sunday
// Description:

import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';

base class Logger extends ProviderObserver {
  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    final provider = context.provider;
    log(
      '${provider.name ?? provider.runtimeType} value: $value',
      name: 'Provider Added',
    );
    super.didAddProvider(context, value);
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    final provider = context.provider;
    log('${provider.name ?? provider.runtimeType}', name: 'Disposed Provider');
    super.didDisposeProvider(context);
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    final provider = context.provider;
    log(
      '${provider.name ?? provider.runtimeType} changed: $newValue',
      name: 'Provider Log',
    );
  }
}
