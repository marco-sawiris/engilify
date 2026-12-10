import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import 'tokens.dart';
import 'widgets.dart';

/// الحالة الفارغة الموحّدة: كارت زجاجي في النص، أيقونة في دايرة سماوية خفيفة،
/// عنوان، سطر توضيحي، وزر اختياري. تُستخدم في البحث والمفضلة والآيات الملونة
/// والخطط وأي شاشة ليست فيها بيانات بعد.
class NxEmptyState extends StatelessWidget {
  const NxEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Nx.rCardBig),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 32, sigmaY: 32),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Nx.rCardBig),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.13),
                Nx.cyan.withValues(alpha: 0.05),
                Nx.navy.withValues(alpha: 0.20),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.34), width: 0.9),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF02091A).withValues(alpha: 0.24),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Nx.cyan.withValues(alpha: 0.12),
                    border: Border.all(color: Nx.cyan.withValues(alpha: 0.34), width: 0.9),
                  ),
                  child: Icon(icon, size: 27, color: Nx.cyan),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    height: 1.4,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.none,
                    color: Nx.ink,
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      height: 1.7,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.none,
                      color: Nx.ink.withValues(alpha: 0.78),
                    ),
                  ),
                ],
                if (actionLabel != null) ...[
                  const SizedBox(height: 18),
                  NxGlassButton(label: actionLabel!, icon: Icons.arrow_forward, onTap: onAction),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
