# Day 15 – Core Java

## Topics Covered

1. Map Interface (overview)
2. Limitations of Map (with solutions)
3. Types of Maps: HashMap, LinkedHashMap, TreeMap
4. Internal working of HashMap
5. Why HashMap is used the most
6. Advanced Generics
   - Why advanced generics are required (limitation of basic generics)
   - Generic method
   - Generic method in a non-generic class
   - Wildcard, and why it is required (issue with generic methods)
   - Upper-bound and lower-bound wildcard
   - Conversion of a generic-method version to a wildcard version
7. Interview Questions

---

## 1. Map Interface

`Map<K, V>` stores data as **key-value pairs** (each pair is called an **entry**). It is used when data has to be found quickly by an identifier (id, name, code) instead of by position.

```
Iterable
   |
Collection                         Map<K,V>   (NOT a child of Collection)
   |                                  |
 List, Set, Queue         +-----------+-----------------+----------------+
                          |           |                 |                |
                       HashMap     SortedMap         Hashtable     (EnumMap, WeakHashMap,
                          |           |                                IdentityHashMap ...)
                   LinkedHashMap  NavigableMap
                                      |
                                   TreeMap
```

### Key Points

- `Map` is **not** a child of `Collection` and **not** `Iterable`.
- Keys are **unique**. Values can be duplicated.
- If you `put` an existing key, the **old value is replaced** and `put` returns the old value.
- Each key maps to **at most one value**.
- Allows `null` key / `null` values depending on the implementation (see table in Part 3).
- Does not support index-based operations.
- Stores entries as `Map.Entry<K,V>` objects (key + value).
- Not traversed directly. Use `keySet()`, `values()` or `entrySet()`.

### a. Important Methods of Map

| Method | Description | Failure case |
|---|---|---|
| `V put(K key, V value)` | Adds the entry, or replaces the value of an existing key | Returns the **old value**, or `null` if the key was new |
| `V get(Object key)` | Returns the value for the key | Returns `null` if the key is absent |
| `V getOrDefault(Object key, V def)` | Returns the value, or `def` if the key is absent | Never fails |
| `V putIfAbsent(K key, V value)` | Adds only if the key is absent (or mapped to `null`) | Returns the existing value |
| `V remove(Object key)` | Removes the entry by key | Returns `null` if the key is absent |
| `boolean containsKey(Object key)` | Does the key exist? | Returns `false` |
| `boolean containsValue(Object value)` | Does the value exist? (linear search, O(n)) | Returns `false` |
| `int size()` | Number of entries | Never fails |
| `boolean isEmpty()` | Is the map empty? | Never fails |
| `void clear()` | Removes all entries | Never fails |
| `void putAll(Map m)` | Copies all entries from another map | Exception if keys are not acceptable |
| `Set<K> keySet()` | Set **view** of the keys | Never fails |
| `Collection<V> values()` | Collection **view** of the values | Never fails |
| `Set<Map.Entry<K,V>> entrySet()` | Set **view** of the entries | Never fails |
| `default void forEach(BiConsumer)` | Performs an action on every entry | Exception is propagated |
| `default V merge(K, V, BiFunction)` | Inserts the value, or combines it with the existing one | Removes the entry if the function returns `null` |
| `default V computeIfAbsent(K, Function)` | Computes and stores a value if the key is absent | Returns the existing or new value |
| `default V compute(K, BiFunction)` | Recomputes the value for a key | Removes the entry if the result is `null` |
| `default void replaceAll(BiFunction)` | Replaces every value | Exception is propagated |

`keySet()`, `values()` and `entrySet()` are **views**: removing from them removes from the map, and `add()` on `keySet()`/`values()` is not supported.

### b. Example: Basic Map Operations

```java
Map<String, Integer> m = new HashMap<>();
System.out.println(m.put("Rama", 80));                     // new key
System.out.println(m.put("Rohit", 75));                    // new key
System.out.println(m.put("Rama", 90));                     // existing key : old value returned
System.out.println(m.get("Rama") + " " + m.get("Zed") + " " + m.getOrDefault("Zed", 0));
System.out.println(m.putIfAbsent("Meera", 60) + " " + m.putIfAbsent("Meera", 99));
System.out.println(m.containsKey("Rohit") + " " + m.containsValue(60)
                   + " " + m.remove("Rohit") + " " + m.remove("Nope"));
System.out.println(m.size() + " " + m.isEmpty());
```

Output:

```
null
null
80
90 null 0
null 60
true true 75 null
2 false
```

### c. Ways to Traverse a Map

