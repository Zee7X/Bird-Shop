import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

class OrderService {
  final _client = Supabase.instance.client;

  Future<String> createOrder(OrderModel order) async {
    try {
      // Validasi stok sebelum membuat order
      await _validateStock(order.items);

      final res = await _client
          .from('orders')
          .insert(order.toMap())
          .select('id')
          .single();
      return res['id'] as String;
    } catch (e) {
      rethrow;
    }
  }

  // Validasi stok sebelum checkout
  Future<void> _validateStock(List<OrderItem> items) async {
    for (final item in items) {
      final productData = await _client
          .from('products')
          .select('stock, name')
          .eq('id', item.productId)
          .single();

      final availableStock = productData['stock'] as int;
      final productName = productData['name'] as String;

      if (availableStock < item.quantity) {
        throw Exception(
            'Stok $productName tidak mencukupi. Stok tersedia: $availableStock, diminta: ${item.quantity}');
      }
    }
  }

  Stream<List<OrderModel>> watchUserOrders(String userId) {
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(OrderModel.fromMap).toList());
  }

  Stream<List<OrderModel>> watchAllOrders() {
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(OrderModel.fromMap).toList());
  }

  Future<void> updateStatus(String orderId, String status,
      {String? trackingNumber, bool byUser = false}) async {
    try {
      final data = {'status': status};
      if (trackingNumber != null) data['tracking_number'] = trackingNumber;

      // Ambil order data untuk mendapatkan status lama dan items
      final order = await _client
          .from('orders')
          .select('user_id, items, status')
          .eq('id', orderId)
          .single();
      final userId = order['user_id'];
      final oldStatus = order['status'];
      final itemsData = order['items'] as List<dynamic>;
      final items = itemsData
          .map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
          .toList();
      final productNames = items.map((e) => e.name).join(', ');

      // Update status order
      await _client.from('orders').update(data).eq('id', orderId);

      // STOCK MANAGEMENT
      // Kurangi stok saat order di-confirm
      if (status == 'confirmed' && oldStatus != 'confirmed') {
        await _reduceStock(items);
      }
      // Kembalikan stok saat order di-reject atau di-cancel
      else if ((status == 'rejected' || status == 'cancelled') &&
          oldStatus == 'confirmed') {
        await _restoreStock(items);
      }

      if (!byUser) {
        // Kirim notifikasi otomatis berdasarkan status baru
        String title = 'Pembaruan Pesanan';
        String message =
            'Status pesanan Anda ($productNames) telah berubah menjadi $status.';

        if (status == 'confirmed') {
          message =
              'Pesanan Anda ($productNames) telah dikonfirmasi dan sedang diproses!';
        } else if (status == 'shipped') {
          message =
              'Pesanan Anda ($productNames) sudah dikirim! Cek nomor resi di detail pesanan.';
        } else if (status == 'rejected') {
          message = 'Mohon maaf, pesanan Anda ($productNames) dibatalkan.';
        } else if (status == 'pending_verification') {
          message =
              'Bukti pembayaran Anda ($productNames) sedang diverifikasi oleh admin.';
        }

        await _client.from('notifications').insert({
          'user_id': userId,
          'title': title,
          'message': message,
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  // Kurangi stok produk
  Future<void> _reduceStock(List<OrderItem> items) async {
    for (final item in items) {
      try {
        // Ambil produk saat ini
        final productData = await _client
            .from('products')
            .select('stock')
            .eq('id', item.productId)
            .single();

        final currentStock = productData['stock'] as int;
        final newStock = currentStock - item.quantity;

        // Pastikan stok tidak negatif
        if (newStock < 0) {
          throw Exception('Stok ${item.name} tidak mencukupi');
        }

        // Update stok
        await _client
            .from('products')
            .update({'stock': newStock}).eq('id', item.productId);
      } catch (e) {
        rethrow;
      }
    }
  }

  // Kembalikan stok produk
  Future<void> _restoreStock(List<OrderItem> items) async {
    for (final item in items) {
      try {
        // Ambil produk saat ini
        final productData = await _client
            .from('products')
            .select('stock')
            .eq('id', item.productId)
            .single();

        final currentStock = productData['stock'] as int;
        final newStock = currentStock + item.quantity;

        // Update stok
        await _client
            .from('products')
            .update({'stock': newStock}).eq('id', item.productId);
      } catch (e) {
        // Jangan throw error jika gagal restore stock, log saja
        // ignore: avoid_print
        print('Warning: Failed to restore stock for ${item.name}: $e');
      }
    }
  }

  Future<void> uploadPaymentProof(String orderId, String filePath) async {
    try {
      final Uint8List bytes = kIsWeb
          ? (await XFile(filePath).readAsBytes())
          : (await File(filePath).readAsBytes());
      final fileName = '$orderId.jpg';

      await _client.storage.from('payment-proofs').uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      final url = _client.storage.from('payment-proofs').getPublicUrl(fileName);

      await _client.from('orders').update({
        'payment_proof_url': url,
        'status': 'pending_verification',
      }).eq('id', orderId);
    } catch (e) {
      rethrow;
    }
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final res =
          await _client.from('orders').select().eq('id', orderId).single();
      return OrderModel.fromMap(res);
    } catch (e) {
      return null;
    }
  }
}
