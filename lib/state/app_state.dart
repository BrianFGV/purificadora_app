import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

/// Estado global de la aplicación con persistencia
class AppState extends ChangeNotifier {
  // === Datos Generales ===
  List<Product> products = [];
  List<TicketItem> currentTicket = [];
  List<Sale> sales = [];
  
  InventoryState inventory = InventoryState(full: 0, empty: 0, onRoute: 0, damaged: 0);
  List<InventoryMovement> movements = [];

  // === Nuevos Datos ERP ===
  List<Branch> branches = [];
  List<Supplier> suppliers = [];
  List<Vehicle> vehicles = [];
  List<Client> clients = [];
  List<Asset> assets = [];
  List<RawMaterial> rawMaterials = [];
  List<Purchase> purchases = [];

  // === Caja y Finanzas ===
  CashRegister? activeRegister;
  List<CashRegister> registers = [];
  List<CashMovement> cashMovements = [];
  List<CreditPayment> creditPayments = [];

  SharedPreferences? _prefs;

  // === Cliente de Supabase y Listas Remotas ===
  final _supabase = Supabase.instance.client;
  
  List<ProductionRecord> _production = [];
  List<DeliveryRoute> _routes = []; // Unificada correctamente
  bool isLoading = false;

  // Getters para acceder de forma segura desde la UI
  List<ProductionRecord> get production => _production;
  List<DeliveryRoute> get routes => _routes;

  // Estadísticas globales de logística
  int get totalDeliveries => _routes.fold(0, (sum, r) => sum + r.total);
  int get completedDeliveries => _routes.fold(0, (sum, r) => sum + r.completed);

  AppState() {
    fetchProduction(); // Cargar producción al iniciar
    fetchRoutes();      // Cargar rutas al iniciar
  }

  double get totalLitersProduced => _production.fold(0, (sum, item) => sum + item.liters);

  String _generateId() =>
      DateTime.now().millisecondsSinceEpoch.toRadixString(36) +
      (DateTime.now().microsecond).toRadixString(36);

  // === Persistencia (Local) ===
  Future<void> _save() async {
    if (_prefs == null) return;
    await _prefs!.setString('sales', jsonEncode(sales.map((s) => s.toJson()).toList()));
    await _prefs!.setString('inventory', jsonEncode(inventory.toJson()));
    await _prefs!.setString('movements', jsonEncode(movements.map((m) => m.toJson()).toList()));
    await _prefs!.setString('ticket', jsonEncode(currentTicket.map((t) => t.toJson()).toList()));
  }

  // === POS ===
  double get ticketTotal => currentTicket.fold(0, (sum, item) => sum + item.subtotal);

  void addToTicket(Product product) {
    final existing = currentTicket.where((i) => i.product.id == product.id).toList();
    if (existing.isNotEmpty) {
      existing.first.qty++;
    } else {
      currentTicket.add(TicketItem(id: _generateId(), product: product));
    }
    _save();
    notifyListeners();
  }

  void updateTicketQty(String itemId, int delta) {
    final item = currentTicket.firstWhere((i) => i.id == itemId, orElse: () => currentTicket.first);
    item.qty += delta;
    if (item.qty <= 0) {
      currentTicket.removeWhere((i) => i.id == itemId);
    }
    _save();
    notifyListeners();
  }

  void removeFromTicket(String itemId) {
    currentTicket.removeWhere((i) => i.id == itemId);
    _save();
    notifyListeners();
  }

  void clearTicket() {
    currentTicket.clear();
    _save();
    notifyListeners();
  }

  Sale? completeSale(double paymentAmount, {bool isCredit = false, String? clientId}) {
    if (currentTicket.isEmpty) return null;
    final total = ticketTotal;
    
    final actualPayment = isCredit ? paymentAmount : paymentAmount;
    final change = isCredit ? 0.0 : paymentAmount - total;

    final sale = Sale(
      id: _generateId(),
      items: currentTicket.map((i) => TicketItem(id: i.id, product: i.product, qty: i.qty)).toList(),
      total: total,
      payment: actualPayment,
      change: change,
      date: DateTime.now(),
      status: isCredit ? 'credit' : 'paid',
      clientId: clientId,
    );
    sales.insert(0, sale);

    if (!isCredit && activeRegister != null) {
      addCashMovement('in', total, 'Venta en mostrador Ticket #${sale.id.substring(0, 5)}');
    }

    final garrafones = currentTicket
        .where((i) => i.product.id == 'p1' || i.product.id == 'p2')
        .fold(0, (sum, i) => sum + i.qty);
    if (garrafones > 0) {
      inventory.full = (inventory.full - garrafones).clamp(0, 99999);
      movements.insert(0, InventoryMovement(
        id: _generateId(), type: 'out',
        description: 'Venta en mostrador ($garrafones garrafones)',
        date: DateTime.now(), amount: garrafones, unit: 'Garrafones Llenos',
      ));
    }

    currentTicket.clear();
    _save();
    notifyListeners();
    return sale;
  }

