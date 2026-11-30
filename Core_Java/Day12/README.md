# Day 12 – Core Java

## Topics Covered

## 1. Sorting in Java

Sorting means arranging elements in a particular order, such as ascending, descending or alphabetical.

In the Collection Framework, sorting is mainly performed using the `Collections` class along with the `Comparable` and `Comparator` interfaces. Sorting improves searching and data management.

**Types of Sorting:**

| Natural Sorting | Custom Sorting |
|---|---|
| Default ascending order | Programmer-defined order |
| Uses `Comparable` | Uses `Comparator` |
| `compareTo()` method | `compare()` method |

**Key Points:**

- `Arrays.sort()` sorts arrays.
- `Collections.sort()` and `List.sort()` sort lists.
- Natural order is defined by `Comparable`.
- Custom order is defined by `Comparator`.
- A `Set` or `Map` has no `sort()` method. Use `TreeSet` or `TreeMap`, or copy the data into a list.

### a. Ways to Sort

| Method | Used For | Package |
|---|---|---|
| `Arrays.sort(array)` | Arrays of primitives or objects | `java.util` |
| `Collections.sort(list)` | List in natural order | `java.util` |
| `Collections.sort(list, comparator)` | List in custom order | `java.util` |
| `list.sort(comparator)` | List in custom order (Java 8+) | `java.util` |
| `stream.sorted()` | Sorted stream, source is not changed (Java 8+) | `java.util.stream` |

**Example:**

```java
int[] arr = {40, 10, 30, 20};
Arrays.sort(arr);
System.out.println(Arrays.toString(arr));

List<String> names = new ArrayList<>(Arrays.asList("Ravi", "Amit", "Neha"));
Collections.sort(names);
System.out.println(names);

names.sort(Collections.reverseOrder());
System.out.println(names);
```

**Output:**

```
[10, 20, 30, 40]
[Amit, Neha, Ravi]
[Ravi, Neha, Amit]
```

### b. Where Can `Collections.sort()` Be Used?

| Type | Allowed | How to Sort |
|---|---|---|
| `ArrayList`, `LinkedList`, `Vector` | Yes | `Collections.sort(list)` |
| `HashSet`, `LinkedHashSet` | No | Copy into a list, or create a `TreeSet` |
| `TreeSet` | No | Already sorted |
| `HashMap`, `LinkedHashMap` | No | Create a `TreeMap`, or sort the entries in a list |
| `TreeMap` | No | Already sorted by key |

## 2. Natural Ordering (Comparable Interface)

Natural ordering is the default ascending order of objects, defined by the class itself by overriding `compareTo()`. `Collections.sort()` and `Arrays.sort()` use it.

`Comparable<T>` is in the `java.lang` package. A class implements it to define its **natural (default) order**.

- Method: `int compareTo(T other)`
- `String` and wrapper classes such as `Integer`, `Double`, `Float`, `Long` and `Character` already implement it, so they can be sorted directly.
- A user-defined class must implement it to be sorted with `Collections.sort(list)`.

| Return Value | Meaning |
|---|---|
| Negative | Current object comes before the other |
| Zero | Both have the same order |
| Positive | Current object comes after the other |

**Example:**

```java
class BankAccount implements Comparable<BankAccount> {
    int accNo;
    String name;
    double balance;

    BankAccount(int accNo, String name, double balance) {
        this.accNo = accNo;
        this.name = name;
        this.balance = balance;
    }

    @Override
    public int compareTo(BankAccount other) {
        return Integer.compare(this.accNo, other.accNo);
    }

    @Override
    public String toString() {
        return accNo + "-" + name + "-" + balance;
    }
}
```

```java
List<BankAccount> accounts = new ArrayList<>();
accounts.add(new BankAccount(103, "Ravi", 5000));
accounts.add(new BankAccount(101, "Neha", 9000));
accounts.add(new BankAccount(102, "Amit", 5000));

Collections.sort(accounts);
System.out.println(accounts);
```

