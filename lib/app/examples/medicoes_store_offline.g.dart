// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicoes_store_offline.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MedicoesStoreOffline on _MedicoesStoreOffline, Store {
  late final _$itemsAtom =
      Atom(name: '_MedicoesStoreOffline.items', context: context);

  @override
  ObservableList<Map<String, dynamic>> get items {
    _$itemsAtom.reportRead();
    return super.items;
  }

  @override
  set items(ObservableList<Map<String, dynamic>> value) {
    _$itemsAtom.reportWrite(value, super.items, () {
      super.items = value;
    });
  }

  @override
  String toString() {
    return '''
items: ${items}
    ''';
  }
}
