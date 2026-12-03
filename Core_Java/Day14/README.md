# Day 14 – Core Java

## Topics Covered

## 1. Set Interface

`Set<E>` is a child interface of `Collection`. It stores **unique elements** and does not allow duplicates. It is used when uniqueness of data is required.

```
Iterable
   |
Collection
   |
  Set
   |
+--+-------------+------------------+
|                |                  |
HashSet     LinkedHashSet        SortedSet
                                    |
                                NavigableSet
                                    |
                                 TreeSet
```

**Key Points:**

- Does not retain duplicates.
- Does **not** support index-based operations (no `get(i)`, `add(i, e)`).
- Can be traversed using for-each and `Iterator` only (no `ListIterator`).
- Allows at most one `null`, but only in `HashSet` and `LinkedHashSet`.
- Does not add any new methods. It only re-declares some methods of `Collection` (for example `add()`), so every method is inherited from `Collection`.
- `add()` returns `true` if the element was added and `false` if it was already present.

### a. Important Methods of Set

| Method | Description | Failure Case |
|---|---|---|
| `boolean add(E e)` | Adds the element if not already present | Returns `false` if already present |
| `boolean remove(Object o)` | Removes the element | Returns `false` if not present |
| `boolean contains(Object o)` | Checks whether the element exists | Returns `false` |
| `int size()` | Number of elements | Never fails |
| `boolean isEmpty()` | Checks whether the set is empty | Never fails |
| `void clear()` | Removes all elements | Never fails |
| `boolean addAll(Collection c)` | Adds all elements | Returns `false` if nothing was added |
| `boolean removeAll(Collection c)` | Removes the elements present in `c` | Returns `false` if nothing was removed |
| `boolean retainAll(Collection c)` | Keeps only the elements present in `c` | Returns `false` if nothing changed |
| `boolean containsAll(Collection c)` | Checks whether all elements exist | Returns `false` |
| `Iterator<E> iterator()` | Returns an iterator | Never fails |
| `Object[] toArray()` | Converts the set to an array | Never fails |
| `default void forEach(Consumer)` | Performs an action on each element | Exception is propagated |
| `default boolean removeIf(Predicate)` | Removes elements matching the condition | Returns `false` if none matched |

### b. Example: HashSet with Strings

```java
HashSet<String> stringSet = new HashSet<>();   // size=0, initial capacity=16, load factor=0.75
System.out.println(stringSet.add("abc"));
System.out.println(stringSet.add("xyz"));
System.out.println(stringSet.add("pqrst"));
System.out.println(stringSet.add("ztr"));
System.out.println(stringSet.add("xyz"));      // duplicate
System.out.println(stringSet.size());
System.out.println(stringSet);                 // no duplicates, unordered, unsorted
System.out.println(stringSet.contains("xyz"));
System.out.println(stringSet.remove("xyz"));
System.out.println(stringSet);

// Remove all strings whose length is greater than 3, using Iterator.remove()
Iterator<String> itr = stringSet.iterator();
while (itr.hasNext()) {
    if (itr.next().length() > 3)
        itr.remove();
}
System.out.println(stringSet);
```

**Output:**

```
true
true
true
true
false
4
[abc, xyz, ztr, pqrst]
true
true
[abc, ztr, pqrst]
[abc, ztr]
```

The order of a `HashSet` is not guaranteed and can differ on another JVM. Removing inside a for-each loop with `stringSet.remove(s)` throws `ConcurrentModificationException`, so use `Iterator.remove()` or `removeIf()`.

### c. Set Operations Using Collection Methods

| Operation | Method |
|---|---|
| Union | `a.addAll(b)` |
| Intersection | `a.retainAll(b)` |
| Difference | `a.removeAll(b)` |
| Subset check | `a.containsAll(b)` |

```java
Set<Integer> s1 = new TreeSet<>(Arrays.asList(1, 2, 3, 4));
Set<Integer> s2 = new TreeSet<>(Arrays.asList(3, 4, 5));

Set<Integer> union = new TreeSet<>(s1);        union.addAll(s2);
Set<Integer> common = new TreeSet<>(s1);       common.retainAll(s2);
Set<Integer> diff = new TreeSet<>(s1);         diff.removeAll(s2);
System.out.println(union + " " + common + " " + diff + " " + union.containsAll(s1));
```

