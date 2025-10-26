import 'package:flutter/material.dart';

class _NavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          cursor: SystemMouseCursors.click,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ✅ Icon dengan hover effect dan shadow
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isSelected
                        ? const Color(0xFF00897B).withOpacity(0.1)
                        : _isHovered
                            ? const Color(0xFF00897B).withOpacity(0.05)
                            : Colors.transparent,
                    boxShadow: (widget.isSelected || _isHovered)
                        ? [
                            BoxShadow(
                              color: const Color(0xFF00897B).withOpacity(
                                widget.isSelected ? 0.3 : 0.15,
                              ),
                              blurRadius: widget.isSelected ? 8 : 4,
                              spreadRadius: widget.isSelected ? 1 : 0.5,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.isSelected
                        ? const Color(0xFF00897B)
                        : _isHovered
                            ? const Color(0xFF00897B).withOpacity(0.7)
                            : Colors.grey,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.isSelected
                        ? const Color(0xFF00897B)
                        : _isHovered
                            ? const Color(0xFF00897B).withOpacity(0.7)
                            : Colors.grey,
                    fontSize: 12,
                    fontWeight:
                        widget.isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
