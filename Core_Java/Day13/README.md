# Day 13 – Core Java

## Topics Covered

## 1. Iterator

`Iterable` (`java.lang`) is the root interface of `Collection`. Its `iterator()` method returns an `Iterator`, which traverses elements sequentially.

| Method | Description |
|---|---|
| `boolean hasNext()` | Checks whether a next element exists |
| `E next()` | Returns the next element and moves the cursor |
| `void remove()` | Removes the last element returned by `next()` |

**Key Points:**

- It works with all `Collection` types.
- It moves only in the forward direction.
- It can remove elements, but cannot add or replace them.
- The for-each loop uses an iterator internally.
- `next()` throws `NoSuchElementException` when no element is left.
- `remove()` can be called only once after each `next()`, otherwise it throws `IllegalStateException`.

**Example:**

```java
List<Integer> numbers = new ArrayList<>(Arrays.asList(10, 20, 30, 40));
Iterator<Integer> itr = numbers.iterator();

while (itr.hasNext()) {
    if (itr.next() == 20) {
        itr.remove();                      // safe removal
    }
}
System.out.println(numbers);
```

**Output:**

```
[10, 30, 40]
```

### For-each Loop and Iterator

The for-each loop uses an iterator internally. This loop:

```text
for (BankAccount acc : accounts) {
    if (acc instanceof CurrentAccount) {
        accounts.remove(acc);              // not safe
    }
}
```

works like this:

```text
Iterator<BankAccount> itr = accounts.iterator();
while (itr.hasNext()) {
    BankAccount acc = itr.next();
    if (acc instanceof CurrentAccount) {
        accounts.remove(acc);              // not safe, use itr.remove()
    }
}
```

Use for-each for simple reading. Use `Iterator` to remove during traversal, and `ListIterator` to add or replace.

### a. Fail-Fast Iterators

The iterators of `ArrayList` and `LinkedList` are fail-fast. If the list is structurally modified during iteration, except through the iterator's own `remove()` (or `add()` in `ListIterator`), they throw `ConcurrentModificationException`.

| `list.remove(element)` during traversal | `itr.remove()` |
|---|---|
| Collection is modified from outside | Iterator modifies the collection |
| Iterator is unaware of the change | Cursor and expected modification count are updated |
| Usually throws `ConcurrentModificationException` | Safe |

- If traversal has already ended (for example, the method returned), removing afterwards is safe.
- Fail-fast behaviour is best-effort, so a program must not depend on it.
- In Java 8+, `list.removeIf(n -> n == 20);` is a short safe alternative.

### b. When Removal Does Not Cause an Exception

```text
public String closeAccount(int accNo) throws AccountNotFoundException {
    BankAccount acc = findAccount(accNo);  // traversal ends when this method returns
    accounts.remove(acc);                  // safe: the iterator is no longer used
    return "Account closed successfully";
}
```

`findAccount()` searches with a for-each loop and returns the match. Its iterator is not used again, so the later removal is safe.

## 2. ListIterator

`ListIterator<E>` extends `Iterator<E>`. It works only with lists and traverses in **both directions**.

| Method | Description |
|---|---|
| `hasNext()`, `next()` | Forward traversal |
| `hasPrevious()`, `previous()` | Backward traversal |
| `nextIndex()`, `previousIndex()` | Returns the index around the cursor |
| `add(E e)` | Inserts an element at the cursor |
| `set(E e)` | Replaces the last element returned by `next()` or `previous()` |
| `remove()` | Removes the last element returned |

`list.listIterator()` starts at the beginning. `list.listIterator(index)` starts at the given position.

**Example:**

```java
List<String> names = new ArrayList<>(Arrays.asList("Amit", "Neha", "Ravi"));
ListIterator<String> li = names.listIterator();

while (li.hasNext()) {
    String name = li.next();
    if (name.equals("Neha")) {
        li.set("Nisha");                   // replace
        li.add("Om");                      // insert after it
    }
}
System.out.println(names);

while (li.hasPrevious()) {
    System.out.print(li.previous() + " ");
}
System.out.println();
```

