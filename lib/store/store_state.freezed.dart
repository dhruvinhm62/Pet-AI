// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'store_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StoreState {

 bool get isInitialized; bool get isLoading; bool get isActive; bool get isPurchasing; EntitlementInfo? get activeEntitlement; Offerings? get offerings; List<Package> get availablePackages; String? get errorMessage;
/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoreStateCopyWith<StoreState> get copyWith => _$StoreStateCopyWithImpl<StoreState>(this as StoreState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoreState&&(identical(other.isInitialized, isInitialized) || other.isInitialized == isInitialized)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isPurchasing, isPurchasing) || other.isPurchasing == isPurchasing)&&(identical(other.activeEntitlement, activeEntitlement) || other.activeEntitlement == activeEntitlement)&&(identical(other.offerings, offerings) || other.offerings == offerings)&&const DeepCollectionEquality().equals(other.availablePackages, availablePackages)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,isInitialized,isLoading,isActive,isPurchasing,activeEntitlement,offerings,const DeepCollectionEquality().hash(availablePackages),errorMessage);

@override
String toString() {
  return 'StoreState(isInitialized: $isInitialized, isLoading: $isLoading, isActive: $isActive, isPurchasing: $isPurchasing, activeEntitlement: $activeEntitlement, offerings: $offerings, availablePackages: $availablePackages, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $StoreStateCopyWith<$Res>  {
  factory $StoreStateCopyWith(StoreState value, $Res Function(StoreState) _then) = _$StoreStateCopyWithImpl;
@useResult
$Res call({
 bool isInitialized, bool isLoading, bool isActive, bool isPurchasing, EntitlementInfo? activeEntitlement, Offerings? offerings, List<Package> availablePackages, String? errorMessage
});




}
/// @nodoc
class _$StoreStateCopyWithImpl<$Res>
    implements $StoreStateCopyWith<$Res> {
  _$StoreStateCopyWithImpl(this._self, this._then);

  final StoreState _self;
  final $Res Function(StoreState) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isInitialized = null,Object? isLoading = null,Object? isActive = null,Object? isPurchasing = null,Object? activeEntitlement = freezed,Object? offerings = freezed,Object? availablePackages = null,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
isInitialized: null == isInitialized ? _self.isInitialized : isInitialized // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isPurchasing: null == isPurchasing ? _self.isPurchasing : isPurchasing // ignore: cast_nullable_to_non_nullable
as bool,activeEntitlement: freezed == activeEntitlement ? _self.activeEntitlement : activeEntitlement // ignore: cast_nullable_to_non_nullable
as EntitlementInfo?,offerings: freezed == offerings ? _self.offerings : offerings // ignore: cast_nullable_to_non_nullable
as Offerings?,availablePackages: null == availablePackages ? _self.availablePackages : availablePackages // ignore: cast_nullable_to_non_nullable
as List<Package>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StoreState].
extension StoreStatePatterns on StoreState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoreState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoreState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoreState value)  $default,){
final _that = this;
switch (_that) {
case _StoreState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoreState value)?  $default,){
final _that = this;
switch (_that) {
case _StoreState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isInitialized,  bool isLoading,  bool isActive,  bool isPurchasing,  EntitlementInfo? activeEntitlement,  Offerings? offerings,  List<Package> availablePackages,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoreState() when $default != null:
return $default(_that.isInitialized,_that.isLoading,_that.isActive,_that.isPurchasing,_that.activeEntitlement,_that.offerings,_that.availablePackages,_that.errorMessage);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isInitialized,  bool isLoading,  bool isActive,  bool isPurchasing,  EntitlementInfo? activeEntitlement,  Offerings? offerings,  List<Package> availablePackages,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _StoreState():
return $default(_that.isInitialized,_that.isLoading,_that.isActive,_that.isPurchasing,_that.activeEntitlement,_that.offerings,_that.availablePackages,_that.errorMessage);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isInitialized,  bool isLoading,  bool isActive,  bool isPurchasing,  EntitlementInfo? activeEntitlement,  Offerings? offerings,  List<Package> availablePackages,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _StoreState() when $default != null:
return $default(_that.isInitialized,_that.isLoading,_that.isActive,_that.isPurchasing,_that.activeEntitlement,_that.offerings,_that.availablePackages,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _StoreState implements StoreState {
  const _StoreState({this.isInitialized = false, this.isLoading = false, this.isActive = false, this.isPurchasing = false, this.activeEntitlement, this.offerings, final  List<Package> availablePackages = const [], this.errorMessage}): _availablePackages = availablePackages;
  

@override@JsonKey() final  bool isInitialized;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  bool isPurchasing;
@override final  EntitlementInfo? activeEntitlement;
@override final  Offerings? offerings;
 final  List<Package> _availablePackages;
@override@JsonKey() List<Package> get availablePackages {
  if (_availablePackages is EqualUnmodifiableListView) return _availablePackages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availablePackages);
}

@override final  String? errorMessage;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoreStateCopyWith<_StoreState> get copyWith => __$StoreStateCopyWithImpl<_StoreState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoreState&&(identical(other.isInitialized, isInitialized) || other.isInitialized == isInitialized)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isPurchasing, isPurchasing) || other.isPurchasing == isPurchasing)&&(identical(other.activeEntitlement, activeEntitlement) || other.activeEntitlement == activeEntitlement)&&(identical(other.offerings, offerings) || other.offerings == offerings)&&const DeepCollectionEquality().equals(other._availablePackages, _availablePackages)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,isInitialized,isLoading,isActive,isPurchasing,activeEntitlement,offerings,const DeepCollectionEquality().hash(_availablePackages),errorMessage);

@override
String toString() {
  return 'StoreState(isInitialized: $isInitialized, isLoading: $isLoading, isActive: $isActive, isPurchasing: $isPurchasing, activeEntitlement: $activeEntitlement, offerings: $offerings, availablePackages: $availablePackages, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$StoreStateCopyWith<$Res> implements $StoreStateCopyWith<$Res> {
  factory _$StoreStateCopyWith(_StoreState value, $Res Function(_StoreState) _then) = __$StoreStateCopyWithImpl;
@override @useResult
$Res call({
 bool isInitialized, bool isLoading, bool isActive, bool isPurchasing, EntitlementInfo? activeEntitlement, Offerings? offerings, List<Package> availablePackages, String? errorMessage
});




}
/// @nodoc
class __$StoreStateCopyWithImpl<$Res>
    implements _$StoreStateCopyWith<$Res> {
  __$StoreStateCopyWithImpl(this._self, this._then);

  final _StoreState _self;
  final $Res Function(_StoreState) _then;

/// Create a copy of StoreState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isInitialized = null,Object? isLoading = null,Object? isActive = null,Object? isPurchasing = null,Object? activeEntitlement = freezed,Object? offerings = freezed,Object? availablePackages = null,Object? errorMessage = freezed,}) {
  return _then(_StoreState(
isInitialized: null == isInitialized ? _self.isInitialized : isInitialized // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isPurchasing: null == isPurchasing ? _self.isPurchasing : isPurchasing // ignore: cast_nullable_to_non_nullable
as bool,activeEntitlement: freezed == activeEntitlement ? _self.activeEntitlement : activeEntitlement // ignore: cast_nullable_to_non_nullable
as EntitlementInfo?,offerings: freezed == offerings ? _self.offerings : offerings // ignore: cast_nullable_to_non_nullable
as Offerings?,availablePackages: null == availablePackages ? _self._availablePackages : availablePackages // ignore: cast_nullable_to_non_nullable
as List<Package>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
