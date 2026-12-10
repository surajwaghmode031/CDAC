# Day 15 – Core Java

## Topics Covered

## 1. Map Overview

`Map<K, V>` stores data as **key–value pairs**. Each pair is called an **entry** (`Map.Entry<K, V>`). It is part of the Collection Framework, but `Map` is **not** a child of `Collection`. It has its own hierarchy.

```
Map<K,V>
  |
  +-- HashMap<K,V> ------- LinkedHashMap<K,V>
  |
  +-- SortedMap<K,V>
  |        |
  |   NavigableMap<K,V>
  |        |
  |     TreeMap<K,V>
  |
  +-- Hashtable<K,V>   (legacy, synchronized)
```

- `K` is the key type and `V` is the value type.
- Keys are **unique**. Values can be duplicated.
- One key maps to one value.
- If a duplicate key is inserted, the old value is **replaced**.
- In `HashMap`, the key's `hashCode()` decides where the entry is stored.
- Used for fast searching using keys. Examples: employee id → employee, roll no → student, country code → country, config key → value.

### a. Important Methods of Map

| Method | Description | If it fails |
|---|---|---|
| `V put(K key, V value)` | Adds or replaces. Returns the old value, or `null` if the key was new | `NullPointerException` where nulls are not allowed |
| `void putAll(Map m)` | Copies all mappings from another map | `NullPointerException` if `m` is null |
| `V get(Object key)` | Returns the value, or `null` if the key is absent | Never throws |
| `V getOrDefault(Object key, V def)` | Returns the value, or `def` if the key is absent | Never throws |
| `V putIfAbsent(K key, V value)` | Adds only if the key is absent (or mapped to `null`) | Returns the current value |
| `V remove(Object key)` | Removes the mapping and returns the old value | Returns `null` |
| `boolean containsKey(Object key)` | Checks for a key | `false` |
| `boolean containsValue(Object value)` | Checks for a value | `false` |
| `Set<K> keySet()` | Set view of the keys | Never fails |
| `Collection<V> values()` | Collection view of the values | Never fails |
| `Set<Map.Entry<K,V>> entrySet()` | Set view of the key–value pairs | Never fails |
| `int size()`, `boolean isEmpty()`, `void clear()` | Size, emptiness check, remove all | Never fail |

Views (`keySet()`, `values()`, `entrySet()`) are backed by the map. Removing from a view removes from the map.

**Example:**

```java
Map<Integer, String> map = new HashMap<>();
System.out.println(map.put(101, "Suraj"));
System.out.println(map.put(102, "Rahul"));
System.out.println(map.put(103, "Suraj"));       // duplicate value is allowed
System.out.println(map.put(101, "Amit"));        // duplicate key: old value replaced and returned
System.out.println(map);
System.out.println(map.get(102) + " " + map.get(999) + " " + map.getOrDefault(999, "NA"));
System.out.println(map.putIfAbsent(102, "X") + " " + map.putIfAbsent(104, "Neha"));
System.out.println(map.containsKey(101) + " " + map.containsValue("Rahul"));
System.out.println(map.remove(102) + " " + map.size());
for (Map.Entry<Integer, String> e : map.entrySet())
    System.out.println(e.getKey() + "=" + e.getValue());
System.out.println(map.keySet() + " " + map.values());
```

**Output:**

```
null
null
null
Suraj
{101=Amit, 102=Rahul, 103=Suraj}
Rahul null NA
Rahul null
true true
Rahul 3
101=Amit
103=Suraj
104=Neha
[101, 103, 104] [Amit, Suraj, Neha]
```

### b. How a HashMap Stores a Key–Value Pair

- Each pair is stored in one **Node** object: `hash`, `key`, `value` and `next`.
- The bucket array stores references to these nodes.
- The key and value objects are separate objects on the heap. The node holds references to them.
- If two keys land in the same bucket (collision), the nodes are linked using `next`.

```
map (stack) --> HashMap object (heap): table, size, threshold, loadFactor
                  table --> [0] null
                            [1] --> Node(hash, 101, "Suraj", next=null)
                            [2] --> Node(hash, 102, "Rahul", next=null)
                            [3] null
```

The hashing, collision and rehashing rules from Day 14 apply to `HashMap` keys, with the key playing the role of the `HashSet` element.

### c. Method Comparison: List, Set and Map