  int get todaySalesCount {
    final today = DateTime.now();
    return sales.where((s) =>
        s.date.year == today.year && s.date.month == today.month && s.date.day == today.day
    ).length;
  }

  double get todaySalesTotal {
    final today = DateTime.now();
    return sales
        .where((s) => s.date.year == today.year && s.date.month == today.month && s.date.day == today.day)
        .fold(0, (sum, s) => sum + s.total);
  }

  void clearSalesHistory() {
    sales.clear();
    _save();
    notifyListeners();
  }

  // === Inventario ===
  void addMovement(InventoryMovement movement) {
    final amount = movement.amount;
    if (movement.type == 'in') {
      if (movement.unit.toLowerCase().contains('lleno')) {
        inventory.full += amount;
      } else if (movement.unit.toLowerCase().contains('vacío') || movement.unit.toLowerCase().contains('vacio')) {
        inventory.empty += amount;
      }
    } else {
      if (movement.unit.toLowerCase().contains('lleno')) {
        inventory.full = (inventory.full - amount).clamp(0, 99999);
      } else if (movement.unit.toLowerCase().contains('vacío') || movement.unit.toLowerCase().contains('vacio')) {
        inventory.empty = (inventory.empty - amount).clamp(0, 99999);
      }
    }
    movements.insert(0, movement);
    _save();
    notifyListeners();
  }

  // === Compras ===
  void receivePurchase(String purchaseId) {
    final idx = purchases.indexWhere((p) => p.id == purchaseId);
    if (idx != -1 && purchases[idx].status == 'pending') {
      purchases[idx].status = 'received';
      final rmIdx = rawMaterials.indexWhere((rm) => rm.id == purchases[idx].rawMaterialId);
      if (rmIdx != -1) {
        rawMaterials[rmIdx].stock += purchases[idx].quantity;
      }
      _save();
      notifyListeners();
    }
  }

  void addPurchase(Purchase purchase) {
    purchases.insert(0, purchase);
    _save();
    notifyListeners();
  }

  // === Caja y Finanzas ===
  void openRegister(double initialBalance) {
    activeRegister = CashRegister(
      id: _generateId(),
      openedAt: DateTime.now(),
      openingBalance: initialBalance,
      status: 'open',
    );
    registers.add(activeRegister!);
    _save();
    notifyListeners();
  }

  void closeRegister() {
    if (activeRegister != null) {
      activeRegister!.closedAt = DateTime.now();
      activeRegister!.closingBalance = activeRegister!.openingBalance + currentCashInRegister();
      activeRegister!.status = 'closed';
      activeRegister = null;
      _save();
      notifyListeners();
    }
  }

  void addCashMovement(String type, double amount, String description) {
    if (activeRegister == null) return;
    cashMovements.add(CashMovement(
      id: _generateId(),
      registerId: activeRegister!.id,
      type: type,
      amount: amount,
      description: description,
      date: DateTime.now(),
    ));
    _save();
    notifyListeners();
  }

  double currentCashInRegister() {
    if (activeRegister == null) return 0;
    final moves = cashMovements.where((m) => m.registerId == activeRegister!.id);
    double inCash = moves.where((m) => m.type == 'in').fold(0, (sum, m) => sum + m.amount);
    double outCash = moves.where((m) => m.type == 'out').fold(0, (sum, m) => sum + m.amount);
    return inCash - outCash;
  }

  // === Créditos ===
  void addCreditPayment(String saleId, double amount) {
    creditPayments.add(CreditPayment(
      id: _generateId(),
      saleId: saleId,
      amount: amount,
      date: DateTime.now(),
    ));

    if (activeRegister != null) {
      addCashMovement('in', amount, 'Abono a cuenta Sale #${saleId.substring(0, 5)}');
    }

    final saleIdx = sales.indexWhere((s) => s.id == saleId);
    if (saleIdx != -1) {
      final sale = sales[saleIdx];
      final totalPaid = sale.payment + creditPayments.where((cp) => cp.saleId == saleId).fold(0.0, (s, cp) => s + cp.amount);
      if (totalPaid >= sale.total) {
        sales[saleIdx] = Sale(
          id: sale.id, items: sale.items, total: sale.total, payment: sale.payment, change: sale.change,
          date: sale.date, status: 'paid', clientId: sale.clientId,
        );
      }
    }
    _save();
    notifyListeners();
  }

  // === Reset ===
  void resetAll() {
    currentTicket.clear();
    sales.clear();
    _save();
    notifyListeners();
  }