```java
Map<Integer, String> tm = new TreeMap<>();
tm.put(30, "v30"); tm.put(10, "v10"); tm.put(20, "v20");

// 1. entrySet() with for-each  (best: gets key and value together)
for (Map.Entry<Integer, String> e : tm.entrySet())
    System.out.print(e.getKey() + "=" + e.getValue() + " ");

// 2. keySet() then get(key)    (slower: an extra lookup per key)
for (Integer k : tm.keySet())
    System.out.print(k + ":" + tm.get(k) + " ");

// 3. values()                  (values only)
for (String v : tm.values())
    System.out.print(v + " ");

// 4. forEach with lambda (Java 8+)
tm.forEach((k, v) -> System.out.print(k + ":" + v + " "));

// 5. Iterator on entrySet()    (needed when you want to remove while iterating)
Iterator<Map.Entry<Integer, String>> itr = tm.entrySet().iterator();
while (itr.hasNext())
    if (itr.next().getKey() == 10)
        itr.remove();
```

Removing from the map inside a for-each loop throws `ConcurrentModificationException`. Use `Iterator.remove()`, `entrySet().removeIf(...)` or `keySet().removeIf(...)`.

### d. Example: Word Count (very common use of a Map)

```java
String[] words = {"java", "map", "java", "set", "map", "java"};

Map<String, Integer> wc = new TreeMap<>();
for (String w : words)
    wc.merge(w, 1, Integer::sum);          // insert 1, or add 1 to the existing count
System.out.println(wc);
```

Output:

```
{java=3, map=2, set=1}
```

The older style does the same work: `wc.put(w, wc.getOrDefault(w, 0) + 1);`

### e. Immutable Maps (Java 9+)

```java
Map<String, Integer> im = Map.of("a", 1, "b", 2);
Map.entry("c", 3);                            // a single immutable entry
```

| Situation | Result |
|---|---|
| `im.put("c", 3)` | `UnsupportedOperationException` (immutable) |
| `Map.of("a", 1, "a", 2)` | `IllegalArgumentException` (duplicate key) |
| `Map.of("a", null)` | `NullPointerException` (null not allowed) |

---

## 2. Limitations of Map (with Solutions)

| # | Limitation | Solution |
|---|---|---|
| 1 | `Map` is not `Iterable`, so you cannot attach for-each or `Iterator` to the map itself | Traverse `entrySet()`, `keySet()` or `values()`, or use `map.forEach((k, v) -> ...)` |
| 2 | One key can hold only **one** value. A second `put` overwrites the first | Store a collection as the value: `Map<K, List<V>>` or `Map<K, Set<V>>` |
| 3 | `HashMap` gives **no ordering** | `LinkedHashMap` for insertion order, `TreeMap` for sorted keys |
| 4 | Searching by **value** is slow (`containsValue` is O(n)) | Keep a second (reverse) map `Map<V, K>`, or choose a different design |
| 5 | Hash-based maps need keys with a correct `equals()` and `hashCode()`. `TreeMap` needs `Comparable` or a `Comparator` | Override them using the identity fields (see the contract in Day 14) |
| 6 | If a **mutable** key changes after insertion, the entry is lost in the wrong bucket (`get` returns `null`) | Use immutable keys: `String`, `Integer`, `Long`, ... |
| 7 | `HashMap`, `LinkedHashMap`, `TreeMap` are **not thread safe** | `ConcurrentHashMap`, or `Collections.synchronizedMap(map)` |
| 8 | Null handling differs between implementations | Choose the implementation that matches your null needs (table in Part 3) |
| 9 | No index-based access (`get(i)`) | Use a `List`, or take `new ArrayList<>(map.keySet())` |
| 10 | `put` silently **replaces** the old value | Use `putIfAbsent()`, `computeIfAbsent()` or `merge()` |

### Example: Solution to Limitation 2 (many values for one key)

```java
Map<String, List<String>> multi = new HashMap<>();
multi.computeIfAbsent("java", k -> new ArrayList<>()).add("Core");
multi.computeIfAbsent("java", k -> new ArrayList<>()).add("Advanced");
multi.computeIfAbsent("web",  k -> new ArrayList<>()).add("HTML");
System.out.println(new TreeMap<>(multi));
```

Output:

```
{java=[Core, Advanced], web=[HTML]}
```

### Example: Limitation 1 (modifying while iterating)

```java
for (Integer k : tm.keySet())
    if (k == 10)
        tm.remove(k);          // ConcurrentModificationException on the next iteration
```

---

## 3. Different Types of Maps

| Feature | HashMap | LinkedHashMap | TreeMap |
|---|---|---|---|
| Implements | `Map` | `Map` (extends `HashMap`) | `NavigableMap` (`SortedMap`) |
| Ordered (insertion order) | No | **Yes** | No |
| Sorted | No | No | **Yes** (by key) |
| Internal structure | Hash table (array of buckets, linked list / tree) | Hash table + doubly linked list | Red-Black tree |
| Keys compared using | `hashCode()` and `equals()` | `hashCode()` and `equals()` | `compareTo()` or `compare()` |
| `null` key | One allowed | One allowed | **Not allowed** (`NullPointerException`) |
| `null` values | Allowed | Allowed | Allowed |
| Time for `put`, `get`, `remove`, `containsKey` | O(1) average | O(1) average | O(log n) |
| Memory | Lowest | Higher (extra links) | Higher (tree nodes) |
| Synchronized | No | No | No |