| Purpose | List | Set | Map |
|---|---|---|---|
| Add | `add(e)` | `add(e)` | `put(k, v)` |
| Add if absent | – | – | `putIfAbsent(k, v)` |
| Retrieve | `get(index)` | – | `get(key)` |
| Remove | `remove(index)` or `remove(obj)` | `remove(obj)` | `remove(key)` |
| Check existence | `contains(obj)` | `contains(obj)` | `containsKey(k)`, `containsValue(v)` |
| Update | `set(index, e)` | – | `put(k, v)` or `replace(k, v)` |
| Traverse | `iterator()`, `listIterator()`, for-each | `iterator()`, for-each | `entrySet()`, `keySet()`, `values()` |
| Convert to array | `toArray()` | `toArray()` | – |

Memory trick: List → `add, get, set`. Set → `add, contains`. Map → `put, get, containsKey`.

### d. When to Use List, Set and Map

| Use | When |
|---|---|
| List | Ordered data, duplicates allowed, access by index |
| Set | Unique elements, fast search |
| Map | Data as key–value pairs, keys unique, values may repeat |

## 2. Limitations of Map (and Their Solutions)

| # | Limitation | Solution |
|---|---|---|
| 1 | `Map` does not extend `Collection`, so you cannot attach an `Iterator` or for-each directly to a map | Use a collection view: `keySet()`, `values()` or `entrySet()` |
| 2 | Searching, sorting and removing by **value** are not supported directly (a map is organised by key) | Convert the view to a collection and process it (see below) |
| 3 | Keys must be unique. A duplicate key silently **replaces** the old value | Check first with `containsKey()` or `putIfAbsent()`. Use `merge()` to combine. For several values per key, use `Map<K, List<V>>` |
| 4 | Null handling differs: `HashMap` and `LinkedHashMap` allow one null key, `TreeMap` allows none | Avoid null keys. Use a sentinel key or `Optional` |
| 5 | Not thread-safe (`HashMap`) | `Collections.synchronizedMap()` or `ConcurrentHashMap` |
| 6 | `HashMap` has no order | `LinkedHashMap` (insertion order) or `TreeMap` (sorted by key) |
| 7 | Modifying a map during iteration throws `ConcurrentModificationException` | Use `Iterator.remove()` on the view, or `removeIf()` |
| 8 | A custom key class without `equals()` and `hashCode()` breaks lookups | Override both (the Day 14 contract) |

### a. Traversing a Map

```java
for (Map.Entry<Integer, String> e : map.entrySet())      // key and value together (best)
    System.out.println(e.getKey() + " " + e.getValue());
for (Integer k : map.keySet()) { }                       // keys only
for (String v : map.values()) { }                        // values only
map.forEach((k, v) -> System.out.println(k + " " + v));  // Java 8+
```

### b. Removing by Key Criteria or Value Criteria

```java
// Removing inside a for-each over keySet(): ConcurrentModificationException
try {
    for (Integer k : map.keySet())
        if (k == 101) map.remove(k);
} catch (ConcurrentModificationException e) {
    System.out.println("CME");
}

// Safe 1: Iterator on entrySet()
Map<Integer, String> m = new HashMap<>(Map.of(1, "A", 2, "B", 3, "A", 4, "C"));
Iterator<Map.Entry<Integer, String>> it = m.entrySet().iterator();
while (it.hasNext())
    if (it.next().getValue().equals("A"))               // remove by value
        it.remove();
System.out.println(new TreeMap<>(m));

// Safe 2: removeIf() on a view (Java 8+)
m.entrySet().removeIf(e -> e.getKey() > 3);              // remove by key
System.out.println(m);
```

```
CME
{2=B, 4=C}
{2=B}
```

### c. Sorting a Map

| Need | Solution |
|---|---|
| Sort by **key** | `new TreeMap<>(map)` (natural order), or `new TreeMap<>(comparator)` |
| Sort by **value** | Copy `entrySet()` into a `List` and sort it with `Map.Entry.comparingByValue()` |
| Sorted result that is still a map | Put the sorted entries into a `LinkedHashMap` |

