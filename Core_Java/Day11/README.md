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
         +-----------------+------------------+
         |                 |                  |
        List              Set               Queue
         |                 |                  |
  +------+------+     +----+-----+       +----+------+
  |      |      |     |          |       |           |
ArrayList LinkedList Vector  HashSet  SortedSet   PriorityQueue
                              |          |
                        LinkedHashSet  TreeSet


            Map  (separate hierarchy, does not extend Collection)
             |
   +---------+-----------+
   |         |           |
HashMap   TreeMap   Hashtable
   |
LinkedHashMap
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

### 5. Sorting in the Collection Framework

**Sorting** means arranging collection elements in a particular order, such as ascending or descending. In the Collection Framework, sorting is done with the `Collections` class methods along with the `Comparable` and `Comparator` interfaces.

- `Collections.sort()` is used for sorting.
- `Comparable` provides natural ordering.
- `Comparator` provides custom ordering.
- `Collections.sort()` works only on `List` objects (`ArrayList`, `LinkedList`, `Vector`). It cannot be used directly with `HashSet`, `LinkedHashSet`, `TreeSet`, `HashMap`, `LinkedHashMap` or `TreeMap`.
- Sorting improves searching and data management.

**Types of sorting:**

| Natural Ordering | Custom Ordering |
|---|---|
| Default ascending order | Order defined by the programmer |
| Uses the `Comparable` interface | Uses the `Comparator` interface |
| `compareTo()` method | `compare()` method |
| Defined inside the class itself | Defined outside the class |
| A class can have only one natural ordering | A class can have many custom orderings |

#### a. Natural Ordering

Natural ordering is the default ascending sorting of objects, achieved with the `Comparable` interface and its `compareTo()` method.

- The class itself defines its natural ordering by overriding `compareTo()`.
- `Collections.sort()` and `Arrays.sort()` use `compareTo()` for natural ordering.

**How `Collections.sort(List<T> list)` works for user-defined classes:**

1. The user-defined class must implement `Comparable`.
2. `compareTo()` defines the natural ordering.
3. `Collections.sort()` internally calls `compareTo()`.
4. `compareTo()` returns:
   - `0` if the objects are equal
   - a negative value if the current object is smaller
   - a positive value if the current object is greater

**Wrapper classes:** `Integer`, `Double`, `Float`, `Long`, `Character` and `String` already implement `Comparable`, so `Collections.sort()` can sort them directly.

**Example:**

```java
class BankAccount implements Comparable<BankAccount> {

    private int accountNo;
    private String name;
    private double balance;

    public BankAccount(int accountNo, String name, double balance) {
        this.accountNo = accountNo;
        this.name = name;
        this.balance = balance;
    }

    public int getAccountNo() {
        return accountNo;
    }

    public String getName() {
        return name;
    }

    public double getBalance() {
        return balance;
    }

    @Override
    public int compareTo(BankAccount anotherAcc) {
        if (this.accountNo < anotherAcc.accountNo)
            return -1;
        if (this.accountNo > anotherAcc.accountNo)
            return 1;
        return 0;
    }

    @Override
    public String toString() {
        return "accountNo=" + accountNo + ", name=" + name + ", balance=" + balance;
    }
}
```

```java
ArrayList<BankAccount> accounts = new ArrayList<>();
accounts.add(new BankAccount(103, "Ravi", 5000));
accounts.add(new BankAccount(101, "Neha", 15000));
accounts.add(new BankAccount(102, "Amit", 8000));

Collections.sort(accounts);                  // natural ordering : by account number

for (BankAccount acc : accounts) {
    System.out.println(acc);
}
```

**Output:**

```text
accountNo=101, name=Neha, balance=15000.0
accountNo=102, name=Amit, balance=8000.0
accountNo=103, name=Ravi, balance=5000.0
```

**Descending natural order:** Swap the operands inside `compareTo()`.

```java
@Override
public int compareTo(Customer o) {
    // return this.email.compareTo(o.email);   // ascending order
    return o.email.compareTo(this.email);      // descending order
}
```

#### b. When to Use Natural Ordering and Custom Ordering

- Use natural ordering when objects have a single default sorting criterion.
- Use custom ordering when objects need to be sorted in different ways, based on business requirements.

Example: bank accounts are naturally sorted by account number. To sort them by name or by balance, use custom ordering.

#### c. Custom Ordering