"Ordered" means insertion order is remembered. "Sorted" means keys are arranged by a sorting rule.

```java
Map<Integer, String> hm  = new HashMap<>();
Map<Integer, String> lhm = new LinkedHashMap<>();
Map<Integer, String> tm  = new TreeMap<>();
for (int k : new int[]{30, 10, 20, 17, 1}) {
    hm.put(k, "v" + k);
    lhm.put(k, "v" + k);
    tm.put(k, "v" + k);
}
System.out.println(hm);
System.out.println(lhm);
System.out.println(tm);
```

Output:

```
{17=v17, 1=v1, 20=v20, 10=v10, 30=v30}
{30=v30, 10=v10, 20=v20, 17=v17, 1=v1}
{1=v1, 10=v10, 17=v17, 20=v20, 30=v30}
```

The `HashMap` order follows the bucket index (capacity 16): `17 % 16 = 1`, `1 % 16 = 1` (collision, same bucket, so 17 then 1), `20 % 16 = 4`, `10`, `30 % 16 = 14`. The order of a `HashMap` is not guaranteed and can differ on another JVM or after the table grows.

### a. HashMap

- Implements `Map`. Unordered and unsorted.
- Uses `hashCode()` and `equals()` of the **key** class.
- Initial capacity **16**, load factor **0.75**, threshold **12**.
- Allows **one** `null` key (stored in bucket 0) and many `null` values.
- A `HashSet` is internally a `HashMap` (the set's elements are the map's keys).

| Constructor | Description |
|---|---|
| `HashMap()` | Empty map, capacity 16, load factor 0.75 |
| `HashMap(int initialCapacity)` | Empty map with the given capacity (rounded up to a power of 2) |
| `HashMap(int initialCapacity, float loadFactor)` | Empty map with the given capacity and load factor |
| `HashMap(Map<? extends K, ? extends V> m)` | Map containing the entries of another map |

```java
hm.put(null, "nullkey");
System.out.println(hm.get(null));          // nullkey
System.out.println(hm);                    // {null=nullkey, 17=v17, 1=v1, 20=v20, 10=v10, 30=v30}
```

### b. LinkedHashMap

- Extends `HashMap` and adds a **doubly linked list** to remember order.
- Same constructors as `HashMap`, plus one for **access order**.
- Re-putting an existing key does **not** change its position (in insertion-order mode).
- Slightly slower and uses more memory than `HashMap`.

| Constructor | Description |
|---|---|
| `LinkedHashMap()` | Insertion-ordered map |
| `LinkedHashMap(int capacity, float loadFactor, boolean accessOrder)` | `accessOrder = true` orders entries from **least recently accessed** to most recently accessed |

**Use case: LRU (Least Recently Used) cache**

```java
LinkedHashMap<Integer, String> lru = new LinkedHashMap<>(16, 0.75f, true) {
    @Override
    protected boolean removeEldestEntry(Map.Entry<Integer, String> eldest) {
        return size() > 3;                 // keep at most 3 entries
    }
};
lru.put(1, "a"); lru.put(2, "b"); lru.put(3, "c");
lru.get(1);                                // 1 becomes the most recently used
lru.put(4, "d");                           // size is 4, so the eldest (2) is removed
System.out.println(lru);
```

Output:

```
{3=c, 1=a, 4=d}
```

### c. TreeMap

- Implements `NavigableMap`, which extends `SortedMap`. Backed by a **Red-Black tree** (a self-balancing tree).
- Entries are kept **sorted by key**. Keys are unique.
- Duplicate keys are detected using `compareTo()` or `compare()`, **not** `equals()`/`hashCode()`. A result of `0` means the key already exists, so its value is replaced.
- The key class must implement `Comparable`, or a `Comparator` must be supplied. Otherwise `ClassCastException`.
- `null` key throws `NullPointerException` (with natural ordering). Null values are allowed.

| Constructor | Description |
|---|---|
| `TreeMap()` | Empty map, sorted by the natural ordering of keys |
| `TreeMap(Comparator<? super K> c)` | Empty map, sorted by the given comparator (custom ordering) |
| `TreeMap(Map<? extends K, ? extends V> m)` | Map from another map, natural ordering |
| `TreeMap(SortedMap<K, ? extends V> m)` | Same entries and same ordering as the given sorted map |

