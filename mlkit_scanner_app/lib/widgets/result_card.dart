import 'package:flutter/material.dart';

/// Widget pour afficher une carte de résultat
class ResultCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? backgroundColor;
  final List<Widget>? actions;
  final VoidCallback? onTap;
  final Widget? child;

  const ResultCard({
    Key? key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.backgroundColor,
    this.actions,
    this.onTap,
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec icône et titre
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: backgroundColor ?? Theme.of(context).primaryColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: backgroundColor ?? Theme.of(context).primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (actions != null && actions!.isNotEmpty)
                    PopupMenuButton<int>(
                      onSelected: (index) {
                        // Actions seront traitées dans le parent
                      },
                      itemBuilder: (BuildContext context) {
                        return List.generate(
                          actions!.length,
                          (index) => PopupMenuItem<int>(
                            value: index,
                            child: actions![index],
                          ),
                        );
                      },
                    ),
                ],
              ),
              
              // Contenu optionnel
              if (child != null) ...[
                const SizedBox(height: 16),
                child!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget pour afficher un champ de résultat avec clé-valeur
class ResultField extends StatelessWidget {
  final String label;
  final String value;
  final bool canCopy;

  const ResultField({
    Key? key,
    required this.label,
    required this.value,
    this.canCopy = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: canCopy
                ? () {
                    // Copier le texte
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copié')),
                    );
                  }
                : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: Theme.of(context).primaryColor.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (canCopy) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.copy,
                      size: 16,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget pour afficher les actions de résultat
class ResultActions extends StatelessWidget {
  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final VoidCallback? onOpen;

  const ResultActions({
    Key? key,
    this.onCopy,
    this.onShare,
    this.onSave,
    this.onOpen,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (onCopy != null)
          _buildActionButton(
            context,
            Icons.copy,
            'Copier',
            onCopy!,
          ),
        if (onShare != null)
          _buildActionButton(
            context,
            Icons.share,
            'Partager',
            onShare!,
          ),
        if (onSave != null)
          _buildActionButton(
            context,
            Icons.save,
            'Enregistrer',
            onSave!,
          ),
        if (onOpen != null)
          _buildActionButton(
            context,
            Icons.open_in_new,
            'Ouvrir',
            onOpen!,
          ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