```java
Map<String, Integer> marks = new HashMap<>();
marks.put("Ravi", 70); marks.put("Amit", 90); marks.put("Neha", 80);

List<Map.Entry<String, Integer>> list = new ArrayList<>(marks.entrySet());
list.sort(Map.Entry.comparingByValue());                                       // ascending by value
System.out.println(list);
list.sort(Map.Entry.<String, Integer>comparingByValue().reversed());           // descending by value
System.out.println(list);
System.out.println(new TreeMap<>(marks));                                      // sorted by key

Map<String, Integer> sortedByValue = new LinkedHashMap<>();
for (Map.Entry<String, Integer> e : list) sortedByValue.put(e.getKey(), e.getValue());
System.out.println(sortedByValue);
```

```
[Ravi=70, Neha=80, Amit=90]
[Amit=90, Neha=80, Ravi=70]
{Amit=90, Neha=80, Ravi=70}
{Amit=90, Neha=80, Ravi=70}
```

### d. Duplicate Keys: `merge()` for Counting

```java
Map<String, Integer> freq = new TreeMap<>();
for (String w : "to be or not to be".split(" "))
    freq.merge(w, 1, Integer::sum);          // adds 1, or sums with the existing count
System.out.println(freq);
```

```
{be=2, not=1, or=1, to=2}
```

## 3. HashMap, LinkedHashMap and TreeMap

### a. Comparison

| Feature | HashMap | LinkedHashMap | TreeMap |
|---|---|---|---|
| Data structure | Hash table | Hash table + doubly linked list | Red-Black tree |
| Order | None (random) | Insertion order (or access order) | Sorted by key (ascending) |
| Sorting | No | No | Yes (natural or `Comparator`) |
| Duplicate keys | No | No | No |
| Null key | One | One | **None** (`NullPointerException`) |
| Null values | Many | Many | Many |
| `put`, `get`, `remove`, `containsKey` | O(1) average | O(1) average (slightly slower) | O(log n) |
| Memory | Less | More (before and after links) | More (tree nodes) |
| Implements | `Map` | `Map` (extends `HashMap`) | `NavigableMap`, `SortedMap` |
| Thread-safe | No | No | No |
| Best use | Fastest, order not needed | Remember insertion order | Sorted by key |

Memory trick: HashMap → Hash → Fast. LinkedHashMap → Linked + Hash → Insertion order. TreeMap → Tree → Sorted order.

```java
Map<Integer, String> hm = new HashMap<>(), lhm = new LinkedHashMap<>(), tm = new TreeMap<>();
for (Map<Integer, String> x : List.of(hm, lhm, tm)) {
    x.put(3, "Three"); x.put(1, "One"); x.put(2, "Two");
}
System.out.println(hm + " " + lhm + " " + tm);
```

```
{1=One, 2=Two, 3=Three} {3=Three, 1=One, 2=Two} {1=One, 2=Two, 3=Three}
```

The `HashMap` order is not guaranteed and can differ for other keys or another JVM. Small `Integer` keys just happen to appear in order.

### b. HashMap

- Implements `Map`. Stores key–value pairs in a hash table.
- Allows **one null key** and multiple null values. Duplicate keys replace the old value.
- Not synchronized. No insertion order.
- Initial capacity **16**, load factor **0.75**, threshold = 16 × 0.75 = 12. The capacity doubles (rehash) when the size exceeds the threshold. The capacity is always a power of 2.
- Bucket index uses `(n - 1) & hash`.
- Collisions form a linked list. In Java 8+, a long chain (8 or more nodes, with capacity at least 64) becomes a Red-Black tree.

| Constructor | Description |
|---|---|
| `HashMap()` | Empty map, capacity 16, load factor 0.75 |
| `HashMap(int initialCapacity)` | Empty map with the given capacity |
| `HashMap(int initialCapacity, float loadFactor)` | Empty map with the given capacity and load factor |
| `HashMap(Map<? extends K, ? extends V> m)` | Map with the mappings of another map |

```java
HashMap<Integer, String> hm = new HashMap<>();
hm.put(null, "N1");
hm.put(null, "N2");                       // replaces N1: only one null key
System.out.println(hm.get(null) + " " + hm.size());
```

For a custom key class, override `equals()` and `hashCode()` (Day 14). Prefer immutable keys such as `String`, `Integer` and `Long`.

### c. LinkedHashMap

- Extends `HashMap`. Adds a doubly linked list through the entries.
- Iteration follows **insertion order**. Re-putting an existing key does not change its position.
- With `accessOrder = true`, the order is by access (least recently accessed first). This is the basis of an **LRU cache**.