```java
TreeMap<String, Integer> rev = new TreeMap<>(Comparator.reverseOrder());
rev.put("a", 1); rev.put("c", 3); rev.put("b", 2);
System.out.println(rev);                   // {c=3, b=2, a=1}

try { tm.put(null, "x"); }
catch (Exception e) { System.out.println(e.getClass().getSimpleName()); }   // NullPointerException
```

**Extra navigation methods (NavigableMap):**

| Method | Description |
|---|---|
| `firstKey()`, `lastKey()` | Smallest and largest key |
| `firstEntry()`, `lastEntry()` | Smallest and largest entry |
| `floorKey(k)`, `lowerKey(k)` | Greatest key ≤ k, greatest key < k |
| `ceilingKey(k)`, `higherKey(k)` | Smallest key ≥ k, smallest key > k |
| `headMap(to)` | Entries with keys less than `to` |
| `tailMap(from)` | Entries with keys from `from` onwards |
| `subMap(from, to)` | Keys from `from` (inclusive) to `to` (exclusive) |
| `descendingMap()` | Reverse-order view |
| `pollFirstEntry()`, `pollLastEntry()` | Remove and return the first or last entry |

```java
TreeMap<Integer, String> t = new TreeMap<>();
for (int k : new int[]{10, 20, 30, 40, 50}) t.put(k, "v" + k);

System.out.println(t.firstKey() + " " + t.lastKey() + " " + t.floorKey(25) + " "
                   + t.ceilingKey(25) + " " + t.lowerKey(10) + " " + t.higherKey(50));
System.out.println(t.headMap(30) + " " + t.tailMap(30) + " " + t.subMap(20, 40));
System.out.println(t.descendingMap());
System.out.println(t.firstEntry() + " " + t.pollFirstEntry() + " " + t);
```

Output:

```
10 50 20 30 null null
{10=v10, 20=v20} {30=v30, 40=v40, 50=v50} {20=v20, 30=v30}
{50=v50, 40=v40, 30=v30, 20=v20, 10=v10}
10=v10 10=v10 {20=v20, 30=v30, 40=v40, 50=v50}
```

### d. Hashtable and ConcurrentHashMap (for comparison)

| Feature | HashMap | Hashtable | ConcurrentHashMap |
|---|---|---|---|
| Thread safe | No | Yes (every method synchronized, slow) | Yes (fine-grained locking, fast) |
| `null` key | One | Not allowed | Not allowed |
| `null` values | Allowed | Not allowed | Not allowed |
| Default capacity | 16 | 11 | 16 |
| Introduced in | Java 1.2 | Java 1.0 (legacy) | Java 1.5 |
| Preferred for | Single-threaded code | Not recommended in new code | Multi-threaded code |

### e. Null and Special Cases

| Situation | Result |
|---|---|
| `new HashMap<>().put(null, "x")` | Allowed |
| `new TreeMap<String,String>().put(null, "x")` | `NullPointerException` |
| `new Hashtable<>().put(null, "x")` | `NullPointerException` |
| `new TreeMap<Object,String>().put(new Object(), "x")` | `ClassCastException` (not `Comparable`) |
| `Map.of("a", 1).put("b", 2)` | `UnsupportedOperationException` |

### f. Which Map to Use

| Requirement | Use |
|---|---|
| Fast add, search and remove. Order not needed | `HashMap` |
| Unique keys in insertion order (or an LRU cache) | `LinkedHashMap` |
| Keys in sorted order, or range queries (`headMap`, `subMap`) | `TreeMap` |
| Multi-threaded access | `ConcurrentHashMap` |

---

## 4. Internal Working of HashMap

`HashMap` uses the same hashing algorithm as `HashSet` (see Day 14), because a `HashSet` is built on a `HashMap`. The difference is that every node now holds a **key and a value**.

### a. Terms

| Term | Meaning |
|---|---|
| Hash table | An array of references (`Node<K,V>[] table`) |
| Bucket / bin / slot | One position of the array. It is `null` when empty |
| Node | Holds `hash`, `key`, `value` and `next` (pointer to the next node) |
| Collision | Two different keys land in the same bucket |
| Load factor | How full the table may get (default 0.75) |
| Threshold | `capacity × load factor`. Exceeding it causes rehashing |
| Rehashing (resize) | Create a bigger array and move the nodes into it |

### b. Memory Representation

```
HashMap
   |
   v
Node[] table  (capacity = 16)
   |
   +---- Bucket 0  ---> null
   +---- Bucket 1  ---> Node(17,"v17") ---> Node(1,"v1") ---> null     (collision, separate chaining)
   +---- Bucket 2  ---> null
   +---- Bucket 3  ---> null
   +---- Bucket 4  ---> Node(20,"v20") ---> null
   +---- ...
   +---- Bucket 10 ---> Node(10,"v10") ---> null
   +---- ...
   +---- Bucket 14 ---> Node(30,"v30") ---> null
   +---- Bucket 15 ---> null

Node = | hash | key | value | next |
```

