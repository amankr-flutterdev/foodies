import 'package:flutter/foundation.dart';
class CartProvider extends ChangeNotifier {
  final List<Map<String,dynamic>> _items=[]; List<Map<String,dynamic>> get items=>List.unmodifiable(_items);
  int get subtotal=>_items.fold(0,(s,i)=>s+((i['price'] as num).toInt()*(i['quantity'] as int))); int get total=>subtotal;
  void add(Map<String,dynamic> item,{int quantity=1}){final name='${item['name']??'Food'}';final price=int.tryParse('${item['price']}'.replaceAll(RegExp(r'[^0-9.]'),''))??0;final i=_items.indexWhere((e)=>'${e['name']}'==name);if(i>=0)_items[i]['quantity']=(_items[i]['quantity'] as int)+quantity;else _items.add({'foodId':item['foodId']??item['id'],'name':name,'price':price,'quantity':quantity,'image':item['image']??''});notifyListeners();}
  void increase(int i){if(i>=0&&i<_items.length){_items[i]['quantity']=(_items[i]['quantity'] as int)+1;notifyListeners();}}
  void decrease(int i){if(i>=0&&i<_items.length&&(_items[i]['quantity'] as int)>1){_items[i]['quantity']=(_items[i]['quantity'] as int)-1;notifyListeners();}}
  void remove(int i){if(i>=0&&i<_items.length){_items.removeAt(i);notifyListeners();}}
  void clear(){_items.clear();notifyListeners();}
}
