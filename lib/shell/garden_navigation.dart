part of '../main.dart';

/// Barra de navegação inferior customizada com entalhe (notch) para o botão flutuante.
class _GardenNavigation extends StatelessWidget {
  const _GardenNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = [
      // NOMES DA BARRA INFERIOR
      (Icons.home_rounded, 'Início'),
      (Icons.local_florist_outlined, 'Plantas'),
      (Icons.menu_book_outlined, 'Guia'),
      (Icons.person_outline_rounded, 'Perfil'),
    ];
    return BottomAppBar(
      height: 76,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      padding: const EdgeInsets.fromLTRB(14, 7, 14, 5),
      child: Row(
        children: [
          _NavItem(
            icon: items[0].$1,
            label: items[0].$2,
            active: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          _NavItem(
            icon: items[1].$1,
            label: items[1].$2,
            active: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),

          // Espaço reservado para o FAB central
          const SizedBox(width: 62),
          _NavItem(
            icon: items[2].$1,
            label: items[2].$2,
            active: selectedIndex == 2,
            onTap: () => onSelected(2),
          ),
          _NavItem(
            icon: items[3].$1,
            label: items[3].$2,
            active: selectedIndex == 3,
            onTap: () => onSelected(3),
          ),
        ],
      ),
    );
  }
}

/// Item individual da barra de navegação inferior.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: active ? _sage : const Color(0xFF9BA49D),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: active ? _sage : const Color(0xFF9BA49D),
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// PÁGINA INICIAL (HOME): Exibe saudações, banner de status, resumo do cultivo e tarefas do dia.