**Output:**

```
[Amit, Nisha, Om, Ravi]
Ravi Om Nisha Amit 
```

### a. Iterator vs ListIterator

| Iterator | ListIterator |
|---|---|
| All collections | Lists only |
| Forward only | Forward and backward |
| Remove | Add, replace and remove |
| No index methods | `nextIndex()`, `previousIndex()` |
| Obtained by `iterator()` | Obtained by `listIterator()` |

## 3. Queue Interface

`Queue` is a child interface of `Collection`. It holds elements for processing and generally follows **FIFO** (First In First Out): add at the tail, remove from the head.

**Key Points:**

- Used for scheduling and buffering.
- Allows duplicate elements.
- Common classes are `LinkedList`, `ArrayDeque` and `PriorityQueue`.
- `PriorityQueue` removes elements by priority (natural order or a `Comparator`), not by insertion order.
- `ArrayDeque` and `PriorityQueue` do not allow `null`.

| Operation | Throws Exception | Returns Special Value |
|---|---|---|
| Insert | `add(e)`: `IllegalStateException` if a bounded queue is full | `offer(e)`: `false` |
| Remove | `remove()`: `NoSuchElementException` if empty | `poll()`: `null` |
| Examine | `element()`: `NoSuchElementException` if empty | `peek()`: `null` |

**Example:**

```java
Queue<String> queue = new LinkedList<>();
queue.offer("A");
queue.offer("B");
queue.offer("C");

System.out.println(queue.peek());
System.out.println(queue.poll());
System.out.println(queue);

Queue<Integer> pq = new PriorityQueue<>(Arrays.asList(30, 10, 20));
System.out.println(pq.poll());
```

**Output:**

```
A
A
[B, C]
10
```

## 4. Deque Interface

`Deque` (Double Ended Queue) extends `Queue`. Elements can be inserted and removed at **both ends**. It can work as a queue (FIFO) or a stack (LIFO). It is pronounced "deck". "Dequeue" means removing an element from a queue.

| Operation | First (throws / special value) | Last (throws / special value) |
|---|---|---|
| Insert | `addFirst()` / `offerFirst()` | `addLast()` / `offerLast()` |
| Remove | `removeFirst()` / `pollFirst()` | `removeLast()` / `pollLast()` |
| Examine | `getFirst()` / `peekFirst()` | `getLast()` / `peekLast()` |

| Queue Method | Deque Equivalent |
|---|---|
| `add(e)` | `addLast(e)` |
| `offer(e)` | `offerLast(e)` |
| `remove()` | `removeFirst()` |
| `poll()` | `pollFirst()` |
| `element()` | `getFirst()` |
| `peek()` | `peekFirst()` |

| Stack Method | Deque Equivalent |
|---|---|
| `push(e)` | `addFirst(e)` |
| `pop()` | `removeFirst()` |
| `peek()` | `peekFirst()` |

`ArrayDeque` is generally preferred over the legacy `Stack` class.

**Example:**

```java
Deque<Integer> deque = new ArrayDeque<>();
deque.offerFirst(20);
deque.offerFirst(10);
deque.offerLast(30);
System.out.println(deque);
System.out.println(deque.pollFirst() + " " + deque.pollLast());

Deque<String> stack = new ArrayDeque<>();
stack.push("A");
stack.push("B");
System.out.println(stack.pop());
```

**Output:**

```
[10, 20, 30]
10 30
B
```

## 5. LinkedList

`java.util.LinkedList<E>` is a **doubly linked list** implementation of the `List` and `Deque` interfaces.

**Characteristics:**

