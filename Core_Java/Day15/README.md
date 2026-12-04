# Day 15: Map Framework and Advanced Generics

## Topics Covered

1. Map overview
2. Limitations of Map (with solutions)
3. HashMap, LinkedHashMap, TreeMap
4. Why HashMap is used the most
5. Advanced generics
   - Why advanced generics are required (limitation of plain generics)
   - Generic method
   - Generic method in a non-generic class
   - Wildcard, and why it is required (issue with generic methods)
   - Upper-bound and lower-bound wildcard
   - Converting a generic-method version to a wildcard version

---

## Part 1: Map Overview

A **Map** stores data as **key-value pairs** (entries).

- Keys are **unique**. Values can be duplicated.
- `Map<K, V>` is **not** part of the `Collection` hierarchy (it does not extend `Collection` or `Iterable`).
- Adding a key that already exists **replaces** the old value (`put` returns the old value).
- Lookup by key is fast. Use it when you need to access data by an identifier (id, name, code).

```
Map<K,V>
 ├── HashMap<K,V>
 │     └── LinkedHashMap<K,V>
 ├── SortedMap<K,V>
 │     └── NavigableMap<K,V>
 │            └── TreeMap<K,V>
 └── Hashtable<K,V> (legacy, synchronized)
```

### Common methods

| Method | Purpose |
|---|---|
| `V put(K key, V value)` | Add or replace an entry; returns the previous value (or `null`) |
| `V get(Object key)` | Value for the key, or `null` |
| `V getOrDefault(Object key, V def)` | Value, or a default when the key is absent |
| `boolean containsKey(Object key)` | Key present? |
| `boolean containsValue(Object value)` | Value present? (linear search) |
| `V remove(Object key)` | Remove the entry by key |
| `V putIfAbsent(K key, V value)` | Add only if the key is absent |
| `int size()`, `boolean isEmpty()`, `void clear()` | Size and housekeeping |
| `Set<K> keySet()` | Set view of all keys |
| `Collection<V> values()` | Collection view of all values |
| `Set<Map.Entry<K,V>> entrySet()` | Set view of all key-value entries |

```java
Map<String, Integer> marks = new HashMap<>();
marks.put("Rama", 80);
marks.put("Rohit", 75);
marks.put("Rama", 90);                 // replaces 80, returns 80
System.out.println(marks.get("Rama")); // 90

for (Map.Entry<String, Integer> e : marks.entrySet())
    System.out.println(e.getKey() + " -> " + e.getValue());
```

---

## Part 2: Limitations of Map (and Solutions)

| # | Limitation | Solution |
|---|---|---|
| 1 | Not `Iterable`, so you cannot use for-each or Iterator directly on a Map | Iterate over `keySet()`, `values()` or `entrySet()` (or `map.forEach((k,v) -> ...)`) |
| 2 | One key maps to only **one** value | Use `Map<K, List<V>>` (or `Set<V>`) to hold multiple values per key |
| 3 | `HashMap` gives no ordering | Use `LinkedHashMap` (insertion order) or `TreeMap` (sorted by key) |
| 4 | Lookup by **value** is slow (`containsValue` is O(n)) | Maintain a reverse map `Map<V,K>`, or choose a different structure |
| 5 | Keys must correctly implement `equals`/`hashCode` (hash-based) or `Comparable`/`Comparator` (TreeMap) | Override them using immutable identity fields. Prefer immutable keys such as `String`, `Integer` |
| 6 | Mutable keys can get "lost" if their fields change after insertion | Use immutable keys |
| 7 | `HashMap`/`TreeMap` are **not thread-safe** | `ConcurrentHashMap`, or `Collections.synchronizedMap(map)` |
| 8 | Null handling: `HashMap` allows one null key and many null values. `TreeMap` rejects a null key. `Hashtable` and `ConcurrentHashMap` reject null keys and values | Choose the implementation that matches your null needs |
| 9 | No index-based access | Use a `List` when index access is needed |

---