**Output:**

```
[1, 2, 3, 4, 5] [3, 4] [1, 2] true
```

These methods change the set they are called on, so copy the set first, as above.

## 2. Different Types of Sets

| Feature | HashSet | LinkedHashSet | TreeSet |
|---|---|---|---|
| Implements | `Set` | `Set` (extends `HashSet`) | `NavigableSet` (`SortedSet`) |
| Ordered (insertion order) | No | **Yes** | No |
| Sorted | No | No | **Yes** (ascending) |
| Internal structure | Hash table (a `HashMap`) | Hash table + doubly linked list | Red-Black tree (a `TreeMap`) |
| Duplicates detected using | `hashCode()` and `equals()` | `hashCode()` and `equals()` | `compareTo()` or `compare()` |
| `null` allowed | One | One | No (`NullPointerException`) |
| Time for add, remove, contains | O(1) average | O(1) average | O(log n) |
| Synchronized | No | No | No |

"Ordered" here means insertion order is remembered. "Sorted" means elements are arranged by a sorting rule.

### a. HashSet

- Implements `Set`, backed internally by a `HashMap`.
- Unordered and unsorted.
- Uses `hashCode()` and `equals()` of the element class.
- Initial capacity 16 and load factor 0.75.

| Constructor | Description |
|---|---|
| `HashSet()` | Empty set, capacity 16, load factor 0.75 |
| `HashSet(int initialCapacity)` | Empty set with the given capacity |
| `HashSet(int initialCapacity, float loadFactor)` | Empty set with the given capacity and load factor |
| `HashSet(Collection<? extends E> c)` | Set containing the elements of the collection |

The only method `HashSet` adds on its own is `clone()`.

**Load factor and threshold:**

- Load factor = size / capacity. The default is 0.75.
- Threshold = capacity × load factor. Default: 16 × 0.75 = 12.
- When the size exceeds the threshold, the capacity **doubles** and all elements are rehashed.
- A low load factor means fewer collisions but more memory. A high load factor saves memory but increases collisions.

### b. LinkedHashSet

- Extends `HashSet`. Adds a doubly linked list to remember **insertion order**.
- It has the same constructors as `HashSet` and declares no extra methods.
- Slightly slower and uses more memory than `HashSet`.
- Re-adding an existing element does not change its position.
- Common use: remove duplicates from a list and keep the order.

```java
List<Integer> ints = Arrays.asList(10, 20, 10, 23, 45, 678, 123, -10, 11, 10);   // fixed-size list
System.out.println(ints);
System.out.println(new LinkedHashSet<>(ints));      // insertion order kept, no duplicates
System.out.println(new HashSet<>(ints));            // no duplicates, no order
```

**Output:**

```
[10, 20, 10, 23, 45, 678, 123, -10, 11, 10]
[10, 20, 23, 45, 678, 123, -10, 11]
[20, 678, 23, -10, 10, 123, 11, 45]
```

### c. TreeSet

- Implements `NavigableSet`, which extends `SortedSet`. It is backed by a `TreeMap`, which is a Red-Black tree (a self-balancing tree).
- Elements are kept **sorted** and unique.
- Duplicates are detected using `compareTo()` or `compare()`. It does not use `equals()` and `hashCode()`.
- A result of 0 from the comparison means the element is a duplicate and is not added.

| Constructor | Description |
|---|---|
| `TreeSet()` | Empty set, sorted by natural ordering (`compareTo()`) |
| `TreeSet(Collection<? extends E> c)` | Set from any collection, sorted by natural ordering |
| `TreeSet(Comparator<? super E> c)` | Empty set, sorted by the given comparator (custom ordering) |
| `TreeSet(SortedSet<E> s)` | Same elements and same ordering as the given sorted set |

**Natural ordering:**

```java
TreeSet<Integer> ts = new TreeSet<>(ints);
System.out.println(ts);
```

