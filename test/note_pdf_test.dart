import 'package:flutter_test/flutter_test.dart';

import 'package:kelime_kilidi/services/notes_store.dart';
import 'package:kelime_kilidi/ui/note_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('not PDF\'e çevrilir (yazı, liste, çizim)', (tester) async {
    final note = Note('t1', 0, [
      NoteBlock.text('Merhaba dünya, şğıüöç İ'),
      NoteBlock.todo()..items[0].text = 'Kelime tekrar et',
      NoteBlock.draw(
        strokes: [
          const NoteStroke(0xFF111111, 4, [10, 10, 1, 120, 90, 1, 200, 40, 1]),
        ],
        texts: [InkText(30, 200, 'çizim yazısı', 0xFF1D4ED8, 22)],
      ),
    ], heading: 'Deneme notu');
    final bytes = await tester.runAsync(() => buildNotePdf(note));
    expect(bytes, isNotNull);
    expect(String.fromCharCodes(bytes!.take(4)), '%PDF');
    expect(bytes.length, greaterThan(2000));
  });
}