The table is created lazily, on the **first** `put()`.

### c. What Happens in `put(key, value)`

1. The JVM calls `key.hashCode()` (overridden by the programmer). A `null` key has hash `0`, so it goes to bucket 0.
2. `HashMap` spreads the bits (`h ^ (h >>> 16)`) and maps the result to a bucket index: `(capacity - 1) & hash`.
3. If the bucket is **empty**, a new node is stored there. `put` returns `null`.
4. If the bucket is **not empty**, the key is compared with every node in that bucket (hash first, then `equals()`):
   - `equals()` is `true` for one node: the key already exists. Its **value is replaced** and the **old value** is returned. The size does not change.
   - `equals()` is `false` for all: a new node is added at the **end** of the list. `put` returns `null`.
5. If the bucket now has 8 or more nodes, and the capacity is at least 64, the list is converted to a Red-Black tree. If the capacity is smaller, the table is resized instead.
6. If `size` exceeds the threshold, the table is **resized** (rehashing).

```
put(key, value)
      |
  key.hashCode()  --> spread bits --> bucket index
      |
  bucket empty? --yes--> store new node --> return null
      |no
  compare key with nodes in the bucket (hash, then equals())
      |-- equal key found --> replace value --> return OLD value
      |-- no equal key    --> append node (treeify if the chain is too long) --> return null
      |
  size > threshold? --yes--> resize (double the capacity, rehash)
```

### d. What Happens in `get(key)`

1. Calculate `hashCode()` and the bucket index in the same way as `put`.
2. If the bucket is empty, return `null`.
3. Otherwise compare the key with each node in the bucket (hash, then `equals()`).
4. Return the value of the matching node, or `null` if no node matches.

`get` runs in O(1) when elements are spread well. `containsKey` follows the same path. `containsValue` has to scan every node, so it is O(n).

### e. Collision Handling

- Two different keys can have the same `hashCode()`. Example: `"FB".hashCode()` and `"Ea".hashCode()` are both `2236`.
- Different hash codes can also land in the same bucket, as with keys `17` and `1` above (capacity 16).
- Collisions cannot be avoided completely, only reduced.
- Java uses **separate chaining**: nodes in one bucket form a linked list.
- **Java 8+:** a chain with **8 or more** nodes (table capacity at least **64**) is converted to a **Red-Black tree**. Worst-case search drops from O(n) to O(log n). When the chain shrinks to **6** nodes or fewer, it is converted back to a list.

How to reduce collisions:

- Write a good `hashCode()` that spreads keys (use `Objects.hash(...)`).
- Use immutable keys such as `String`, `Integer`, `Long`.
- Give a proper initial capacity if the number of entries is known, to avoid repeated rehashing.
- Keep the default load factor 0.75 for a balance of memory and speed.

### f. Rehashing (Resize)

Default: capacity 16, load factor 0.75, threshold 12. When the **13th** entry is added, the size exceeds the threshold.

1. Create a new bucket array of **double** the capacity.
2. Recalculate the bucket index of every node.
3. Move the nodes to the new buckets.
4. Update the threshold.

The key and value objects are **not** recreated. Only their positions in the bucket array change.

| Capacity | 16 | 32 | 64 | 128 | 256 |
|---|---|---|---|---|---|
| Threshold at 0.75 | 12 | 24 | 48 | 96 | 192 |

The capacity is always a **power of 2**. That is why `(capacity - 1) & hash` works like a modulo but is faster.

### g. Real Bucket Index vs the Simple Formula

The class notes use `index = hashCode % capacity` to explain the idea. Real Java spreads the bits first and then masks them:

```java
int h = "abc".hashCode();
System.out.println(h + " " + (h ^ (h >>> 16)) + " " + ((h ^ (h >>> 16)) & 15) + " " + (h % 16));
```

Output:

```
96354 96355 3 2
```

The real bucket (3) can differ from the simple `%` value (2), so use the `%` form only to understand the concept.

### h. Why Mutable Keys Are Dangerous

```java
Map<StringBuilder, String> m = new HashMap<>();
```

If the fields used in `hashCode()` change after the key is stored, the key is searched in the wrong bucket and `get()` returns `null`, although the entry is still in the map. Always use immutable keys (or never modify the key fields).

---

## 5. Why HashMap Is Used the Most

- **Constant-time** average `put`, `get`, `containsKey` and `remove`. It is faster than `TreeMap` (O(log n)) for most workloads.
- Simple and flexible: no ordering and no `Comparable` needed. Any key with a proper `equals()`/`hashCode()` works.
- Lowest memory overhead of the three (no extra links, no tree nodes).
- Allows a `null` key and `null` values.
- Fits the most common real-world need: lookup by an identifier (id to object, word to count, config name to value).
- Handles long chains safely since Java 8 (treeification keeps the worst case at O(log n)).
- It is the base of other classes: `HashSet` uses a `HashMap` internally and `LinkedHashMap` extends it.