**Output:**

```
[101-Neha-9000.0, 102-Amit-5000.0, 103-Ravi-5000.0]
```

### a. How `Collections.sort(list)` Works for User-Defined Classes

1. The class implements `Comparable`.
2. `compareTo()` defines the natural order.
3. Sorting calls `compareTo()` internally to compare pairs of objects.
4. A positive result means the current object must be placed after the other.

To reverse the natural order, swap the objects inside `compareTo()`:

```text
return this.email.compareTo(other.email);    // ascending
return other.email.compareTo(this.email);    // descending
```

## 3. Custom Ordering (Comparator Interface)

Custom ordering means the programmer defines the sorting logic according to business requirements, for example sorting bank accounts by name. One class can have only **one natural ordering** but **many custom orderings**.

`Comparator<T>` is in the `java.util` package. It defines a **custom order** outside the class.

- Method: `int compare(T o1, T o2)`
- You can create many comparators for the same class.
- It is a functional interface, so a lambda can be used.

### a. Steps for Custom Sorting

1. Create a class that implements `Comparator`.
2. Override `compare(T o1, T o2)`.
3. Write the sorting logic inside `compare()`.
4. Create an object of the comparator.
5. Pass it to `Collections.sort(list, comparator)`.

### b. Using a Separate Class (Single-Level Sorting)

```java
class NameComparator implements Comparator<BankAccount> {
    @Override
    public int compare(BankAccount a, BankAccount b) {
        return a.name.compareTo(b.name);
    }
}
```

```java
accounts.sort(new NameComparator());
System.out.println(accounts);
```

**Output:**

```
[102-Amit-5000.0, 101-Neha-9000.0, 103-Ravi-5000.0]
```

### c. Using an Anonymous Inner Class

An anonymous inner class is a nameless class that is declared and instantiated in a single statement.

- It can extend a class or implement an interface.
- It is used when the logic is needed only once.
- No separate comparator class file has to be written.
- The compiler generates a class file such as `Main$1.class`.

```java
Collections.sort(accounts, new Comparator<BankAccount>() {
    @Override
    public int compare(BankAccount a, BankAccount b) {
        return Double.compare(a.balance, b.balance);     // balance ascending
    }
});                                                      // note the ); at the end
System.out.println(accounts);
```

**Output:**

```
[102-Amit-5000.0, 103-Ravi-5000.0, 101-Neha-9000.0]
```

Amit stays before Ravi because their balances are equal and the sort is stable.

### d. Multiple-Level Sorting (Anonymous Inner Class)

Sort by balance first. If balances are equal, sort by name in descending order.

```java
Comparator<BankAccount> comp = new Comparator<BankAccount>() {
    @Override
    public int compare(BankAccount a, BankAccount b) {
        int result = Double.compare(a.balance, b.balance);   // 1st level
        if (result == 0) {
            return b.name.compareTo(a.name);                 // 2nd level
        }
        return result;
    }
};
Collections.sort(accounts, comp);
System.out.println(accounts);
```

**Output:**

```
[103-Ravi-5000.0, 102-Amit-5000.0, 101-Neha-9000.0]
```

### e. Using Lambda Expressions (Java 8+)

```java
accounts.sort((a, b) -> Double.compare(b.balance, a.balance));   // balance descending
System.out.println(accounts);

Comparator<BankAccount> byBalance = Comparator.comparingDouble(a -> a.balance);
accounts.sort(byBalance.thenComparing(a -> a.name));             // balance, then name
System.out.println(accounts);
```

**Output:**

```
[101-Neha-9000.0, 103-Ravi-5000.0, 102-Amit-5000.0]
[102-Amit-5000.0, 103-Ravi-5000.0, 101-Neha-9000.0]
```

### f. Useful Comparator Methods