## Part 3: HashMap, LinkedHashMap, TreeMap

| Feature | `HashMap` | `LinkedHashMap` | `TreeMap` |
|---|---|---|---|
| Ordering | None | Insertion order (or access order) | Sorted by key |
| Internal structure | Hash table (array of buckets + linked list/tree) | Hash table + doubly linked list | Red-Black tree |
| `put` / `get` / `remove` | O(1) average | O(1) average | O(log n) |
| Null key | One allowed | One allowed | Not allowed (natural ordering) |
| Key requirement | `equals` + `hashCode` | `equals` + `hashCode` | `Comparable` or a `Comparator` |
| Memory | Lowest | Higher (extra links) | Higher (tree nodes) |
| Use when | Fast lookup, order irrelevant | Predictable iteration order | Sorted keys or range queries |

```java
Map<Integer, String> hm  = new HashMap<>();
Map<Integer, String> lhm = new LinkedHashMap<>();
Map<Integer, String> tm  = new TreeMap<>();

int[] keys = {30, 10, 20};
for (int k : keys) {
    hm.put(k, "v" + k);
    lhm.put(k, "v" + k);
    tm.put(k, "v" + k);
}
System.out.println(hm);  // order not guaranteed
System.out.println(lhm); // {30=v30, 10=v10, 20=v20}
System.out.println(tm);  // {10=v10, 20=v20, 30=v30}
```

Defaults for `HashMap`: initial capacity **16**, load factor **0.75**.

---

## Part 4: Why HashMap Is Used the Most

- **Constant-time** average `put`, `get`, `containsKey`, `remove`. It is faster than `TreeMap` (O(log n)) for most workloads.
- Simple and flexible: no ordering or `Comparable` requirement, so any key with a proper `equals`/`hashCode` works.
- Lowest memory overhead of the three.
- Allows a null key and null values.
- Models the most common real-world need: lookup by an identifier (id to object, word to count, config key to value).
- Treeifies long buckets (Java 8+), so worst-case behaviour is still reasonable.
- Backbone of many other classes (`HashSet` is internally a `HashMap`; `LinkedHashMap` extends it).

Choose `LinkedHashMap` only when order matters, and `TreeMap` only when you need sorted keys.

---

## Part 5: Advanced Generics

### Why we need advanced generics (limitation of basic generics)

Generics are **invariant**: even though `Integer` is a subtype of `Number`, `List<Integer>` is **not** a subtype of `List<Number>`.

```java
List<Integer> ints = new ArrayList<>();
List<Number> nums = ints;   // compile-time error

static double sum(List<Number> list) { ... }
sum(ints);                  // compile-time error: List<Integer> is not List<Number>
```

So a method written for `List<Number>` cannot accept `List<Integer>` or `List<Double>`. We need a way to write one method that works with **many type arguments**. That is what generic methods and wildcards provide.

### Generic method

A method with its own type parameter, declared **before the return type**:

```java
public static <T> void display(List<T> list) {
    for (T t : list)
        System.out.println(t);
}

display(List.of(1, 2, 3));        // T inferred as Integer
display(List.of("a", "b"));       // T inferred as String
```

With a bound:

```java
public static <T extends Number> double sum(List<T> list) {
    double total = 0;
    for (T t : list)
        total += t.doubleValue();
    return total;
}
```

### Generic method in a non-generic class

The class itself need not be generic. The type parameter belongs to the method only:

```java
public class Utils {                       // non-generic class
    public static <T> T firstElement(List<T> list) {
        return list.get(0);
    }

    public <E extends Comparable<E>> E max(E a, E b) {
        return a.compareTo(b) >= 0 ? a : b;
    }
}

String s = Utils.firstElement(List.of("x", "y"));
Integer m = new Utils().max(10, 20);
```

### Wildcard (`?`)

`?` means "some unknown type". `List<?>` is a list of anything, and it **is** a supertype of `List<Integer>`, `List<String>`, etc.