Choose `LinkedHashMap` only when order matters, `TreeMap` only when you need sorted keys, and `ConcurrentHashMap` for multi-threaded code.

| Question | HashMap | HashSet |
|---|---|---|
| Stores | Key-value pairs | Only elements |
| Duplicates | Duplicate **keys** replace the value | Duplicates rejected (`add` returns `false`) |
| Method to add | `put(k, v)` | `add(e)` |
| Internal | Hash table of nodes | A `HashMap` (elements are keys, value is a dummy `PRESENT`) |

---

## 6. Advanced Generics

### a. Why We Need Advanced Generics (Limitation of Basic Generics)

Basic generics (`List<Integer>`, `Map<String, Integer>`) give compile-time type safety and remove casts. But generics are **invariant**: even though `Integer` is a subtype of `Number`, `List<Integer>` is **not** a subtype of `List<Number>`.

```java
List<Integer> ints = new ArrayList<>();
List<Number> nums = ints;                 // compile-time error

static double sum(List<Number> list) { ... }
sum(ints);                                // compile-time error: List<Integer> is not List<Number>
```

**Why the compiler refuses:** if `List<Integer>` could be treated as `List<Number>`, we could add a `Double` into a list of `Integer`, which breaks type safety.

Compare with arrays, which are **covariant** (and fail only at run time):

```java
Object[] arr = new Integer[1];
arr[0] = "s";                             // compiles, ArrayStoreException at run time
```

Generics move this error to **compile time**. The price is that a method written for `List<Number>` accepts nothing else. To write **one** method that works with many type arguments (`List<Integer>`, `List<Double>`, `List<String>`), we need **generic methods** and **wildcards**.

### b. Generic Method

A method with its **own type parameter**, declared **before the return type**:

```java
public static <T> void display(List<T> list) {
    for (T t : list)
        System.out.print(t + " ");
    System.out.println();
}

display(List.of(1, 2, 3));        // T is inferred as Integer
display(List.of("a", "b"));       // T is inferred as String
```

Output:

```
1 2 3
a b
```

- The type parameter is written in angle brackets before the return type: `<T>`.
- The compiler **infers** `T` from the argument. You can also give it explicitly: `Utils.<String>display(list)`.
- A generic method can have more than one type parameter: `<K, V>`.
- Works for `static` and non-static methods, and for constructors.

**Bounded type parameter:** restricts what `T` can be.

```java
public static <T extends Comparable<T>> T max(T a, T b) {
    return a.compareTo(b) >= 0 ? a : b;
}
System.out.println(max(10, 20) + " " + max("pune", "mumbai"));     // 20 pune
```

**Multiple bounds:** `<T extends Number & Comparable<T>>` (a class must come first, then interfaces).

### c. Generic Method in a Non-Generic Class

The class itself need not be generic. The type parameter belongs only to the method:

```java
public class Utils {                                   // non-generic class

    public static <T> T firstElement(List<T> list) {   // static generic method
        return list.get(0);
    }

    public <E extends Comparable<E>> E bigger(E a, E b) {   // instance generic method
        return a.compareTo(b) >= 0 ? a : b;
    }
}

String s = Utils.firstElement(List.of("x", "y"));       // x
Integer m = new Utils().bigger(10, 20);                 // 20
```

**Generic class vs generic method:**

| | Generic class | Generic method |
|---|---|---|
| Type parameter declared | After the class name: `class Box<T>` | Before the return type: `<T> void m()` |
| Scope of `T` | Whole class | That method only |
| Type fixed when | The object is created: `new Box<String>()` | The method is called (inferred) |
| `static` method can use class `T`? | **No** | A static generic method declares its own `T` |

### d. Wildcard (`?`)

`?` means "some unknown type". `List<?>` is a list of an unknown type, and it **is** a supertype of `List<Integer>`, `List<String>` and so on. This solves the invariance problem.

```java
public static void display(List<?> list) {
    for (Object o : list)                  // elements can be read as Object
        System.out.print(o + " ");
    System.out.println();
}

display(List.of(1, 2));
display(List.of("a", "b"));
```

You can **read** elements as `Object`. You **cannot add** anything except `null`, because the compiler does not know the real element type.

### e. Why Wildcard Is Required (Issue with the Generic Method)

**Issue 1: unnecessary type parameter.** When `T` is used only once in the signature (not tied to another parameter or to the return type), declaring it adds noise and no value:

```java
static <T> void display(List<T> list)      // T is never used again
static void display(List<?> list)          // simpler, same effect
```

**Issue 2: a generic method must give `T` a name and keep it consistent.** Wildcards allow independent, flexible types in one signature:

