# Day 11 – Core Java

## Topics Covered

### 1. Collection Framework in Java

The **Collection Framework** is a predefined set of interfaces and classes in the `java.util` package. It is used to store, manage and manipulate groups of objects dynamically. It provides reusable data structures and algorithms for insertion, deletion, searching, sorting and traversal.

**Key Points:**

- It is a predefined framework in the `java.util` package.
- It stores and manages groups of objects dynamically.
- It provides interfaces (`List`, `Set`, `Queue`, `Map`) and classes (`ArrayList`, `LinkedList`, `HashSet`, `TreeSet`, `HashMap`).
- It supports operations such as add, remove, search, sort, update and traverse.
- It reduces programming effort by providing ready-made data structures and algorithms.

#### a. Why Do We Need the Collection Framework?

| Need | Explanation |
|---|---|
| Dynamic size | Unlike arrays, collections can grow or shrink at runtime. |
| Ready-made data structures | `ArrayList`, `LinkedList`, `HashSet`, `TreeSet`, `HashMap` and more are already available. |
| Easy data manipulation | Supports add, remove, search, update, sort and traverse. |
| Code reusability | Developers use predefined classes instead of writing their own data structures. |
| Better performance | Different collection classes are optimized for different operations. |
| Standard API | Common methods such as `add()`, `remove()`, `contains()` and `size()` keep programming consistent. |
| Built-in algorithms | The `Collections` class provides sorting, searching, reversing, shuffling, and finding minimum and maximum values. |
| Supports generics | Gives type safety and removes the need for explicit type casting. |

#### b. Array vs Collection Framework

| Array | Collection Framework |
|---|---|
| Fixed size, decided at creation | Dynamic size, grows or shrinks at runtime |
| Can store primitives and objects | Stores only objects (primitives are auto boxed to wrapper objects) |
| Homogeneous elements only | Homogeneous with generics, heterogeneous without generics |
| No ready-made methods (only the `length` field) | Rich API: `add()`, `remove()`, `contains()`, `size()` and more |
| Memory use is fixed, so it can be wasted or can run short | Memory use adjusts as elements are added or removed |
| No underlying data structure support | Based on data structures such as resizable array, linked list, hash table, tree |
| Better performance for a known, fixed number of elements | Better for a variable number of elements and complex operations |
| Sorting through `Arrays.sort()` | Sorting through `Collections.sort()` and `List.sort()` |

**Example:**

```java
int[] arr = new int[3];                       // size is fixed
arr[0] = 10;

ArrayList<Integer> list = new ArrayList<>();  // size grows as needed
list.add(10);
list.add(20);
list.add(30);
list.add(40);
System.out.println(list.size());
```

**Output:**

```text
4
```

#### c. What Is `Collection`?

`Collection` is the root interface for `List`, `Set` and `Queue`. It represents a group of objects.

- `Collection` is an interface in the `java.util` package.
- It is used to store groups of objects dynamically.
- It supports add, remove, search, update and traversal.
- It is the parent interface of `List`, `Set` and `Queue`.
- `Map` is part of the Collection Framework but does **not** extend `Collection`.

#### d. Important Methods of the `Collection` Interface

| Method | Description |
|---|---|
| `boolean add(E e)` | Adds an element |
| `boolean addAll(Collection<? extends E> c)` | Adds all elements of another collection |
| `boolean remove(Object o)` | Removes an element |
| `boolean removeAll(Collection<?> c)` | Removes all elements that are present in the given collection |
| `boolean retainAll(Collection<?> c)` | Keeps only the elements that are present in the given collection |
| `boolean contains(Object o)` | Checks whether an element exists |
| `boolean containsAll(Collection<?> c)` | Checks whether all elements of another collection exist |
| `int size()` | Returns the number of elements |
| `boolean isEmpty()` | Checks whether the collection is empty |
| `void clear()` | Removes all elements |
| `Iterator<E> iterator()` | Returns an iterator to traverse the elements |
| `Object[] toArray()` | Converts the collection to an array |

Practiced creating collections, adding and removing elements, and comparing collections with arrays.

---

### 2. Hierarchy of the Collection Framework

```text
                       Iterable  (java.lang)
                           |
                       Collection
                           |
         +-----------------------------------------+---------------------------------------+
         |                                         |                                       |
        List                                      Set                                    Queue
         |                                        |                                       |
  +-----------+----------+          +---------------+------------+                    +-----------------+
  |           |          |          |              |             |                    |                 |
ArrayList LinkedList  Vector     HashSet    LinkedHashSet     SortedSet        PriorityQueue          Deque
(Class)    (Class)    (Class)   (Class)         (Class)           |              (Class)                |
                          |                                   TreeSet                         +------------------+
                        Stack                                 (Class)                         |                  |
                      (Class)                                                             ArrayDeque          LinkedList
                                                                                           (Class)              (Class)



                           Map     (separate hierarchy, does not extend Collection)
                        (Interface)
                             |
          +------------------+------------------+
          |                  |                  |
          |                  |                  |
       HashMap            SortedMap         Hashtable
          |              (Interface)             |
          |                  |                   |
    LinkedHashMap       NavigableMap         Properties
                        (Interface)
                             |
                             |
                          TreeMap
```