| Constructor | Description |
|---|---|
| `LinkedHashMap()` | Empty map, insertion order |
| `LinkedHashMap(int initialCapacity)` | With the given capacity |
| `LinkedHashMap(int initialCapacity, float loadFactor)` | With capacity and load factor |
| `LinkedHashMap(int initialCapacity, float loadFactor, boolean accessOrder)` | `accessOrder` true means access order |
| `LinkedHashMap(Map m)` | From another map |

```java
class LRU<K, V> extends LinkedHashMap<K, V> {
    private final int cap;
    LRU(int cap) { super(16, 0.75f, true); this.cap = cap; }

    @Override
    protected boolean removeEldestEntry(Map.Entry<K, V> e) {
        return size() > cap;                          // drop the least recently used entry
    }
}
```

```java
LRU<Integer, String> lru = new LRU<>(2);
lru.put(1, "a"); lru.put(2, "b");
lru.get(1);                                           // key 1 is now the most recently used
lru.put(3, "c");                                      // key 2 is removed
System.out.println(lru);
```

```
{1=a, 3=c}
```

### d. TreeMap

- Implements `NavigableMap` (a sub-interface of `SortedMap`). Backed by a Red-Black tree.
- Keys are kept **sorted** (natural order, or a `Comparator`).
- **No null key** (`NullPointerException` with natural ordering). Multiple null values are allowed.
- Key class must be `Comparable`, or a `Comparator` must be given. Otherwise `ClassCastException`.
- Keys are compared with `compareTo()` or `compare()`. It does not use `equals()` and `hashCode()`.
- `put`, `get`, `remove` and `containsKey` take O(log n).

| Constructor | Description |
|---|---|
| `TreeMap()` | Empty map, natural ordering |
| `TreeMap(Comparator<? super K> c)` | Empty map, custom ordering |
| `TreeMap(Map<? extends K, ? extends V> m)` | Map with the mappings of another map |
| `TreeMap(SortedMap<K, ? extends V> m)` | Same mappings and ordering as the sorted map |

| Method | Description |
|---|---|
| `firstKey()`, `lastKey()` | Lowest and highest key |
| `firstEntry()`, `lastEntry()` | Lowest and highest entry |
| `lowerKey(k)`, `higherKey(k)` | Greatest key < k, smallest key > k |
| `floorKey(k)`, `ceilingKey(k)` | Greatest key ≤ k, smallest key ≥ k |
| `headMap(to)` | Entries with keys less than `to` |
| `tailMap(from)` | Entries with keys from `from` onwards |
| `subMap(from, to)` | Keys from `from` (inclusive) to `to` (exclusive) |
| `descendingMap()` | Reverse-order view |

```java
try { tm.put(null, "N"); } catch (NullPointerException e) { System.out.println("TreeMap NPE"); }
tm.put(4, null);                                          // null value is allowed
TreeMap<Integer, String> t = new TreeMap<>(Comparator.reverseOrder());
t.putAll(tm);
System.out.println(tm);
System.out.println(t);

TreeMap<Integer, String> n = new TreeMap<>(tm);
System.out.println(n.firstKey() + " " + n.lastKey() + " " + n.floorKey(10) + " " + n.ceilingKey(0)
                   + " " + n.lowerKey(2) + " " + n.higherKey(2));
System.out.println(n.headMap(3) + " " + n.tailMap(3) + " " + n.subMap(1, 3) + " " + n.firstEntry());
```

```
TreeMap NPE
{1=One, 2=Two, 3=Three, 4=null}
{4=null, 3=Three, 2=Two, 1=One}
1 4 4 1 1 3
{1=One, 2=Two} {3=Three, 4=null} {1=One, 2=Two} 1=One
```

A `TreeMap` with a custom comparator that handles `null` can accept a null key, but this is rarely done.

### e. Related Map Classes

| Class | Purpose |
|---|---|
| `Hashtable` | Legacy, synchronized, no null key or value |
| `ConcurrentHashMap` | Thread-safe and highly concurrent |
| `EnumMap` | Keys are enum constants |
| `Collections.synchronizedMap(map)` | Synchronized wrapper |
| `Map.of(...)` (Java 9+) | Immutable map |

## 4. Why HashMap Is Used Most