```
[-10, 10, 11, 20, 23, 45, 123, 678]
```

**Custom ordering (descending) using an anonymous inner class:**

```java
TreeSet<Integer> desc = new TreeSet<>(new Comparator<Integer>() {
    @Override
    public int compare(Integer x, Integer y) {
        return y.compareTo(x);                 // descending
    }
});
desc.addAll(ints);
System.out.println(desc);
```

```
[678, 123, 45, 23, 20, 11, 10, -10]
```

**Rules for a `TreeSet`:**

- The element class must implement `Comparable`, or a `Comparator` must be supplied. Otherwise `ClassCastException` is thrown.
- `null` throws `NullPointerException` with natural ordering.
- Elements should be mutually comparable, so you cannot mix `Integer` and `String`.
- `compareTo()` should be consistent with `equals()`.

**Extra navigation methods (`NavigableSet`):**

| Method | Description |
|---|---|
| `first()`, `last()` | Smallest and largest element |
| `floor(e)`, `lower(e)` | Greatest element ≤ e, greatest element < e |
| `ceiling(e)`, `higher(e)` | Smallest element ≥ e, smallest element > e |
| `headSet(to)` | Elements less than `to` |
| `tailSet(from)` | Elements from `from` onwards |
| `subSet(from, to)` | Elements from `from` (inclusive) to `to` (exclusive) |
| `descendingSet()` | Reverse-order view |
| `pollFirst()`, `pollLast()` | Remove and return the first or last element |

```java
System.out.println(ts.first() + " " + ts.last());
System.out.println(ts.floor(15) + " " + ts.ceiling(15) + " " + ts.lower(10) + " " + ts.higher(10));
System.out.println(ts.headSet(20) + " " + ts.tailSet(20) + " " + ts.subSet(10, 45));
System.out.println(ts.descendingSet());
System.out.println(ts.pollFirst() + " " + ts);
```

```
-10 678
11 20 -10 11
[-10, 10, 11] [20, 23, 45, 123, 678] [10, 11, 20, 23]
[678, 123, 45, 23, 20, 11, 10, -10]
-10 [10, 11, 20, 23, 45, 123, 678]
```

### d. Null and Special Cases

```java
Set<String> hs = new HashSet<>();
hs.add(null);
hs.add(null);
System.out.println(hs + " " + hs.size());
```

```
[null] 1
```

| Situation | Result |
|---|---|
| `new TreeSet<String>().add(null)` | `NullPointerException` |
| `new TreeSet<Object>().add(new Object())` | `ClassCastException` (not `Comparable`) |
| `Set.of(1, 1)` | `IllegalArgumentException` (duplicate) |
| `Set.of(1, 2).add(3)` | `UnsupportedOperationException` (immutable) |

`Set.of(...)` (Java 9+) creates an immutable set that does not allow `null`.

### e. Which Set to Use

| Requirement | Use |
|---|---|
| Fast add, search and remove. Order not needed | `HashSet` |
| Unique elements in insertion order | `LinkedHashSet` |
| Unique elements in sorted order, or range queries | `TreeSet` |

For thread safety use `Collections.synchronizedSet(new HashSet<>())`, `ConcurrentHashMap.newKeySet()` or `ConcurrentSkipListSet`.

## 3. Hashing Algorithm

Hashing converts an object into an integer called the **hash code**, using `hashCode()`. That value decides the **bucket** where the object is stored. It gives fast insertion, deletion and searching without scanning all elements.

Hashing-based data structures: `HashSet`, `LinkedHashSet`, `HashMap`, `LinkedHashMap`, `Hashtable`.

### a. Terms

| Term | Meaning |
|---|---|
| Hash table | An array of references |
| Bucket / bin / slot | One position of the array. It is `null` when empty |
| Node | Holds the hash, the element (reference) and a pointer to the next node |
| Collision | Two different objects land in the same bucket |
| Load factor | How full the table may get (default 0.75) |
| Threshold | capacity × load factor. Exceeding it causes rehashing |
| Rehashing | Create a bigger array, recompute each element's bucket and move the references |

