import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';
void main(){
 test('saved references checked without corpus reindexing',(){
  final old=Bible.books;
  Bible.books=[Book('sample','sample',true,[['a','b']])];
  expect(Bible.validReference(0,1,2),true);
  for(final r in [[-1,1,1],[40,1,1],[0,0,1],[0,2,1],[0,1,3]]){
   expect(Bible.validReference(r[0],r[1],r[2]),false);
  }
  expect(Bible.books.first.name,'sample');Bible.books=old;
 });
}