1. **Fastest for the common job.** `put()`, `get()`, `remove()` and `containsKey()` run in O(1) on average. `TreeMap` needs O(log n).
2. **No ordering cost.** `LinkedHashMap` pays for extra links and `TreeMap` for keeping sorted order. `HashMap` pays for neither, so it uses the least memory.
3. **Most real problems are lookups by key.** Most code asks "give me the value for this key": id → employee, username → user, word → count, cache and config lookups.
4. **Simple and general purpose.** It has no special requirements. Keys do not need to be `Comparable`, only to have a correct `equals()` and `hashCode()`.
5. **Handles nulls.** One null key and many null values are allowed.
6. **Well-tuned internals.** Rehashing keeps access fast as the map grows. In Java 8+, long collision chains become trees, so the worst case is O(log n).
7. **Many frameworks build on it.** `HashSet` uses a `HashMap` internally, and `LinkedHashMap` extends it.

**Choosing:**

| Requirement | Use |
|---|---|
| Fastest, order not important | `HashMap` |
| Keep insertion order, or an LRU cache | `LinkedHashMap` |
| Sorted by key, or range queries | `TreeMap` |
| Multi-threaded | `ConcurrentHashMap` |

**Cautions:** the order is not guaranteed. It is not thread-safe. Keys must follow the `equals()`/`hashCode()` contract and should not be changed after insertion. Set a proper initial capacity for large maps to avoid rehashing (for example `new HashMap<>(1000)`).

## 5. Advanced Generics

### a. Why Were Generics Needed (Recap)

Without generics, a collection stores `Object`. Any type can be added, so the compiler cannot protect you.

```java
List raw = new ArrayList();                 // no generics
raw.add("Suraj");
raw.add(123);
String s = (String) raw.get(1);             // compiles, fails at run time: ClassCastException
```

| Without generics | With generics |
|---|---|
| Any object can be stored | Only the given type can be stored |
| Manual type casting needed | No casting needed |
| Errors appear at run time (`ClassCastException`) | Errors appear at compile time |

Generics (Java 5) provide type safety, remove casting and move errors to compile time. They are widely used in the Collection Framework.

```java
class Box<T> {                              // T is a placeholder for a type
    private T o;
    Box(T o) { this.o = o; }
    T getO() { return o; }
}

Box<Integer> b1 = new Box<>(10);            // <> is the diamond operator
Box<String>  b2 = new Box<>("suraj");
int i = b1.getO();                          // no casting
String s = b2.getO();
```

`Box<Integer>` cannot hold a `String`. The compiler rejects it.

### b. Generic Method

A **generic method** has its **own type parameter**. It can be written in a **non-generic class**.

```java
public static <T> List<T> asList(T... a)
```

| Part | Meaning |
|---|---|
| `public static` | Method modifiers |
| `<T>` | **Type declaration**: tells the compiler this method works on type `T` |
| `List<T>` | Return type |
| `asList` | Method name |
| `T... a` | Var-args parameter |

- `Arrays.asList(...)` is defined in the `Arrays` class and returns a **fixed-size** list.
- `add()` and `remove()` are not allowed (`UnsupportedOperationException`), but `set()` is allowed.
- `Arrays.asList(10, 20, 30, 40)` receives `int` values. The compiler autoboxes `int` to `Integer`, giving `List<Integer>`.
- The type `T` is usually **inferred** from the arguments. It can also be given explicitly: `Collections.<String>emptyList()`.

```java
List<Integer> ints = Arrays.asList(10, 20, 30, 40);
ints.set(0, 99);
System.out.println(ints);
try { ints.add(50); }    catch (UnsupportedOperationException e) { System.out.println("UOE add"); }
try { ints.remove(0); }  catch (UnsupportedOperationException e) { System.out.println("UOE remove"); }
```

```
[99, 20, 30, 40]
UOE add
UOE remove
```

**Generic method in a non-generic class:**

```java
public class GenericUtils {                                  // class is not generic

    public static <T> void printList2(List<T> list) {        // generic method
        for (T e : list) System.out.print(e + " ");
        System.out.println();
    }

    public static <T> T firstElement(List<T> list) {         // T is needed in the return type
        return list.get(0);
    }

    public static <T extends Comparable<T>> T max(T a, T b) {   // bounded type parameter
        return a.compareTo(b) >= 0 ? a : b;
    }
}
```