| Method | Description |
|---|---|
| `Comparator.comparing(keyExtractor)` | Sorts by a key |
| `comparingInt()`, `comparingDouble()` | Sorts by a primitive key without boxing |
| `thenComparing()` | Adds a second sorting condition |
| `reversed()` | Reverses the comparator |
| `Comparator.naturalOrder()` | Natural order |
| `Comparator.reverseOrder()` | Reverse natural order |
| `Comparator.nullsFirst(comparator)` | Places null values first |
| `Comparator.nullsLast(comparator)` | Places null values last |

## 4. Comparable vs Comparator

| Comparable | Comparator |
|---|---|
| `java.lang` package | `java.util` package |
| `compareTo(T o)` | `compare(T o1, T o2)` |
| Implemented by the class being sorted | Written separately (class or lambda) |
| One natural order | Many custom orders |
| Requires changing the class | Does not require changing the class |
| `Collections.sort(list)` | `Collections.sort(list, comparator)` |

### a. Three Ways to Write a Comparator

| Way | Reusable | Best Used When |
|---|---|---|
| Separate class | Yes | The same order is needed in many places |
| Anonymous inner class | Only through its reference | The logic is needed once (works before Java 8) |
| Lambda expression | Only through its reference | Short logic in Java 8+ |

## 5. Important Points

### a. Sorting Algorithms Used by Java (OpenJDK)

| Data | Algorithm | Stable |
|---|---|---|
| Primitive arrays | Dual-Pivot Quicksort | Stability does not matter for equal primitive values |
| Object arrays and lists | TimSort (merge sort + insertion sort) | Yes |

A **stable** sort keeps equal elements in their original relative order. Typical time complexity is O(n log n).

### b. Common Exceptions

| Situation | Exception |
|---|---|
| Objects do not implement `Comparable` and no comparator is given | `ClassCastException` (a compile error with `Collections.sort(list)`) |
| `null` element sorted in natural order | `NullPointerException` |
| Sorting an immutable list such as `List.of()` | `UnsupportedOperationException` |

### c. Common Mistakes

- Avoid `return a - b;` in a comparator because it can overflow. Use `Integer.compare(a, b)`.
- Do not cast a `double` difference to `int`. Use `Double.compare()`.
- `Collections.reverse()` only reverses the current order. It does not sort.
- `Collections.binarySearch()` needs a list already sorted in the same order.
- Primitive arrays cannot take a comparator. Use a wrapper array such as `Integer[]`.

## 6. Interview Questions

1. **What is the difference between `Comparable` and `Comparator`?**
   `Comparable` defines the natural order inside the class. `Comparator` defines custom orders outside it.
2. **What is the difference between `Arrays.sort()` and `Collections.sort()`?**
   The first sorts arrays and the second sorts lists.
3. **How do you sort a list in descending order?**
   `list.sort(Collections.reverseOrder());`
4. **Can a `HashMap` be sorted?**
   Not directly. Use a `TreeMap` to sort by key, or sort the entry set in a list.
5. **When do you use natural and custom ordering?**
   Natural ordering for a single default criterion. Custom ordering when different orders are needed.
6. **What is an anonymous inner class?**
   A nameless class declared and instantiated together, often used to supply a one-time `Comparator`.
7. **Must `compare()` return exactly -1, 0 or 1?**
   No. Any negative number, zero or any positive number is valid.
8. **How does `TreeSet` find duplicates?**
   It uses `compareTo()` or `compare()`. A result of zero means duplicate.

## Learning Outcomes

- Understood sorting of arrays and lists.
- Learned natural ordering using `Comparable`.
- Learned custom ordering using a separate class, an anonymous inner class and lambdas.
- Practiced single-level and multiple-level sorting.
- Understood the differences between `Comparable` and `Comparator`.
- Learned about stable sorting, common exceptions and common mistakes.

## Repository Contents

- Array and list sorting programs.
- `Comparable` programs.
- `Comparator` programs (separate class, anonymous inner class, lambda).
- Class notes and supporting learning materials.
