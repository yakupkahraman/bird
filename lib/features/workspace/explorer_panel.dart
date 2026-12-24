import 'package:bird/features/sky/sky_provider.dart';
import 'package:bird/features/editor/tab_opener.dart';
import 'package:bird/features/workspace/file_tree_item.dart';
import 'package:bird/features/workspace/workspace_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart' as p;

class ExplorerPanel extends StatelessWidget {
  const ExplorerPanel({super.key});

  @override
  Widget build(BuildContext context) {
    // Through the port, not the editor itself: the explorer has no business
    // knowing what a buffer is, only that a path can be opened as a tab.
    final openTab = context.read<TabOpener>();
    // Sky's focus, not the editor's selection: letting go of a node in Sky
    // keeps its tab selected, and the explorer must not say otherwise.
    final selected = context.select<SkyProvider, String?>((sky) => sky.focused);

    return Consumer<WorkspaceProvider>(
      builder: (context, workspace, child) {
        if (workspace.rootPath == null) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: Center(
              child: Text(
                'No folder opened',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.5),
                ),
              ),
            ),
          );
        }

        final folderName = explorerFolderName(workspace.rootPath!);

        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  folderName.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Theme.of(context).colorScheme.primary.withAlpha(180),
                  ),
                ),
              ),
              Expanded(
                // Only the rows on screen are built. The tree used to be a
                // Column of recursive widgets, which built every row in the
                // whole expanded tree — and read the disk for each folder —
                // on every rebuild.
                child: Builder(
                  builder: (context) {
                    final rows = workspace.visibleRows;
                    // Ink paints on the nearest Material, which sits under
                    // this panel's background, hiding every row's hover.
                    return Material(
                      type: MaterialType.transparency,
                      child: ListView.builder(
                        itemCount: rows.length,
                        itemExtent: FileTreeItem.height,
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          return FileTreeItem(
                            row: row,
                            isSelected: row.path == selected,
                            onTap: () => row.isDirectory
                                ? workspace.toggleExpanded(row.path)
                                : openTab(row.path),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The folder name shown at the top of the explorer for [rootPath].
///
/// Uses the platform path rules (via `package:path`) so a Windows path
/// such as `C:\Users\me\project` shows `project`, not the whole path.
/// Falls back to [rootPath] itself when it has no final component,
/// e.g. a filesystem root. [context] exists so tests can pin the
/// Windows rules on any host.
String explorerFolderName(String rootPath, {p.Context? context}) {
  final name = (context ?? p.context).basename(rootPath);
  return name.isEmpty ? rootPath : name;
}