```java
GenericUtils.printList2(List.of(1, 2));
System.out.println(GenericUtils.firstElement(List.of("x", "y")) + " " + GenericUtils.max(3, 7) + " " + GenericUtils.max("pen", "apple"));
```

```
1 2 
x 7 pen
```

**When to use a generic method (`<T>`):** when you need to know or use the type inside the method, or the same type appears in the parameters and the return type. Example: return the first element of a list.

### c. Unbounded and Bounded Generics

| Kind | Syntax | Meaning |
|---|---|---|
| Unbounded | `<T>` | `T` can be any reference type |
| Bounded | `<T extends Type>` | `T` must be `Type` or its subclass, so `Type`'s methods can be used |
| Multiple bounds | `<T extends A & B>` | `T` must satisfy all bounds (a class first, then interfaces) |

In a bound, `extends` is used for both classes and interfaces. Primitives (`int`) cannot be type arguments. Use wrappers (`Integer`).

### d. The Limitation: Generics Do Not Follow Inheritance

Classes: `Mgr` extends `Emp`, so `Emp e = new Mgr();` works. Calling `e.computeSalary()` runs the `Mgr` version (dynamic polymorphism).

But **generic types are invariant**. `List<Mgr>` is **not** a subtype of `List<Emp>`, even though `Mgr` is a subtype of `Emp`.

```java
List<Emp> l1 = new ArrayList<>();      // employee list
List<Mgr> l2 = new ArrayList<>();      // manager list

l1 = l2;                               // javac error: List<Mgr> cannot be converted to List<Emp>

Object o = new Mgr();                  // fine for classes
List<Object> l3 = new ArrayList<>();
l3 = l2;                               // javac error
l3 = l1;                               // javac error
```

| Statement | Valid? |
|---|---|
| `Emp e = new Mgr();` | Yes |
| `List<Emp> l = new ArrayList<Mgr>();` | No |
| `List<Object> l = new ArrayList<String>();` | No |
| `List<String> l = new ArrayList<String>();` | Yes |

This applies to every generic type, not only `List`: `Set<String>` is not a `Set<Object>`, and `Map<String,Integer>` is not a `Map<Object,Object>`.

**Why the rule exists:** if `List<Mgr>` could be used as `List<Emp>`, someone could add a `TempWorker` (also an `Emp`) to it. The list would then hold a non-manager and fail at run time. The compiler blocks it up front.

**The practical problem:** a method that takes `List<Object>` or `List<Emp>` cannot accept `List<String>` or `List<Mgr>`. One fix is a generic method with `<T>`. But a generic method needs a type parameter even when the type is not used inside. The better fix for many cases is the **wildcard**.

### e. Wildcard `?`

`?` represents an **unknown type**. It lets one method accept any generic type, and it works around the invariance problem.

```java
ArrayList<Emp> emps = new ArrayList<>();
ArrayList<?> list1 = new ArrayList<>();
list1 = emps;                          // no error
ArrayList<Mgr> mgrs = new ArrayList<>();
list1 = mgrs;                          // no error
```

```java
public static void printList(List<?> list) {      // non-generic method with a wildcard
    for (Object e : list) System.out.print(e + " ");
    System.out.println();
}
```

```java
GenericUtils.printList(List.of("A", "B"));
GenericUtils.printList(List.of(1, 2));
```

```
A B 
1 2 
```

| Wildcard | Syntax | Meaning |
|---|---|---|
| Unbounded | `List<?>` | A list of any type |
| Upper bounded | `List<? extends ClassName>` | A list of `ClassName` or any subclass |
| Lower bounded | `List<? super ClassName>` | A list of `ClassName` or any superclass |

Wildcards allow one method for `List<?>`, `Set<?>`, `Map<?, ?>`, `Queue<?>`, `Box<?>`. They also prevent unnecessary method overloading and keep type safety at compile time.

### f. Why We Need the Wildcard: the Issue with the Generic Method

Writing `print(List<Object> list)` accepts **only** `List<Object>`. Passing `List<String>` or `List<Integer>` is a compile error. A generic method `<T> void print(List<T> list)` works, but when the method only reads the list, the `T` is not used for anything.

| Use `<T>` when | Use `?` when |
|---|---|
| You need the exact type inside the method | You do not care about the exact type |
| The same type is used in parameters and the return type | You only need to accept any generic type, typically for reading |
| Example: return the first element | Example: print the list |

Analogy: `<T>` is a gift box you know contains apples. `?` is a box you simply carry without knowing or caring what is inside.