- Maintains insertion order.
- Allows duplicate and `null` elements.
- Supports index-based operations.
- Dynamic in size. It has no capacity concept.
- Does not implement `RandomAccess` (`ArrayList` does), so it is a sequential access list.
- Not synchronized.
- Typical use: stack or queue.

`get(i)` starts searching from the beginning or the end, whichever is closer to the index.

### a. Singly vs Doubly Linked List

```
Singly:   head -> [1|next] -> [2|next] -> [3|null] <- tail

Doubly:   head -> [null|1|next] <-> [prev|2|next] <-> [prev|3|null] <- tail
```

| Singly Linked List | Doubly Linked List |
|---|---|
| Node holds data and next | Node holds previous, data and next |
| Forward traversal | Forward and backward traversal |
| Less memory | More memory |

### b. Constructors

| Constructor | Description |
|---|---|
| `LinkedList()` | Creates an empty list |
| `LinkedList(Collection<? extends E> c)` | Creates a list with the elements of a collection |

### c. Important Methods

It supports all `List` methods, plus these `Deque` methods:

| Method | Description |
|---|---|
| `addFirst(e)`, `addLast(e)` | Adds at the beginning or end |
| `getFirst()`, `getLast()` | Returns the first or last element |
| `removeFirst()`, `removeLast()` | Removes the first or last element |
| `offer(e)`, `poll()`, `peek()` | Queue operations |
| `push(e)`, `pop()` | Stack operations |
| `descendingIterator()` | Traverses from last to first |

**Example:**

```java
LinkedList<Integer> list = new LinkedList<>();
list.add(20);
list.addFirst(10);
list.addLast(30);
list.add(1, 15);
System.out.println(list);

System.out.println(list.getFirst() + " " + list.getLast());
list.removeFirst();
list.removeLast();
System.out.println(list);
```

**Output:**

```
[10, 15, 20, 30]
10 30
[15, 20]
```

## 6. ArrayList vs LinkedList

| Feature | ArrayList | LinkedList |
|---|---|---|
| Data structure | Resizable array | Doubly linked list |
| `get(index)` | O(1) | O(n) |
| Search by value | O(n) | O(n) |
| Add at end | O(1) amortized | O(1) |
| Add or remove at beginning | O(n) | O(1) |
| Add or remove by index in middle | O(n), shifting | O(n) to find, then O(1) to relink |
| Remove at end | O(1) | O(1) |
| Memory | Less | More (two references per node) |
| `RandomAccess` | Yes | No |
| Implements | `List` | `List`, `Deque` |

**Similarities:**

- Both implement `List` and maintain insertion order.
- Both are non-synchronized. Use `Collections.synchronizedList()` for synchronization.
- Both have fail-fast iterators.

**When to Use:**

- `ArrayList`: frequent reading and random access. It is the usual default choice.
- `LinkedList`: frequent addition or removal at the ends, or through an iterator.

## 7. Interview Questions

1. **Why is `ArrayList` faster for retrieval?**
   It accesses the array index directly. `LinkedList` must traverse nodes.
2. **Is insertion in a `LinkedList` always O(1)?**
   No. Only when the position is already known. Finding an index takes O(n).
3. **Can `Iterator` add elements?**
   No. Use `ListIterator`.
4. **Difference between `poll()` and `remove()`?**
   On an empty queue, `poll()` returns `null` and `remove()` throws an exception.
5. **Why should a `LinkedList` not be traversed using `get(i)`?**
   Each call traverses nodes, giving O(n²) in total. Use an iterator or for-each.

## Learning Outcomes

- Traversed collections using `Iterator` and `ListIterator`.
- Understood fail-fast behaviour and safe modification.
- Learned `Queue` and `Deque` operations.
- Understood the structure and methods of `LinkedList`.
- Compared `ArrayList` and `LinkedList`.

## Repository Contents

- `Iterator` and `ListIterator` programs.
- `Queue`, `PriorityQueue` and `Deque` programs.
- `LinkedList` programs.
- Class notes and supporting learning materials.