- `Iterable` is the root interface of `Collection`. It is in the `java.lang` package.
- `List`, `Set` and `Queue` extend `Collection`.
- `Map` has its own hierarchy.

#### a. `List` Interface

**Characteristics:**

- Maintains insertion order.
- Allows duplicate elements.
- Supports index-based access.
- Allows `null` values.
- Dynamic in size.

**Important methods of `List` (in addition to `Collection` methods):**

| Method | Description |
|---|---|
| `void add(int index, E e)` | Inserts an element at the given index |
| `E get(int index)` | Returns the element at the given index |
| `E set(int index, E e)` | Replaces the element at the given index |
| `E remove(int index)` | Removes the element at the given index |
| `int indexOf(Object o)` | Returns the index of the first occurrence |
| `int lastIndexOf(Object o)` | Returns the index of the last occurrence |
| `List<E> subList(int from, int to)` | Returns a part of the list (`from` inclusive, `to` exclusive) |
| `ListIterator<E> listIterator()` | Returns a list iterator (forward and backward traversal) |
| `void sort(Comparator<? super E> c)` | Sorts the list using the given comparator |

#### b. `ArrayList`

**Characteristics:**

- Maintains insertion order.
- Allows duplicate elements.
- Dynamic in size (backed by a resizable array).
- Supports index-based access.
- Allows `null` values.
- Not thread-safe.

**Constructors of `ArrayList`:**

| Constructor | Description |
|---|---|
| `ArrayList()` | Creates an empty list (default capacity 10, allocated when the first element is added) |
| `ArrayList(int initialCapacity)` | Creates an empty list with the given initial capacity |
| `ArrayList(Collection<? extends E> c)` | Creates a list containing the elements of another collection |

**Example:**

```java
ArrayList<String> list = new ArrayList<>();

list.add("Java");
list.add("Python");
list.add("Java");          // duplicates allowed
list.add(null);            // null allowed
list.add(1, "C++");        // insert at index 1

System.out.println(list);
System.out.println(list.get(2));
System.out.println(list.indexOf("Java"));
```

**Output:**

```text
[Java, C++, Python, Java, null]
Python
0
```

**Memory Representation (Conceptual):**

```text
        Stack                          Heap

    +-----------+          +-------------------------------+
    | list      |--------->| ArrayList object              |
    | reference |          |   elementData ---+            |
    +-----------+          +------------------|------------+
                                              v
                           +-------------------------------+
                           | Object[] (internal array)     |
                           | [0] | [1] | [2] | [3] | ...   |
                           +--+-----+-----+-----+----------+
                              |     |     |     |
                              v     v     v     v
                           "Java" "C++" "Python" "Java"
```

- The reference variable lives on the stack.
- The `ArrayList` object and its internal `Object[]` array live on the heap.
- Each array element holds a reference to an object, not the object itself.
- When the internal array becomes full, a larger array is created (about 1.5 times the old size) and the elements are copied to it.

Practiced the `List` and `ArrayList` APIs, constructors and the memory picture of an `ArrayList`.

---

### 3. Collections Class

The `Collections` class is a **utility class** in the `java.util` package. It contains static methods that perform operations on Collection Framework objects.

- It cannot be instantiated, because its constructor is private.
- Do not confuse it with the `Collection` interface.

**Commonly used methods:**

| Method | Description |
|---|---|
| `Collections.sort(list)` | Sorts a list in natural order |
| `Collections.sort(list, comparator)` | Sorts a list using a custom order |
| `Collections.reverse(list)` | Reverses the order of elements |
| `Collections.shuffle(list)` | Randomly rearranges elements |
| `Collections.max(collection)` | Returns the maximum element |
| `Collections.min(collection)` | Returns the minimum element |
| `Collections.binarySearch(list, key)` | Searches a **sorted** list |
| `Collections.swap(list, i, j)` | Swaps two elements |

**Example:**

```java
ArrayList<Integer> list = new ArrayList<>(Arrays.asList(40, 10, 30, 20));

Collections.sort(list);
System.out.println(list);

Collections.reverse(list);
System.out.println(list);

System.out.println(Collections.max(list));
System.out.println(Collections.min(list));
```

**Output:**

```text
[10, 20, 30, 40]
[40, 30, 20, 10]
40
10
```

Practiced using static utility methods of the `Collections` class.

---

### 4. Iterator

#### a. `Iterable` Interface

`Iterable` is the root interface of `Collection`, in the `java.lang` package. It represents a group of objects that can be traversed one by one. It provides the `iterator()` method, which returns an `Iterator` object.

#### b. `Iterator` Interface