**Rules for `List<?>`:**

- You can **read** elements, but only as `Object`.
- You can **not add** anything except `null`. The compiler does not know the real type, so it cannot guarantee safety.
- You cannot call a subclass method on an element.

```java
static void m3(List<?> l) { l.add("x"); }                         // compile error
static void m5(List<?> l) { Emp e = l.get(0); }                   // compile error: Object is not Emp
```

### g. Upper Bounded Wildcard `? extends Type`

An unbounded wildcard gives `Object`, so the `Emp` method `computeSalary()` is not available:

```java
public static void invokeComputeSalary(List<?> list) {
    for (Object o : list)
        o.computeSalary();             // compile error: Object has no computeSalary()
}
```

The upper bound restricts the list to `Emp` and its subclasses. The compiler then knows every element is an `Emp`.

```java
public static void invokeComputeSalary(List<? extends Emp> list) {
    for (Emp e : list)
        System.out.print(e.computeSalary() + " ");      // no error
    System.out.println();
}
```

```java
List<Emp> emps = new ArrayList<>();          emps.add(new Emp());
List<Mgr> mgrs = new ArrayList<>();          mgrs.add(new Mgr()); mgrs.add(new Mgr());
GenericUtils.invokeComputeSalary(emps);
GenericUtils.invokeComputeSalary(mgrs);      // works for a list of the subclass too
```

```
1000.0 
5000.0 5000.0 
```

- Accepts `List<Emp>`, `List<Mgr>`, `List<TempWorker>`, and so on. Rejects `List<String>` at compile time.
- Each element runs its **own overridden** `computeSalary()`. Polymorphism still works.
- The loop variable must be `Emp` (or a superclass). `for (Mgr m : list)` is an error, because the list might hold other `Emp` subclasses.
- Java checks the generic type at compile time, before the program runs.

**Restriction:** a `List<? extends Emp>` is for **reading**. You cannot add an `Emp` to it, because the real list might be a `List<Mgr>`.

```java
static void m4(List<? extends Emp> l) { l.add(new Emp()); }       // compile error
```

Another example: `sum(List<? extends Number>)` accepts `List<Integer>` and `List<Double>`.

```java
public static double sum(List<? extends Number> list) {
    double s = 0;
    for (Number n : list) s += n.doubleValue();
    return s;
}
```

```
6.0 4.0           // sum(List.of(1, 2, 3)) and sum(List.of(1.5, 2.5))
```

### h. Lower Bounded Wildcard `? super Type`

The list can be of `Type` or any **superclass** of `Type`. It is for **writing**: you can safely add a `Type` (or subtype), because the list can always hold it.

```java
public static void addIntegers(List<? super Integer> list) {
    list.add(10);
    list.add(20);
}
```

```java
List<Number> nums = new ArrayList<>();
List<Object> objs = new ArrayList<>();
GenericUtils.addIntegers(nums);              // Number is a superclass of Integer
GenericUtils.addIntegers(objs);              // Object is a superclass of Integer
System.out.println(nums + " " + objs);
```

```
[10, 20] [10, 20]
```

- Reading from `List<? super Integer>` gives only `Object`. `Integer i = list.get(0);` is a compile error.

### i. Upper vs Lower vs Unbounded (PECS)

**PECS: Producer Extends, Consumer Super.**

| Wildcard | Role | Can read as | Can add |
|---|---|---|---|
| `List<?>` | Unknown | `Object` | Only `null` |
| `List<? extends T>` | **Producer** (gives data to you) | `T` | Only `null` |
| `List<? super T>` | **Consumer** (takes data from you) | `Object` | `T` and its subtypes |

- A source you read from → `? extends`.
- A destination you write to → `? super`.
- Both read and write the same list → use a generic method with `<T>`, with no wildcard.

Example from the JDK: `Collections.copy(List<? super T> dest, List<? extends T> src)`.

### j. Converting a Generic Method to the Wildcard Version

When the type parameter `T` is used **only once** in the parameter, and not in the return type or elsewhere, the wildcard form is cleaner.

```java
// Generic method (bounded type parameter)
public static <T extends Emp> void invokeV1(List<T> list) {
    for (T e : list) System.out.print(e.computeSalary() + " ");
    System.out.println();
}

// Wildcard version
public static void invokeV2(List<? extends Emp> list) {
    for (Emp e : list) System.out.print(e.computeSalary() + " ");
    System.out.println();
}
```