```java
public static void display(List<?> list) {
    for (Object o : list)
        System.out.println(o);
}

display(List.of(1, 2));
display(List.of("a", "b"));
```

You can **read** elements as `Object`, but you cannot add anything except `null` (the compiler does not know the real type).

### Why wildcard is required (issue with the generic method)

When the type parameter `T` is used only once in the signature (not tied to another parameter or the return type), declaring it adds noise without adding value:

```java
static <T> void display(List<T> list)   // T is never used elsewhere
static void display(List<?> list)       // simpler, same effect
```

Wildcards are also what make **bounded flexibility** possible in API signatures, for example `Collections.copy(List<? super T> dest, List<? extends T> src)`.

### Upper-bound wildcard: `? extends Type`

"Any type that **is `Type` or a subtype**". Use it when you only **read** from (produce from) the structure.

```java
public static double sum(List<? extends Number> list) {
    double total = 0;
    for (Number n : list)            // reading as Number is safe
        total += n.doubleValue();
    return total;
}

sum(List.of(1, 2, 3));               // List<Integer> OK
sum(List.of(1.5, 2.5));              // List<Double> OK

// list.add(10);                     // compile-time error: cannot add (unknown exact type)
```

### Lower-bound wildcard: `? super Type`

"Any type that **is `Type` or a supertype**". Use it when you only **write** to (consume into) the structure.

```java
public static void addIntegers(List<? super Integer> list) {
    list.add(10);                    // safe: Integer fits in List<Integer>, List<Number>, List<Object>
    list.add(20);
}

addIntegers(new ArrayList<Integer>());
addIntegers(new ArrayList<Number>());
addIntegers(new ArrayList<Object>());

// Integer x = list.get(0);          // compile-time error: only Object is guaranteed on read
```

### PECS rule

> **P**roducer **E**xtends, **C**onsumer **S**uper

| You... | Use |
|---|---|
| Only read/get from the structure (it produces values) | `? extends T` |
| Only write/put into the structure (it consumes values) | `? super T` |
| Both read and write | Exact type `T` (no wildcard) |
| Don't care about the type at all | `?` (unbounded) |

### Converting a generic-method version to a wildcard version

If `T` appears only once in the parameters and is not used in the return type or body, it can be replaced by a wildcard.

| Generic method | Wildcard version |
|---|---|
| `<T> void display(List<T> list)` | `void display(List<?> list)` |
| `<T extends Number> double sum(List<T> list)` | `double sum(List<? extends Number> list)` |
| `<T> void fill(List<T> list, T value)` | Stays generic (`T` is tied to two parameters) |
| `<T> T first(List<T> list)` | Stays generic (`T` is needed in the return type) |

```java
// Generic method version
public static <T extends Number> double sum(List<T> list) { ... }

// Equivalent wildcard version
public static double sum(List<? extends Number> list) { ... }
```

**Rule of thumb:** use a generic method when the type must be **linked** (between parameters, or to the return type). Use a wildcard when it is not.

### Quick comparison

| Feature | Syntax | Read | Write | Typical use |
|---|---|---|---|---|
| Unbounded wildcard | `List<?>` | as `Object` | `null` only | Print, size, clear |
| Upper bound | `List<? extends Number>` | as `Number` | No | Reading and summing |
| Lower bound | `List<? super Integer>` | as `Object` | `Integer` | Adding values |
| Generic method | `<T> void m(List<T> l)` | as `T` | as `T` | When `T` is linked elsewhere |

---

## Key Takeaways

- Hash-based maps need keys with correct `equals` + `hashCode` (equal objects must give equal hash codes). `TreeMap` needs `Comparable` or a `Comparator`.
- `Map` stores unique keys with values, is not `Iterable`, and is traversed via `keySet()`, `values()` or `entrySet()`.
- `HashMap` is the default choice. `LinkedHashMap` is for insertion order. `TreeMap` is for sorted keys.
- Generics are invariant, so use generic methods or wildcards to write flexible APIs. Remember PECS.