`Iterator` (a generic interface) is used to traverse collection elements sequentially.

| Method | Description |
|---|---|
| `boolean hasNext()` | Checks whether a next element exists |
| `E next()` | Returns the next element |
| `void remove()` | Removes the current element (the last one returned by `next()`) |

#### c. Attaching an Iterator Explicitly

Yes, an iterator can be attached explicitly by calling `iterator()` on a collection.

```java
ArrayList<String> names = new ArrayList<>();
names.add("Amit");
names.add("Neha");
names.add("Ravi");

Iterator<String> itr = names.iterator();

while (itr.hasNext()) {
    String name = itr.next();
    System.out.println(name);
}
```

**Output:**

```text
Amit
Neha
Ravi
```

#### d. For-each Loop Uses an Iterator Internally

The for-each loop internally uses an `Iterator` to traverse a collection.

```java
for (BankAccount acc : accounts) {
    if (acc instanceof CurrentAccount) {
        accounts.remove(acc);          // not safe
    }
}
```

The Java compiler converts it to something like this:

```java
Iterator<BankAccount> itr = accounts.iterator();

while (itr.hasNext()) {
    BankAccount acc = itr.next();

    if (acc instanceof CurrentAccount) {
        accounts.remove(acc);          // not safe
    }
}
```

#### e. When to Use for-each and When to Use Iterator

| For-each loop | Iterator |
|---|---|
| Simple traversal (read only) | Traversal with safe modification (remove) |
| Cleaner and shorter code | Explicit control over the cursor |
| Removing with `collection.remove()` is unsafe | Removing with `itr.remove()` is safe |

#### f. Cursor Difference Between for-each and Iterator

`accounts.remove(acc)`

- The collection is modified from outside the iterator.
- The iterator is unaware of the change.
- The cursor and the iterator's expected modification count are not updated.
- `ConcurrentModificationException` occurs.

`itr.remove()`

- The iterator itself modifies the collection.
- The cursor is updated safely.
- The internal state stays synchronized.
- No exception occurs.

**Example (safe removal):**

```java
ArrayList<Integer> list = new ArrayList<>(Arrays.asList(10, 20, 30, 40));

Iterator<Integer> itr = list.iterator();

while (itr.hasNext()) {
    if (itr.next() == 20) {
        itr.remove();                  // safe
    }
}

System.out.println(list);
```

**Output:**

```text
[10, 30, 40]
```

#### g. Why Removal Sometimes Throws an Exception and Sometimes Does Not

`ConcurrentModificationException` occurs when a collection is modified (not through the iterator) while an iteration is active and the iterator is used again afterwards. If the modification happens after the traversal is completed, or at a point where the loop is about to end, no exception occurs.

```java
// Case 1 : remove 20 inside for-each --> ConcurrentModificationException
ArrayList<Integer> list1 = new ArrayList<>(Arrays.asList(10, 20, 30, 40));
for (Integer i : list1) {
    if (i == 20) {
        list1.remove(i);               // next call to next() throws the exception
    }
}

// Case 2 : remove the second last element (30) --> no exception
ArrayList<Integer> list2 = new ArrayList<>(Arrays.asList(10, 20, 30, 40));
for (Integer i : list2) {
    if (i == 30) {
        list2.remove(i);               // hasNext() now returns false, so the loop ends
    }
}
System.out.println(list2);
```

**Output:**

```text
Exception in thread "main" java.util.ConcurrentModificationException   (Case 1)
[10, 20, 40]                                                           (Case 2)
```

**Explanation:**

- In Case 1, after removing `20`, the loop calls `next()` again. The iterator finds that the collection was modified behind its back and throws the exception.
- In Case 2, after removing the second last element, the size equals the cursor position. `hasNext()` returns `false`, `next()` is never called again, and so no check happens.
- This is why the behaviour looks inconsistent. Depending on it is a bad idea. Always use `itr.remove()` or `removeIf()` for safe removal.

Practiced traversing collections with `Iterator` and for-each, safe removal using `Iterator.remove()`, and understood `ConcurrentModificationException`.

---

## Learning Outcomes

- Understood what the Collection Framework is and why it is needed.
- Learned the differences between arrays and collections.
- Understood the hierarchy of the Collection Framework: `Iterable`, `Collection`, `List`, `Set`, `Queue` and `Map`.
- Learned the important methods of the `Collection` and `List` interfaces.
- Understood `ArrayList` characteristics, constructors and memory representation.
- Learned the purpose of the `Collections` utility class and its common methods.
- Understood `Iterable` and `Iterator`, and how the for-each loop uses an iterator internally.
- Learned how `ConcurrentModificationException` occurs and how to remove elements safely using `Iterator.remove()`.

## Repository Contents

- Collection Framework introduction programs.
- `ArrayList` programs (add, remove, get, set, constructors).
- `Collections` utility class programs.
- Iterator and for-each programs, including `ConcurrentModificationException` examples.
- Class notes and supporting learning materials.
