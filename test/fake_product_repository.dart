import 'dart:typed_data';

import 'package:app_definitiva/features/inventory/data/product_repository.dart';

class FakeProductRepository implements ProductRepository {
  FakeProductRepository({
    Map<String, String>? locationNames,
    List<ProductCategory>? categories,
    List<ProductSupplier>? suppliers,
    Map<String, List<String>>? positions,
    this.generateBarcodeResult = '7771234567890',
    this.role = 'administrador',
  }) : locationNames =
           locationNames ??
           const {
             'tienda': 'Tienda Central',
             'almacen': 'Almacén principal',
           },
       categories =
           categories ??
           const [
             ProductCategory(id: 'cat-1', nombre: 'Alimentos'),
             ProductCategory(id: 'cat-2', nombre: 'Bebidas'),
             ProductCategory(
               id: 'sub-1',
               nombre: 'Panadería',
               categoriaPadreId: 'cat-1',
             ),
           ],
       suppliers =
           suppliers ??
           const [
             ProductSupplier(id: 'sup-1', nombre: 'Distribuidora Andina'),
           ],
       positions =
           positions ??
           const {
             'tienda': ['Estante A', 'Mostrador'],
             'almacen': ['Pasillo 1'],
           };

  final Map<String, String> locationNames;
  List<ProductCategory> categories;
  String? lastRequestedUbicacionId;
  final List<ProductSupplier> suppliers;
  final Map<String, List<String>> positions;
  String generateBarcodeResult;
  String role;

  Object? loadError;
  Object? saveError;
  Object? createCategoryError;
  Object? generateBarcodeError;
  Object? uploadPhotoError;
  bool failFirstUploadPhoto = false;
  int uploadPhotoCount = 0;

  final List<String> calls = [];
  final List<Map<String, dynamic>> saveCalls = [];
  final List<Map<String, dynamic>> uploadPhotoCalls = [];
  final List<Map<String, dynamic>> savedProducts = [];
  String? lastEmpresaId;
  String? lastUbicacionId;
  String? lastOperacionId;
  int _categoryCounter = 0;

  @override
  Future<ProductFormData> loadFormData({
    required String tipoUbicacion,
    String? ubicacionId,
  }) async {
    calls.add('loadFormData:$tipoUbicacion');
    lastRequestedUbicacionId = ubicacionId;
    if (loadError != null) {
      throw loadError!;
    }
    final defaultUbicacionId = tipoUbicacion == 'almacen'
        ? 'ubicacion-almacen'
        : 'ubicacion-tienda';
    return ProductFormData(
      empresaId: 'empresa-1',
      ubicacionId: ubicacionId ?? defaultUbicacionId,
      ubicacionNombre:
          locationNames[ubicacionId] ??
          locationNames[tipoUbicacion] ??
          'Ubicación de prueba',
      categorias: List<ProductCategory>.from(categories),
      proveedores: List<ProductSupplier>.from(suppliers),
      posiciones: List<String>.from(positions[tipoUbicacion] ?? const []),
      rol: role,
    );
  }

  @override
  Future<String> generateBarcode({required String empresaId}) async {
    calls.add('generateBarcode');
    if (generateBarcodeError != null) {
      throw generateBarcodeError!;
    }
    return generateBarcodeResult;
  }

  @override
  Future<ProductCategory> createCategory({
    required String empresaId,
    required String nombre,
    String? categoriaPadreId,
  }) async {
    calls.add('createCategory:${categoriaPadreId ?? 'root'}:$nombre');
    if (createCategoryError != null) {
      throw createCategoryError!;
    }
    _categoryCounter++;
    final category = ProductCategory(
      id: 'cat-new-$_categoryCounter',
      nombre: nombre,
      categoriaPadreId: categoriaPadreId,
    );
    categories = [...categories, category];
    return category;
  }

  @override
  Future<void> saveProduct({
    required String empresaId,
    required String ubicacionId,
    required String operacionId,
    required Map<String, dynamic> product,
  }) async {
    calls.add('saveProduct');
    lastEmpresaId = empresaId;
    lastUbicacionId = ubicacionId;
    lastOperacionId = operacionId;
    saveCalls.add({
      'empresaId': empresaId,
      'ubicacionId': ubicacionId,
      'operacionId': operacionId,
      'product': Map<String, dynamic>.from(product),
    });
    if (saveError != null) {
      throw saveError!;
    }
    savedProducts.add(Map<String, dynamic>.from(product));
  }

  @override
  Future<void> uploadPhoto({
    required String empresaId,
    required String productId,
    required Uint8List bytes,
    required String contentType,
  }) async {
    calls.add('uploadPhoto');
    uploadPhotoCount++;
    uploadPhotoCalls.add({
      'empresaId': empresaId,
      'productId': productId,
      'bytes': bytes,
      'contentType': contentType,
    });
    if (uploadPhotoError != null) {
      throw uploadPhotoError!;
    }
    if (failFirstUploadPhoto && uploadPhotoCount == 1) {
      throw Exception('upload failed');
    }
  }
}