```java
// Collections.copy: the destination and the source can have different (but related) types
static <T> void copy(List<? super T> dest, List<? extends T> src)
```

**Issue 3: nested types.** `List<List<?>>` can hold lists of different element types. A generic method with a single `T` cannot express that.

### f. Upper-Bound Wildcard: `? extends Type`

"Any type that **is `Type` or a subtype** of it". Use it when you only **read** from the structure.

```java
public static double sum(List<? extends Number> list) {
    double total = 0;
    for (Number n : list)                  // reading as Number is safe
        total += n.doubleValue();
    return total;
}

System.out.println(sum(List.of(1, 2, 3)));         // 6.0   (List<Integer>)
System.out.println(sum(List.of(1.5, 2.5)));        // 4.0   (List<Double>)
// list.add(10);                                   // compile-time error: cannot add
```

### g. Lower-Bound Wildcard: `? super Type`

"Any type that **is `Type` or a supertype** of it". Use it when you only **write** into the structure.

```java
public static void addIntegers(List<? super Integer> list) {
    list.add(10);                          // safe: an Integer fits in List<Integer>, List<Number>, List<Object>
    list.add(20);
}

List<Number> nums = new ArrayList<>();
List<Object> objs = new ArrayList<>();
addIntegers(nums);
addIntegers(objs);
System.out.println(nums + " " + objs);            // [10, 20] [10, 20]
// Integer x = list.get(0);                       // compile-time error: only Object is guaranteed on read
```

### h. PECS Rule

> **P**roducer **E**xtends, **C**onsumer **S**uper

| You... | Use |
|---|---|
| Only read from the structure (it **produces** values for you) | `? extends T` |
| Only write into the structure (it **consumes** values from you) | `? super T` |
| Both read and write | The exact type `T` (no wildcard) |
| Do not care about the type at all | `?` (unbounded) |

### i. Conversion of a Generic-Method Version to a Wildcard Version

If `T` appears **only once** in the parameters and is **not** used in the return type or the body, it can be replaced with a wildcard.

| Generic method | Wildcard version |
|---|---|
| `<T> void display(List<T> list)` | `void display(List<?> list)` |
| `<T extends Number> double sum(List<T> list)` | `double sum(List<? extends Number> list)` |
| `<T> void printAll(Collection<T> c)` | `void printAll(Collection<?> c)` |
| `<T> void fill(List<T> list, T value)` | Stays generic (`T` links two parameters) |
| `<T> T first(List<T> list)` | Stays generic (`T` is needed in the return type) |
| `<T> void swap(List<T> list, int i, int j)` | Stays generic (needs to **write** back elements of type `T`) |

```java
// Generic method version
public static <T extends Number> double sum(List<T> list) { ... }

// Equivalent wildcard version
public static double sum(List<? extends Number> list) { ... }
```

**Rule of thumb:** use a generic method when the type must be **linked** (between parameters, or to the return type). Use a wildcard when it is not.

**Wildcard capture (helper method):** with `List<?>` you cannot call `set()`. The usual trick is a generic helper that "captures" the unknown type.

```java
static void swapAny(List<?> list) { swapHelper(list); }      // wildcard in the public API

private static <T> void swapHelper(List<T> list) {           // generic helper does the real work
    T t = list.get(0);
    list.set(0, list.get(1));
    list.set(1, t);
}

List<String> sl = new ArrayList<>(List.of("x", "y", "z"));
swapAny(sl);
System.out.println(sl);                                      // [y, x, z]
```

### j. Quick Comparison

| Feature | Syntax | Read | Write | Typical use |
|---|---|---|---|---|
| Unbounded wildcard | `List<?>` | as `Object` | `null` only | Print, `size()`, `clear()` |
| Upper bound | `List<? extends Number>` | as `Number` | No | Reading and summing |
| Lower bound | `List<? super Integer>` | as `Object` | `Integer` | Adding values |
| Generic method | `<T> void m(List<T> l)` | as `T` | as `T` | When `T` is linked elsewhere |
| Bounded generic method | `<T extends Number> void m(List<T> l)` | as `T` (a `Number`) | as `T` | When `T` is linked and bounded |

### k. Type Erasure (Important Background)

Generics exist only at **compile time**. The compiler checks the types, inserts casts and then **erases** the type arguments. At run time, `List<String>` and `List<Integer>` are the same class.

```java
System.out.println(new ArrayList<String>().getClass() == new ArrayList<Integer>().getClass());   // true
```

Because of erasure:

| Not allowed | Reason |
|---|---|
| `new T()` | `T` is unknown at run time |
| `new T[10]` (generic array) | Arrays need the exact type at run time |
| `obj instanceof List<String>` | Type argument is erased (`instanceof List<?>` is allowed) |
| Primitive type arguments: `List<int>` | Type arguments must be classes (use `Integer`) |
| `static T field` | `T` belongs to an instance, not to the class |
| Overloads `m(List<String>)` and `m(List<Integer>)` | Same signature after erasure |

