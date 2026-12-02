import 'dart:io' as io;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/models/day_event.dart';
import '../core/utils/date_utils.dart';

class ShareService {
  /// 把卡片 Widget 渲染为 PNG 并分享
  static Future<void> shareCard(
      GlobalKey key, DayEvent event) async {
    final file = await _render(key);
    if (file == null) return;
    await Share.shareXFiles(
      [XFile(file.path)],
      text: '${event.title} · 第${displayDays(event)}天\n—— DayMoment',
    );
  }

  /// 存图到相册：返回用户可读的结果文案（成功/失败均给出提示）
  static Future<String> saveToGallery(GlobalKey key) async {
    try {
      final file = await _render(key);
      if (file == null) return '保存失败：卡片未渲染完成';

      // API 29 及以下需要 WRITE_EXTERNAL_STORAGE 权限；API 30+ 使用 MediaStore 无需权限
      if (!await Gal.hasAccess()) {
        final granted = await Gal.requestAccess();
        if (!granted) return '保存失败：没有相册权限';
      }
      await Gal.putImage(file.path);
      return '已保存到相册';
    } on GalException catch (e) {
      return switch (e.type) {
        GalExceptionType.accessDenied => '保存失败：没有相册权限',
        GalExceptionType.notEnoughSpace => '保存失败：存储空间不足',
        _ => '保存失败，请重试',
      };
    } catch (_) {
      return '保存失败，请重试';
    }
  }

  static Future<io.File?> _render(GlobalKey key) async {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final boundary = ctx.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? bytes =
        await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return null;
    final dir = await getTemporaryDirectory();
    final file = io.File(
      '${dir.path}/daymoment_${DateTime.now().millisecondsSinceEpoch}.png');
    return file.writeAsBytes(bytes.buffer.asUint8List());
  }
}