Custom ordering is a sorting mechanism where the programmer defines the sorting logic according to business requirements. It is achieved with the `Comparator` interface and its `compare()` method.

**Steps for custom ordering:**

1. Create a class that implements the `Comparator` interface.
2. Override the `compare(T o1, T o2)` method.
3. Write the custom sorting logic inside `compare()`.
4. Create an object of the comparator class.
5. Pass the comparator object to `Collections.sort(list, comparator)`.
6. The list is sorted according to the custom logic.

**Example: separate comparator class (sort by name)**

```java
class NameComparator implements Comparator<BankAccount> {

    @Override
    public int compare(BankAccount a1, BankAccount a2) {
        return a1.getName().compareTo(a2.getName());
    }
}
```

```java
Collections.sort(accounts, new NameComparator());

for (BankAccount acc : accounts) {
    System.out.println(acc);
}
```

**Output:**

```text
accountNo=102, name=Amit, balance=8000.0
accountNo=101, name=Neha, balance=15000.0
accountNo=103, name=Ravi, balance=5000.0
```

#### d. Custom Sorting Using an Anonymous Inner Class

Instead of writing a separate comparator class, the comparator can be written as an **anonymous inner class**. The class definition is embedded in a single statement, so no named class is needed. This is useful when the comparator is needed only once.

**Syntax:**

```java
Collections.sort(list, new Comparator<ClassName>() {

    @Override
    public int compare(ClassName o1, ClassName o2) {
        // custom sorting logic
    }
});
```

**Example 1: sort by name (ascending)**

```java
Collections.sort(accounts, new Comparator<BankAccount>() {

    @Override
    public int compare(BankAccount a1, BankAccount a2) {
        return a1.getName().compareTo(a2.getName());
    }
});

for (BankAccount acc : accounts) {
    System.out.println(acc);
}
```

**Output:**

```text
accountNo=102, name=Amit, balance=8000.0
accountNo=101, name=Neha, balance=15000.0
accountNo=103, name=Ravi, balance=5000.0
```

**Example 2: sort by balance (descending)**

```java
Collections.sort(accounts, new Comparator<BankAccount>() {

    @Override
    public int compare(BankAccount a1, BankAccount a2) {
        return Double.compare(a2.getBalance(), a1.getBalance());   // operands swapped : descending
    }
});

for (BankAccount acc : accounts) {
    System.out.println(acc);
}
```

**Output:**

```text
accountNo=101, name=Neha, balance=15000.0
accountNo=102, name=Amit, balance=8000.0
accountNo=103, name=Ravi, balance=5000.0
```

**Explanation:**

- `new Comparator<BankAccount>() { ... }` creates an object of a nameless class that implements `Comparator`.
- The `compare()` method contains the custom sorting logic.
- The comparator object is passed directly to `Collections.sort(list, comparator)`.
- The same list can be sorted in many different ways by passing different comparators.
- Swapping the two operands changes ascending order to descending order.

> **Tip:** In modern Java, the same comparator can be written more briefly using a lambda expression, for example `Collections.sort(accounts, (a1, a2) -> a1.getName().compareTo(a2.getName()));`

#### Comparable vs Comparator

| Comparable | Comparator |
|---|---|
| Natural ordering | Custom ordering |
| `compareTo(T o)` method | `compare(T o1, T o2)` method |
| Package `java.lang` | Package `java.util` |
| Implemented by the class whose objects are sorted | Implemented by a separate class or an anonymous inner class |
| Changes the original class | Does not change the original class |
| Only one sorting sequence | Many sorting sequences |
| Used as `Collections.sort(list)` | Used as `Collections.sort(list, comparator)` |

Practiced natural sorting with `Comparable`, custom sorting with `Comparator`, and writing comparators as separate classes and as anonymous inner classes.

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
- Learned natural ordering using `Comparable` and `compareTo()`.
- Learned custom ordering using `Comparator` and `compare()`.
- Practiced custom sorting with a separate comparator class and with an anonymous inner class.

## Repository Contents

- Collection Framework introduction programs.
- `ArrayList` programs (add, remove, get, set, constructors).
- `Collections` utility class programs.
- Iterator and for-each programs, including `ConcurrentModificationException` examples.
- Natural sorting programs using `Comparable`.
- Custom sorting programs using `Comparator` (separate class and anonymous inner class).
- Class notes and supporting learning materials.
