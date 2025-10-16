class FIFOCache {
  final int capacity;
  List<String> items = [];
  List<String> actions = [];

  FIFOCache(this.capacity);

  void refer(String item){
    if(items.contains(item)){
      actions.add('Accessed $item (already in cache)');
      return;
    }
    if(items.length >= capacity){
      String removed = items.removeAt(0);
      actions.add('Evicted $removed (FIFO: oldest removed)');
    }
    items.add(item);
    actions.add('Added $item');
  }

  String getExplanation(){
    if(actions.isEmpty) return 'No operations yet';
    return actions.join(' → ');
  }
}
