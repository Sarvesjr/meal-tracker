class LRUCache {
  final int capacity;
  List<String> items = [];
  List<String> actions = [];

  LRUCache(this.capacity);

  void refer(String item){
    if(items.contains(item)){
      items.remove(item);
      items.add(item);
      actions.add('Accessed $item (recently used, no eviction)');
      return;
    }
    if(items.length >= capacity){
      String removed = items.removeAt(0);
      actions.add('Evicted $removed (LRU: least recently used)');
    }
    items.add(item);
    actions.add('Added $item');
  }

  String getExplanation(){
    if(actions.isEmpty) return 'No operations yet';
    return actions.join(' → ');
  }
}
