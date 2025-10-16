class OptimalCache {
  final int capacity;
  List<String> items = [];
  List<String> actions = [];

  OptimalCache(this.capacity);

  void refer(String item, List<String> futureSequence){
    if(items.contains(item)){
      actions.add('Accessed $item (in cache)');
      return;
    }
    if(items.length >= capacity){
      Map<String,int> nextUse = {};
      for(var i=0;i<items.length;i++){
        int index = futureSequence.indexOf(items[i]);
        nextUse[items[i]] = index==-1 ? 999999 : index;
      }
      String toRemove = nextUse.entries.reduce((a,b)=> a.value>b.value ? a:b).key;
      items.remove(toRemove);
      actions.add('Evicted $toRemove (Optimal: used farthest in future)');
    }
    items.add(item);
    actions.add('Added $item');
  }

  String getExplanation(){
    if(actions.isEmpty) return 'No operations yet';
    return actions.join(' → ');
  }
}