Both give the same result for `List<TempWorker>`:

```
500.0 
500.0 
```

| Generic method version | Wildcard version |
|---|---|
| `<T> void print(List<T> list)` | `void print(List<?> list)` |
| `<T extends Emp> void print(List<T> list)` | `void print(List<? extends Emp> list)` |
| `<T> void fill(List<T> list, T value)` | Cannot be converted: `T` is used twice |
| `<T> T first(List<T> list)` | Cannot be converted: `T` is needed in the return type |

**Steps to convert:**

1. Check that `T` appears only once, in a parameter type.
2. Remove `<T ...>` from the method declaration.
3. Replace `List<T>` with `List<?>`.
4. Carry the bound across: `T extends X` becomes `? extends X`.
5. Inside the body, replace the element type `T` with the bound type (`X`), or `Object` when unbounded.

Prefer the wildcard when the method only reads or accepts any type. Keep the generic method when the type is needed inside the method or in the return value.

### k. Other Important Points

- **Type erasure:** the compiler removes generic type information after checking. At run time `List<Integer>` and `List<String>` are the same class (`a.getClass() == c.getClass()` is `true`). This is why you cannot use `new T()`, `new T[10]` or `instanceof List<String>`.
- **Raw types** (`List` without `<>`) turn off type checking. Avoid them. They exist only for old code.
- **Static members** cannot use the class's type parameter, but a static method can declare its own `<T>`.
- **Naming conventions:** `T` (type), `E` (element), `K` (key), `V` (value), `N` (number).
- A generic **class** can have several parameters: `class Pair<K, V>`.
- Arrays are **covariant** (`Object[] a = new String[1];` compiles) but generics are **invariant**. This is a classic interview question.

## 6. Interview Questions

1. **Is `Map` a part of the Collection hierarchy?**
   It is part of the Collection Framework, but `Map` does not extend `Collection`.
2. **How do you iterate over a `Map`?**
   Through `entrySet()`, `keySet()` or `values()`, or with `forEach((k, v) -> ...)`.
3. **What happens if you `put()` an existing key?**
   The old value is replaced and `put()` returns the old value.
4. **Difference between `HashMap`, `LinkedHashMap` and `TreeMap`?**
   No order and O(1), insertion order and O(1), sorted by key and O(log n).
5. **Can a `HashMap` have a null key? A `TreeMap`?**
   `HashMap`: one null key. `TreeMap`: no null key.
6. **How do you sort a `HashMap` by value?**
   Copy the `entrySet()` into a list, sort it with `Map.Entry.comparingByValue()`, and store it in a `LinkedHashMap` if a map is needed.
7. **Why is `HashMap` preferred in most programs?**
   Constant-time lookups with the least overhead, and most tasks need lookups by key.
8. **Is `List<Integer>` a subtype of `List<Number>`?**
   No. Generics are invariant. Use `List<? extends Number>`.
9. **What is the difference between `<T>` and `?`?**
   `<T>` names a type you can use in the method. `?` is an unknown type you cannot refer to.
10. **What is PECS?**
    Producer Extends, Consumer Super.
11. **Can you add an element to `List<? extends Number>`?**
    No (only `null`).
12. **What is type erasure?**
    Generic types are checked by the compiler and erased at run time.
13. **Can `Arrays.asList()` list be resized?**
    No. It is fixed-size. `set()` is allowed, `add()` and `remove()` throw `UnsupportedOperationException`.

## Learning Outcomes

- Understood `Map`, its methods and how key–value pairs are stored.
- Learned the limitations of `Map` and their solutions.
- Compared `HashMap`, `LinkedHashMap` and `TreeMap`, and learned why `HashMap` is used most.
- Understood why generics were introduced and how generic methods work, including in non-generic classes.
- Understood why generics do not follow inheritance, and how wildcards solve it.
- Used upper bounded and lower bounded wildcards, and converted generic methods to wildcard versions.

## Repository Contents

- `Map` programs (`put`, `get`, `remove`, traversal, sorting by key and value).
- `HashMap`, `LinkedHashMap` (including LRU) and `TreeMap` programs.
- Generic class and generic method programs.
- Wildcard programs (unbounded, upper bounded, lower bounded).
- Class notes and supporting learning materials.