### b. What Happens in `add(e)`

1. The JVM calls `e.hashCode()` (overridden by the programmer).
2. An internal hash function (supplied by the JVM, using bit operations) maps it to a **bucket index** that fits the current capacity.
3. If the bucket is **empty**, the element is added and `add()` returns `true`.
4. If the bucket is **not empty**, the JVM calls `equals()` against the elements already there.
   - `equals()` returns `true` for one of them: it is a **duplicate**, nothing changes and `add()` returns `false`.
   - `equals()` returns `false` for all of them: the element is added at the end of the linked list in that bucket and `add()` returns `true`.

```
add(e)
  |
hashCode() --> bucket index
  |
bucket empty? --yes--> add element --> true
  |no
equals() with elements in the bucket
  |-- equal found --> duplicate, no change --> false
  |-- none equal  --> add to the bucket's list --> true
```

### c. Example: All Objects with the Same Hash Code

Assume the capacity is 16, the load factor 0.75, and `hashCode()` returns 100 for every `Emp`. The bucket is 100 % 16 = 4.

```java
HashSet<Emp> hs = new HashSet<>();
hs.add(new Emp("rnd-001", "abc",  1000));   // e1
hs.add(new Emp("rnd-003", "abc2", 1000));   // e2
hs.add(new Emp("rnd-005", "abc3", 1000));   // e3
hs.add(new Emp("rnd-001", "abc",  1000));   // duplicate of e1
```

| Step | Element | Bucket 4 contents | Result |
|---|---|---|---|
| 1 | e1 | empty, so e1 is stored | `true` |
| 2 | e2 | `e2.equals(e1)` is false, so e2 is added after e1 | `true` |
| 3 | e3 | equals with e1 and e2 is false, so e3 is added | `true` |
| 4 | duplicate e1 | `equals(e1)` is true | `false` |

Final bucket 4: `e1 -> e2 -> e3 -> null`.

**Observation:** equal objects produce the same hash code and duplicates are detected correctly, **but** the set does not give constant-time performance, because all elements sit in one bucket and every `add()` and search walks the list. Good hash codes spread elements across buckets, and then each bucket holds about one element (O(1)).

### d. Example: Different Hash Codes (No Collision)

| Element | hashCode | Bucket | Collision |
|---|---|---|---|
| e1 | 21 | 21 % 16 = 5 | No |
| e2 | 37 | 37 % 16 = 5 | **Yes** |
| e3 | 58 | 58 % 16 = 10 | No |
| e4 | 91 | 91 % 16 = 11 | No |

Different hash codes can still give the same bucket index, because the index is calculated from the hash code and the capacity. When the buckets differ, `equals()` is not even called.

### e. Collision Handling

- Two different objects can have the same `hashCode()`. Example: `"FB"` and `"Ea"` both have hash code 2236.
- Collisions cannot be avoided completely. They can only be reduced.
- Java uses **separate chaining**: elements in the same bucket form a linked list.
- **Java 8+:** when a bucket becomes too long (8 or more nodes, and the table capacity is at least 64), the linked list is converted to a **Red-Black tree**. The worst-case search drops from O(n) to O(log n). A smaller table is resized instead.

**How to reduce collisions:**

1. Write a good `hashCode()` that spreads objects across buckets (use `Objects.hash(...)`).
2. Use immutable keys such as `String`, `Integer` and `Long`.
3. Give a proper initial capacity if you know the number of elements, so there is less rehashing.
4. Keep the default load factor 0.75 for a balance of memory and speed.

### f. Rehashing

1. A new bucket array is created, usually double the old size.
2. The bucket index of every element is recalculated for the new capacity.
3. The references are moved to the new buckets.

The element objects are **not** recreated and keep the same memory address. Only their positions in the bucket array change.

| Capacity | 16 | 32 | 64 | 128 | 256 |
|---|---|---|---|---|---|
| Threshold at 0.75 | 12 | 24 | 48 | 96 | 192 |

With capacity 16, the 13th element exceeds the threshold of 12, so the capacity becomes 32 and the threshold 24.

### g. Why Hashing Is Needed

