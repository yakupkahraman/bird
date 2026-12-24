import 'package:bird/features/workspace/explorer_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('explorerFolderName', () {
    test('shows only the folder name for a Windows path', () {
      expect(
        explorerFolderName(
          r'C:\Users\me\project',
          context: p.windows,
        ),
        'project',
      );
    });

    test('ignores a trailing separator on Windows', () {
      expect(
        explorerFolderName(
          r'C:\Users\me\project\',
          context: p.windows,
        ),
        'project',
      );
    });

    test('shows only the folder name for a POSIX path', () {
      expect(
        explorerFolderName('/home/me/project', context: p.posix),
        'project',
      );
    });

    test('falls back to the root path when there is no folder name', () {
      expect(explorerFolderName(r'C:\', context: p.windows), r'C:\');
      expect(explorerFolderName('/', context: p.posix), '/');
    });
  });
}
