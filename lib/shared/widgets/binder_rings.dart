import 'package:flutter/material.dart';

class BinderRings extends StatelessWidget {
  const BinderRings({super.key});

  @override
  Widget build(BuildContext context) => const Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: 26,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [_Ring(), _Ring()],
        ),
      );
}

class _Ring extends StatelessWidget {
  const _Ring();

  @override
  Widget build(BuildContext context) => Container(
        width: 14,
        height: 26,
        margin: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFE8E2D9), Colors.white, Color(0xFFDDD6CC)],
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
      );
}
