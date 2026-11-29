import 'dart:io';

import 'package:bekia_pay/features/materials/domain/entities/material_entity.dart';
import 'package:bekia_pay/features/materials/domain/repos/materials_repo.dart';
import 'package:bekia_pay/features/materials/domain/use_cases/get_materials_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMaterialsRepo extends Mock implements MaterialsRepo {}

void main() {
  late MockMaterialsRepo repository;
  late GetMaterialsUseCase useCase;

  setUp(() {
    repository = MockMaterialsRepo();
    useCase = GetMaterialsUseCase(repository: repository);
  });

  test('returns materials from the repository', () async {
    const materials = [MaterialEntity(id: 'm1', materialName: 'Paper', materialImage: 'paper.png', materialPoints: '5')];
    when(() => repository.getMaterials()).thenAnswer((_) async => materials);
    expect(await useCase(), same(materials));
    verify(() => repository.getMaterials()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates repository errors', () async {
    final error = Exception('Could not load materials');
    when(() => repository.getMaterials()).thenThrow(error);
    await expectLater(() => useCase(), throwsA(same(error)));
    verify(() => repository.getMaterials()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('propagates network failures', () async {
    when(() => repository.getMaterials()).thenThrow(const SocketException('No internet connection'));
    await expectLater(() => useCase(), throwsA(isA<SocketException>()));
    verify(() => repository.getMaterials()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