It gives fast storage, retrieval, searching and deletion. Instead of searching every element one by one, Java calculates the hash code and goes directly to the bucket.

### h. Bucket Index in Real Java

The slides show `index = hashCode % capacity` to explain the idea. Real Java first spreads the bits (`h ^ (h >>> 16)`) and then uses `(capacity - 1) & hash`. The capacity is always a power of 2, so this works like a modulo but is faster.

```java
int h = "abc".hashCode();
System.out.println(h + " " + (h ^ (h >>> 16)) + " " + ((h ^ (h >>> 16)) & 15) + " " + (h % 16));
```

```
96354 96355 3 2
```

The real bucket (3) can differ from the simple `%` value (2), so use the `%` form only to understand the concept.

## 4. The Contract Between `equals()` and `hashCode()`

The contract is **mandatory** for the element type `E` of a `Set` and the key type `K` of a `Map`. It is needed for `HashSet`, `HashMap`, `Hashtable` and any hashing-based data structure.

```
ref1.equals(ref2)
   |
   +-- true  --> ref1.hashCode() MUST be the same as ref2.hashCode()     (mandatory)
   |
   +-- false --> hash codes SHOULD be different                          (optional but recommended,
                                                                           improves performance)
```

**Rules (from the `Object.hashCode()` documentation):**

1. If two objects are equal according to `equals(Object)`, calling `hashCode()` on each must produce the **same** integer.
2. It is **not required** that unequal objects produce different hash codes. Different hash codes for unequal objects only improve the performance of hash tables.
3. During one execution of the application, `hashCode()` must return the same value every time, provided the data used in `equals()` is not modified.
4. If `equals()` is overridden, `hashCode()` **must** be overridden.

**In short:** equal objects must have the same hash code. Unequal objects should ideally have different hash codes.

### a. How to Follow the Contract