  // ==========================================
  // PRODUCCIÓN - SUPABASE
  // ==========================================
  Future<void> fetchProduction() async {
    isLoading = true;
    notifyListeners(); 

    try {
      final data = await _supabase
          .from('production_records')
          .select()
          .order('date', ascending: false);

      _production = [];
      for (var json in data) {
        try {
          _production.add(ProductionRecord.fromJson(json));
        } catch (e) {
          debugPrint('⚠️ Error leyendo producción ID ${json['id']}: $e');
        }
      }
    } catch (e) {
      debugPrint('Error al conectar producción Supabase: $e');
    } finally {
      isLoading = false;
      notifyListeners(); 
    }
  }

  Future<void> addProduction(ProductionRecord record, int garrafones) async {
    try {
      final response = await _supabase
          .from('production_records')
          .insert(record.toJson())
          .select()
          .single();

      final newRecord = ProductionRecord.fromJson(response);
      _production.insert(0, newRecord); 
      notifyListeners();
    } catch (e) {
      throw Exception('Error al guardar producción: $e');
    }
  }

  Future<void> updateProduction(String id, ProductionRecord record) async {
    try {
      await _supabase
          .from('production_records')
          .update(record.toJson())
          .eq('id', id);

      final index = _production.indexWhere((r) => r.id == id);
      if (index != -1) {
        _production[index] = ProductionRecord(
          id: id,
          date: record.date,
          liters: record.liters,
          chlorine: record.chlorine,
          filtersWashed: record.filtersWashed,
          operator: record.operator,
          garrafones: record.garrafones,
        );
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Error al actualizar producción: $e');
    }
  }

  Future<void> deleteProduction(String id) async {
    try {
      await _supabase.from('production_records').delete().eq('id', id);
      _production.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      throw Exception('Error al eliminar producción: $e');
    }
  }

  // ==========================================
  // RUTAS DE LOGÍSTICA - SUPABASE
  // ==========================================
  Future<void> fetchRoutes() async {
    isLoading = true;
    notifyListeners();
    try {
      final data = await _supabase
          .from('delivery_routes')
          .select()
          .order('created_at', ascending: false);
          
      _routes = [];
      for (var json in data) {
        try {
          _routes.add(DeliveryRoute.fromJson(json));
        } catch (e) {
          debugPrint('⚠️ Error leyendo ruta ID ${json['id']}: $e');
        }
      }
    } catch (e) {
      debugPrint('Error fetchRoutes Supabase: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRoute(DeliveryRoute route) async {
    try {
      final response = await _supabase
          .from('delivery_routes')
          .insert(route.toJson())
          .select()
          .single();
          
      _routes.insert(0, DeliveryRoute.fromJson(response));
      notifyListeners();
    } catch (e) {
      throw Exception('Error al agregar ruta: $e');
    }
  }

  Future<void> updateRoute(String id, DeliveryRoute route) async {
    try {
      await _supabase
          .from('delivery_routes')
          .update(route.toJson())
          .eq('id', id);
          
      final idx = _routes.indexWhere((r) => r.id == id);
      if (idx != -1) {
        _routes[idx] = DeliveryRoute(
          id: id, 
          name: route.name, 
          driver: route.driver,
          status: route.status, 
          completed: route.completed,
          total: route.total, 
          clientIds: route.clientIds,
        );
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Error al actualizar ruta: $e');
    }
  }

  Future<void> updateRouteStatus(String id, String status) async {
    try {
      final idx = _routes.indexWhere((r) => r.id == id);
      if (idx == -1) return;
      
      int newCompleted = _routes[idx].completed;
      if (status == 'completed') newCompleted = _routes[idx].total;

      await _supabase.from('delivery_routes').update({
        'status': status,
        'completed': newCompleted,
      }).eq('id', id);
      
      _routes[idx].status = status;
      _routes[idx].completed = newCompleted;
      notifyListeners();
    } catch (e) {
      throw Exception('Error al actualizar estado de ruta: $e');
    }
  }

  Future<void> advanceRoute(String id) async {
    try {
      final idx = _routes.indexWhere((r) => r.id == id);
      if (idx == -1) return;
      
      if (_routes[idx].completed < _routes[idx].total) {
        final newCompleted = _routes[idx].completed + 1;
        await _supabase.from('delivery_routes').update({'completed': newCompleted}).eq('id', id);
        _routes[idx].completed = newCompleted;
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Error al avanzar entrega: $e');
    }
  }

  Future<void> deleteRoute(String id) async {
    try {
      await _supabase.from('delivery_routes').delete().eq('id', id);
      _routes.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      throw Exception('Error al eliminar ruta: $e');
    }
  }
}