Using a **raw type** (`List` without a type argument) switches off the checks and can fail later:

```java
List<Integer> li = new ArrayList<>();
List raw = li;
raw.add("str");                        // compiles (with a warning)
Integer x = li.get(0);                 // ClassCastException at run time
```

---

## 7. Interview Questions

1. **What is a Map?** A structure that stores key-value pairs with unique keys. It is not part of the `Collection` hierarchy.
2. **Can a Map have duplicate keys or values?** Keys: no (the new value replaces the old one). Values: yes.
3. **What does `put()` return?** The previous value for that key, or `null` if the key was new.
4. **What is the difference between HashMap, LinkedHashMap and TreeMap?** `HashMap` has no order. `LinkedHashMap` keeps insertion order. `TreeMap` keeps keys sorted.
5. **How does HashMap work internally?** It calls `hashCode()` to find the bucket, then `equals()` on the keys in that bucket. Nodes in one bucket form a linked list (a tree when the chain is long).
6. **What is the default capacity and load factor of HashMap?** 16 and 0.75 (threshold 12).
7. **What is a collision? How does Java handle it?** Different keys land in the same bucket. Java uses separate chaining (linked list, converted to a Red-Black tree at 8 or more nodes when the capacity is at least 64).
8. **What is rehashing?** Doubling the table capacity and redistributing the nodes once the size exceeds the threshold.
9. **Does HashMap allow null?** One `null` key and any number of `null` values. `TreeMap` rejects a `null` key. `Hashtable` and `ConcurrentHashMap` reject both.
10. **Why must we override `equals()` and `hashCode()` for a key class?** Otherwise equal keys can land in different buckets and be stored twice, and `get()` can fail to find a key.
11. **What happens if a mutable key is changed after it is put into a HashMap?** Its hash code changes, so `get()` looks in the wrong bucket and returns `null`.
12. **How do you traverse a Map?** `entrySet()`, `keySet()`, `values()` or `forEach()`. Use `Iterator.remove()` to remove while iterating.
13. **How do you store many values for one key?** `Map<K, List<V>>` with `computeIfAbsent()`.
14. **HashMap vs Hashtable?** `Hashtable` is synchronized, legacy, and rejects nulls. `HashMap` is not synchronized and is faster.
15. **HashMap vs ConcurrentHashMap?** `ConcurrentHashMap` is thread safe with fine-grained locking and rejects nulls.
16. **How does TreeMap detect duplicate keys?** With `compareTo()` or `compare()`. A result of `0` means the key exists.
17. **How do you build an LRU cache?** `LinkedHashMap` with `accessOrder = true` and an overridden `removeEldestEntry()`.
18. **Why is `List<Integer>` not a `List<Number>`?** Generics are invariant. Otherwise a `Double` could be added to a list of `Integer`.
19. **What is a generic method? Can a non-generic class have one?** A method with its own type parameter before the return type. Yes, the type parameter belongs only to the method.
20. **What is a wildcard? Why is it needed?** `?` means an unknown type. It lets one method accept `List<Integer>`, `List<Double>` and so on, and avoids declaring a type parameter that is used only once.
21. **`? extends T` vs `? super T`?** `extends` is for reading (producer), `super` is for writing (consumer). This is **PECS**.
22. **Why can you not add to a `List<? extends Number>`?** The compiler does not know the exact element type, so no value is guaranteed to be safe.
23. **When can a generic method be converted to a wildcard?** When `T` appears once in the parameters and not in the return type or body.
24. **What is type erasure?** The compiler removes generic type information after checking, so generics do not exist at run time.

---

## Learning Outcomes

- Understood the Map interface, its characteristics and its important methods.
- Learned the limitations of Map and their solutions (multi-value maps, ordering, thread safety, null handling).
- Learned HashMap, LinkedHashMap and TreeMap, and when to use each.
- Understood the internal working of HashMap: buckets, nodes, collision handling, treeification, load factor, threshold and rehashing.
- Understood why HashMap is the most commonly used Map.
- Understood why advanced generics are needed (invariance), and used generic methods, bounded types and wildcards.
- Applied upper-bound and lower-bound wildcards using the PECS rule.
- Converted generic-method versions to wildcard versions and understood type erasure.

## Repository Contents

- HashMap, LinkedHashMap and TreeMap programs (basic operations, traversal, word count).
- Map programs with `Emp` / user-defined keys and the `equals()` / `hashCode()` contract.
- Multi-value map and LRU cache programs.
- Generic method, bounded type and wildcard programs.
- Hashing internals notes and diagrams.
- Class notes and supporting learning materials.