1. Identify the primary key data members (the object's identity) and override `equals()` using them.
2. Use the **same** data members in `hashCode()`.

### b. Step-by-Step: What Goes Wrong Without the Contract

**Step 1: Nothing overridden.** `equals()` and `hashCode()` are inherited from `Object` and compare references. Two objects with the same data are treated as different.

**Step 2: Only `equals()` overridden (based on id).** `e1.equals(e4)` is `true`, but their hash codes are different. They usually go to different buckets, so `equals()` is never called and the duplicate gets in. The contract is broken.

**Step 3: `equals()` and `hashCode()` both overridden.** If `hashCode()` returns the constant 100, duplicates are detected correctly, but all elements go to one bucket, so performance is poor.

**Step 4: A good `hashCode()` based on the same fields.** For example `id.hashCode()`. Elements spread across buckets and `equals()` is called only inside the same bucket.

### c. Example: Composite Primary Key

Two employees are the same if **both id and salary** are the same.

```java
class Emp {
    String id, name;
    double salary;

    Emp(String id, String name, double salary) {
        this.id = id; this.name = name; this.salary = salary;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Emp)) return false;
        Emp e = (Emp) o;
        return id.equals(e.id) && Double.compare(salary, e.salary) == 0;
    }

    @Override
    public int hashCode() {
        return Objects.hash(id, salary);       // same fields as equals()
    }

    @Override
    public String toString() { return "Emp[" + id + "," + name + "," + salary + "]"; }
}
```

```java
HashSet<Emp> b = new HashSet<>();
b.add(new Emp("rnd-001", "Rama",  1000));      // true
b.add(new Emp("rnd-001", "Rama",  1000));      // false : same id and salary
b.add(new Emp("rnd-001", "Meera", 3000));      // true  : same id, different salary
b.add(new Emp("rnd-003", "Rama",  5000));      // true
System.out.println(b.size());
```

```
3
```

The same set with a class that overrides nothing keeps both of the first two objects, so its size would be 2 after those two adds.


# 6. Memory Representation of HashSet

`HashSet` internally uses `HashMap` to store elements.

- HashSet elements are stored as keys of HashMap.
- All keys have the same dummy value called `PRESENT`.
- HashMap uses an array of buckets.
- Each bucket stores a reference to a node.
- Multiple elements can be stored in the same bucket using a linked list.

### Initial Memory Representation

```text
HashSet
   |
   v
HashMap
   |
   v
Node[] table (Array)
   |
   +---- Bucket 0  ---> null
   |
   +---- Bucket 1  ---> null
   |
   +---- Bucket 2  ---> null
   |
   +---- Bucket 3  ---> null
   |
   +---- Bucket 4  ---> Node
   |                     |
   |                     +-- hash
   |                     +-- key = "ABC"
   |                     +-- value = PRESENT
   |                     +-- next = null
   |
   +---- Bucket 5  ---> null
   |
   +---- ...
   |
   +---- Bucket 15 ---> null
```

### Memory Representation After Collision

Suppose three different objects get the same bucket index.

```text
Bucket 4
   |
   v
+------------------+
| key = Emp1       |
| value = PRESENT  |
| next             |
+------------------+
        |
        v
+------------------+
| key = Emp2       |
| value = PRESENT  |
| next             |
+------------------+
        |
        v
+------------------+
| key = Emp3       |
| value = PRESENT  |
| next = null      |
+------------------+
```

This mechanism is called Separate Chaining.

# 7. Internal Working of Hashing

Hashing is the process of converting an object into an integer called a hash code using the `hashCode()` method.

The hash code is used to calculate the bucket index where the object will be stored.

### Steps of Internal Working

1. Create a HashSet object.
2. Call the `add(element)` method.
3. JVM calls the element's `hashCode()` method.
4. HashMap applies its internal hash function.
5. Calculate the bucket index.
6. Check whether the bucket is empty or occupied.
7. If the bucket is empty, insert the element.
8. If the bucket is occupied, compare elements using `equals()`.
9. If `equals()` returns true, the element is considered a duplicate and is not inserted.
10. If `equals()` returns false, insert the element into the same bucket.
11. Return true if inserted, otherwise return false.

### Example

```java
HashSet<Integer> hs = new HashSet<>();

hs.add(10);
hs.add(20);
hs.add(30);
hs.add(10);
```

Assume:

```text
Capacity = 16

Bucket Index = hashCode % capacity
```

| Element | Hash Code | Bucket Index |
|---|---|---|
| 10 | 10 | 10 |
| 20 | 20 | 4 |
| 30 | 30 | 14 |
| 10 | 10 | 10 |

### Memory Representation

```text
Hash Table (Capacity = 16)

Bucket 0  ---> null

Bucket 1  ---> null

Bucket 2  ---> null

Bucket 3  ---> null

Bucket 4  ---> 20 ---> null

Bucket 5  ---> null

Bucket 6  ---> null

Bucket 7  ---> null

Bucket 8  ---> null

Bucket 9  ---> null

Bucket 10 ---> 10 ---> null

Bucket 11 ---> null

Bucket 12 ---> null

Bucket 13 ---> null

Bucket 14 ---> 30 ---> null

Bucket 15 ---> null
```

When `hs.add(10)` is executed again:

- Hash code is calculated.
- Bucket index 10 is identified.
- Existing element 10 is compared using `equals()`.
- `equals()` returns true.
- Duplicate element is rejected.
- `add()` returns false.

Output:

```text
[10, 20, 30]
```

Note: The modulo calculation is used only for understanding. Java HashMap internally uses hash spreading and bitwise operations to calculate the bucket index.

# 8. Flowchart – Internal Working of Hashing

```text
              START
                |
                v
          Create HashSet
                |
                v
          Call add(element)
                |
                v
          Call hashCode()
                |
                v
       Apply Internal Hash Function
                |
                v
        Calculate Bucket Index
                |
                v
          Is Bucket Empty?
             /       \
           Yes        No
            |          |
            v          v
       Insert Node   Call equals()
            |          |
            |          v
            |     Is Element Equal?
            |        /       \
            |      Yes        No
            |       |          |
            |       v          v
            |   Duplicate   Insert into
            |    Found      Same Bucket
            |       |          |
            v       v          v
          Return  Return     Return
           true   false      true
             \      |         /
              \     |        /
                   END
```

# 9. Collision Handling

Collision occurs when two or more different objects get the same bucket index.

Example:

```text
Emp1.hashCode() = 100
Emp2.hashCode() = 100
Emp3.hashCode() = 100

Capacity = 16

Bucket Index = 100 % 16 = 4
```

All three objects get the same bucket index.

### Memory Representation

```text
Bucket 4
   |
   v
 Emp1
   |
   v
 Emp2
   |
   v
 Emp3
   |
   v
 null
```

### Collision Handling in Java

- Java uses Separate Chaining to handle collisions.
- Multiple elements are stored in the same bucket using a linked list.
- Java 8 and later can convert a long linked list into a Red-Black Tree.
- Tree conversion is considered when a bucket has at least 8 nodes and the table capacity is at least 64.
- If the table is smaller, resizing may happen instead.

### Flowchart – Collision Handling

```text
             START
               |
               v
       Calculate Bucket Index
               |
               v
       Is Bucket Occupied?
           /         \
         No           Yes
         |             |
         v             v
    Insert Node     Call equals()
         |             |
         |             v
         |       Element Equal?
         |         /       \
         |       Yes        No
         |        |          |
         |        v          v
         |    Reject      Insert Node
         |    Duplicate   in Same Bucket
         |        |          |
         v        v          v
              Check Bucket
              Treeification
                   |
                   v
                  END
```

# 10. Rehashing

Rehashing is the process of increasing the capacity of the hash table and redistributing existing elements into the new bucket array.

### Default HashSet Configuration

```text
Initial Capacity = 16

Load Factor = 0.75

Threshold = Capacity * Load Factor

Threshold = 16 * 0.75

Threshold = 12
```

When the 13th element is added, the size exceeds the threshold and the capacity is increased.

### Steps of Rehashing

1. Create a new bucket array.
2. Double the previous capacity.
3. Recalculate bucket indexes for existing elements.
4. Move existing nodes into the new buckets.
5. Update the threshold.

### Memory Representation

```text
Before Rehashing:

Capacity = 16
Threshold = 12

Bucket Array
+----------------+
| 0              |
| 1              |
| 2              |
| ...            |
| 15             |
+----------------+


          |
          | Rehashing
          v


After Rehashing:

Capacity = 32
Threshold = 24

Bucket Array
+----------------+
| 0              |
| 1              |
| 2              |
| ...            |
| 31             |
+----------------+
```

### Capacity and Threshold

```text
Capacity     Load Factor     Threshold

16           0.75             12

32           0.75             24

64           0.75             48

128          0.75             96

256          0.75             192
```

### Flowchart – Rehashing

```text
             START
               |
               v
          Add Element
               |
               v
       Check Size and Threshold
               |
               v
       Size Exceeds Threshold?
            /       \
          No         Yes
          |           |
          v           v
     Continue     Create New Array
      Normally         |
                      v
               Double Capacity
                      |
                      v
              Recalculate Bucket
                   Indexes
                      |
                      v
                Move Existing
                    Nodes
                      |
                      v
               Update Threshold
                      |
                      v
                     END
```

# 11. Complete Flowchart – Hashing Process

```text
                  START
                    |
                    v
               Create HashSet
                    |
                    v
               Call add(e)
                    |
                    v
                hashCode()
                    |
                    v
           Internal Hash Function
                    |
                    v
              Bucket Index
                    |
                    v
              Check Bucket
                    |
           +--------+--------+
           |                 |
         Empty             Occupied
           |                 |
           v                 v
       Insert Node         equals()
           |                 |
           |            +----+----+
           |            |         |
           |           true      false
           |            |         |
           |            v         v
           |        Duplicate  Collision
           |        Rejected   Handling
           |            |         |
           v            v         v
        Return true  Return false Insert Node
                                  |
                                  v
                             Return true
```

# 12. Important Interview Questions

1. What is hashing?
   - Hashing is the process of converting an object into an integer hash code using `hashCode()`.

2. Which method generates the hash code?
   - `hashCode()`.

3. Which method checks duplicates in HashSet?
   - `equals()`.

4. What is a bucket?
   - A bucket is one position in the hash table array.

5. What is collision?
   - Collision occurs when different objects get the same bucket index.

6. How does Java handle collisions?
   - Using Separate Chaining with linked lists and Red-Black Tree conversion when eligible.

7. What is rehashing?
   - Increasing the capacity of the hash table and redistributing existing entries.

8. What is the default load factor?
   - 0.75.

9. What is the default initial capacity?
   - 16.

10. What is the default threshold?
    - 12.

11. What is the internal data structure of HashSet?
    - HashMap.

12. How does HashSet detect duplicate elements?
    - It uses `hashCode()` to identify the bucket and `equals()` to check equality within that bucket.

### d. Mistakes and Good Practice

- Never override only one of the two methods.
- `equals()` and `hashCode()` must use the same fields.
- Do not use mutable fields in `hashCode()`. If a field changes after the object is added, the element is lost in the wrong bucket and `contains()` returns `false`.
- `equals(Object o)` must take an `Object` parameter. Writing `equals(Emp e)` is overloading, so the set does not use it.
- A constant `hashCode()` (such as `return 100;`) is legal but ruins performance.
- Compare `double` fields with `Double.compare()`, not `==`.
- `equals()` rules: reflexive, symmetric, transitive, consistent, and `equals(null)` is `false`.
- `String` and the wrapper classes already override both methods, so they work correctly in a `HashSet`.
- A `TreeSet` does not use the contract. It uses `compareTo()` or `compare()`.
- Eclipse can generate both methods: **Source → Generate hashCode() and equals()**.

### e. Quick Interview Table

| Statement | Answer |
|---|---|
| Equal objects must have the same hash code | Yes (mandatory) |
| Same hash code means the objects are equal | No (collision is possible) |
| Unequal objects may have the same hash code | Yes (collision) |
| Unequal objects must have different hash codes | No (recommended only) |
| If `equals()` is overridden, `hashCode()` must be overridden | Yes |

## 5. Interview Questions

1. **What is the difference between `HashSet`, `LinkedHashSet` and `TreeSet`?**
   `HashSet` has no order. `LinkedHashSet` keeps insertion order. `TreeSet` keeps elements sorted.
2. **How does a `HashSet` detect duplicates?**
   It calls `hashCode()` to find the bucket and then `equals()` on the elements in that bucket.
3. **Why must we override both `equals()` and `hashCode()`?**
   If only `equals()` is overridden, equal objects may get different hash codes and land in different buckets, so duplicates get in.
4. **What will the size be if you add two `Emp` objects with the same data and neither method is overridden?**
   2, because references are compared.
5. **Can two unequal objects have the same hash code?**
   Yes. This is a hash collision.
6. **How does a `TreeSet` detect duplicates?**
   Through `compareTo()` or `compare()`. A result of 0 means a duplicate.
7. **Can a `Set` have a `null`?**
   `HashSet` and `LinkedHashSet` allow one. `TreeSet` does not.
8. **Is `HashSet` thread safe?**
   No. Use `Collections.synchronizedSet()` or `ConcurrentHashMap.newKeySet()`.
9. **How can you remove duplicates from a list and keep the order?**
   `new LinkedHashSet<>(list)`.
10. **What is the internal data structure of a `HashSet`?**
    A `HashMap`. The elements are the keys.

## Learning Outcomes

- Understood the `Set` interface and its characteristics.
- Learned `HashSet`, `LinkedHashSet` and `TreeSet`, and when to use each.
- Understood hashing, buckets, collisions, load factor, threshold and rehashing.
- Learned how `HashSet` detects duplicates using `hashCode()` and `equals()`.
- Understood the `equals()` and `hashCode()` contract and the problems when it is broken.
- Used custom ordering in a `TreeSet` with an anonymous inner class.

## Repository Contents

- `HashSet` programs with `String` and `Emp` objects.
- `equals()` and `hashCode()` contract programs.
- `LinkedHashSet` and `TreeSet` programs (natural and custom ordering).
- Hashing internals notes and diagrams.
- Class notes and supporting learning materials.
