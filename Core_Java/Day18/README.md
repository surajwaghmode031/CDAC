# Day 18 – Core Java (Multithreading)

## Topics Covered

1. Multitasking, Process vs Thread
2. How to Create Your Own Threads
3. Thread Related API
4. Thread State Transitions
5. Other Important Points (main thread, daemon thread, interrupt, thread safety)
6. Interview Questions

---

## 1. Multitasking, Process vs Thread

**Multitasking** means performing more than one task at the same time (or appearing to).

| Type | Unit of work | Weight |
|---|---|---|
| Process based multitasking | A **process** (a program in execution) | Heavyweight |
| Thread based multitasking | A **thread** (a path of execution inside a process) | Lightweight |

A **process** is a program in execution. Every process gets its own memory space from the operating system.

A **thread** is the smallest unit of execution inside a process. A process can contain many threads, and all of them run **within the same process**.

```
                     PROCESS  (one JVM = one process)
   +-----------------------------------------------------------+
   |   Code (method area)        Heap  (objects, shared)       |
   |   ------------------        -------------------------     |
   |      shared by all threads  shared by all threads         |
   |                                                           |
   |   Thread 1          Thread 2          Thread 3            |
   |   +--------+        +--------+        +--------+          |
   |   | Stack  |        | Stack  |        | Stack  |   each thread has its own |
   |   | PC reg |        | PC reg |        | PC reg |   stack and program counter |
   |   +--------+        +--------+        +--------+          |
   +-----------------------------------------------------------+
```

### a. Process vs Thread

| Feature | Process | Thread |
|---|---|---|
| Definition | A program in execution | A path of execution inside a process |
| Weight | Heavyweight | Lightweight |
| Memory | Has its **own** separate memory (address space) | **Shares** the heap and code of its process. Has its own **stack** and program counter |
| Creation cost | High | Low |
| Context switch | Expensive | Cheaper |
| Communication | Needs inter-process communication (pipes, sockets, files) | Uses shared objects in the heap (needs synchronization) |
| Isolation | One process crash does not affect another | An uncaught problem in one thread can affect the whole process (for example `OutOfMemoryError`) |
| Example | Running Eclipse and Chrome together | Many tasks inside Eclipse: editor, compiler, auto-save |

### b. Important points

- Each time you run a Java program, a **new JVM** (a new process) starts. Inside it there is always **one main thread**, plus JVM system threads (garbage collector and others).
- **Concurrency**: many tasks make progress in overlapping time (on a single CPU they are switched quickly). **Parallelism**: tasks run at the very same moment on different CPU cores.
- **Context switch**: the CPU stops one thread, saves its state and runs another one.
- **Advantages of multithreading:** better CPU use, responsive applications (UI stays active), higher throughput, simple modelling of independent tasks.
- **Disadvantages:** complex code, **race conditions**, **deadlock**, harder debugging, and output that is not repeatable.
- The scheduling of threads is done by the **thread scheduler** of the underlying operating system. The programmer cannot control the exact order.

---

## 2. How to Create Your Own Threads

Threads are created and managed by the programmer, in these ways:

1. **`extends Thread`** scenario
2. **`implements Runnable`** interface scenario
3. **`java.util.concurrent` Executor framework**: enables **automatic creation and management** of threads (thread pools)

(Lambda expression and anonymous class are just shorter ways of writing the Runnable scenario.)

### a. Way 1: `extends Thread`

Steps:

1. Create a class that extends `java.lang.Thread`.
2. **Override `run()`** and put the thread's execution logic (business logic, B.L) in it.
3. Create the object. The thread is now in the **NEW** state.
4. Call **`start()`**. The thread moves to the **RUNNABLE** state and the JVM calls `run()` in a new call stack.

File: `thrds1/MyThread.java`

```java
package thrds1;

public class MyThread extends Thread {

    public MyThread(String name) {
        super(name);          // state : NEW
        start();              // state : RUNNABLE
    }

    @Override
    public void run() {
        System.out.println(getName() + " strted");
        try {
            // B.L : for loop
            for (int i = 0; i < 3; i++) {
                System.out.println(getName() + " exec # " + i);
                Thread.sleep(500);                     // BLOCKED (timed waiting)
            }
        } catch (Exception e) {
            System.out.println(getName() + " err " + e);
        }
        System.out.println(getName() + " over");
    }
}
```

File: `thrds1/Tester.java`

```java
package thrds1;

import static java.lang.Thread.*;

public class Tester {

    public static void main(String[] args) throws InterruptedException {
        System.out.println("main thrd's details " + currentThread());

        // 1 main thread : the parent thread, used to create the child threads
        MyThread t1 = new MyThread("one");
        MyThread t2 = new MyThread("two");              // 1 main + 2 child threads

        // delay loop to simulate main's B.L
        for (int i = 0; i < 4; i++) {
            System.out.println(currentThread().getName() + " exec # " + i);
            Thread.sleep(1000);                         // main is BLOCKED on sleep
        }
        System.out.println(t1.isAlive() + " " + t2.isAlive());

        try {
            t1.start();                                 // dead thread can't be restarted!
        } catch (IllegalThreadStateException e) {
            System.out.println("restart : " + e);
        }
        System.out.println("main over....");
    }
}
```

Sample output (the **order of lines can differ** on every run, because the scheduler decides which thread runs):

```
main thrd's details Thread[#1,main,5,main]
two strted
one strted
one exec # 0
main exec # 0
two exec # 0
one exec # 1
two exec # 1
main exec # 1
one exec # 2
two exec # 2
one over
two over
main exec # 2
main exec # 3
false false
restart : java.lang.IllegalThreadStateException
main over....
```

Explanation:

- `main` is the **parent thread**. `one` and `two` are **child threads**. The three of them run **at the same time**, so their lines are mixed.
- The main thread prints `Thread[#1,main,5,main]`, that is: thread id, name, priority and thread group. (In Java 11 the same line is `Thread[main,5,main]`, without the id.)
- After the main loop (4 seconds) the children (1.5 seconds) are already finished, so `isAlive()` prints `false false`. If the main loop were shorter than the children's work, it would print `true true`. **The answer depends on the timing.**
- `t1.start()` the second time throws `IllegalThreadStateException`: a thread that has already been started (running or dead) can never be started again. In this class `start()` is already called in the constructor.

Why does the JVM not stop when `main` ends? It keeps running until **all non-daemon (user) threads** are finished:

```java
MyThread2 t1 = new MyThread2("one");           // sleeps 10 x 500 ms
// main : 10 x 200 ms sleep loop = 2 s
System.out.println(t1.isAlive());              // true  (the child still needs ~3 more seconds)
System.out.println("main over....");

// output :
// true true
// main over....
// one over
// four over          <- printed after main is over : the JVM waits for the user threads
```

> **Note about starting a thread in the constructor:** `start()` inside the constructor is done in the class demo for short code. It is **not good practice**, because the thread may start before the object is fully constructed (a subclass field may still be unset). The better approach is to create the object and call `start()` from outside, as in `new MyThread("one").start();`.

#### What if `run()` is not overridden?

```java
class EmptyThread extends Thread { }          // no error

EmptyThread e = new EmptyThread();
e.start();                                     // runs the blank run() of Thread and finishes at once
System.out.println(e.getState());              // TERMINATED (after it is over)
```

`Thread` already has a (blank) implementation of `run()`. So no compile error occurs, but it is a **do nothing thread (no B.L)**. You **MUST override `run()`** to specify the business logic.

#### `start()` vs `run()`

```java
Thread t = new Thread(() -> System.out.println("body executed by : "
                + Thread.currentThread().getName()), "worker");
t.run();       // plain method call : no new thread, executed by main
t.start();     // new call stack : executed by the new thread "worker"
```

Output:

```
body executed by : main
body executed by : worker
```

Calling `run()` directly does **not** create a thread. It runs like any other method, in the caller's thread. Only `start()` creates a new thread.

### b. Way 2: `implements Runnable`

`java.lang.Runnable` is a **functional interface** (it existed even before Java 8) with one abstract method, `public void run()`.

```java
public class MyRunnableTask implements Runnable {

    @Override
    public void run() {
        System.out.println(Thread.currentThread().getName() + " running MyRunnableTask");
    }
}
```

What if the class does **not** implement `run()`? The compiler gives an error (`MyRunnableTask is not abstract and does not override abstract method run() in Runnable`).

A `Runnable` is **only the task**. It is not a thread. To run it, hand it to a `Thread`:

```java
Thread r1 = new Thread(new MyRunnableTask(), "r1");      // NEW
r1.start();                                              // RUNNABLE
```

Output:

```
r1 running MyRunnableTask
```

Steps: implement `Runnable` and override `run()`, create the task object, pass it to the `Thread` constructor, call `start()`.

### c. Lambda and anonymous class (Runnable written shorter)

Because `Runnable` is a functional interface, a lambda can be used:

```java
// lambda
Thread l1 = new Thread(() -> System.out.println(
        Thread.currentThread().getName() + " running lambda"), "lam");
l1.start();

// anonymous inner class
Thread a1 = new Thread(new Runnable() {
    @Override
    public void run() {
        System.out.println(Thread.currentThread().getName() + " running anonymous class");
    }
}, "anon");
a1.start();
```

Output:

```
lam running lambda
anon running anonymous class
```

### d. Way 3: Executor framework (`java.util.concurrent`)

Creating a new `Thread` for every task is costly. The **Executor framework** manages a **pool of threads**: threads are created automatically, **reused** for many tasks, and shut down in an orderly way.

| Type | Purpose |
|---|---|
| `Executor` / `ExecutorService` | Runs submitted tasks (`execute()`, `submit()`, `shutdown()`) |
| `Executors` | Factory: `newFixedThreadPool(n)`, `newCachedThreadPool()`, `newSingleThreadExecutor()`, `newScheduledThreadPool(n)` |
| `Callable<V>` | Like `Runnable`, but **returns a result** and can throw a checked exception: `V call() throws Exception` |
| `Future<V>` | Handle to the result: `get()` waits for the result, `isDone()`, `cancel()` |

```java
ExecutorService pool = Executors.newFixedThreadPool(3);      // 3 worker threads for 5 tasks

List<Future<Integer>> results = new ArrayList<>();
for (int i = 1; i <= 5; i++) {
    final int n = i;
    results.add(pool.submit(() -> n * n));                   // Callable : returns the square
}
for (Future<Integer> f : results)
    System.out.print(f.get() + " ");                         // get() waits until the result is ready
System.out.println();

pool.execute(() -> System.out.println(Thread.currentThread().getName()));   // pool-1-thread-N
pool.shutdown();                                             // no new tasks; finish the submitted ones
System.out.println(pool.awaitTermination(5, TimeUnit.SECONDS));
```

Output:

```
1 4 9 16 25
pool-1-thread-1
true
```

(Which pool thread runs the last task can differ.) Always call `shutdown()`, otherwise the non-daemon pool threads keep the JVM alive.

### e. `extends Thread` vs `implements Runnable`

| Point | `extends Thread` | `implements Runnable` |
|---|---|---|
| Inheritance | Uses up the single super class, so the class cannot extend anything else | The class can still extend another class |
| Design | Task and thread are **mixed** in one class | **Task** (what to run) is separate from the **thread** (how to run) |
| Reuse | One object = one thread (a thread cannot be started twice) | The same task object can be given to **many threads** |
| Lambda | Not possible | Possible (functional interface) |
| Thread pool | Cannot be submitted to an executor in a clean way | Works directly with `Executor` |
| Access to `Thread` methods | Directly (`getName()`, `setPriority()`) | Through `Thread.currentThread()` |
| Preferred | Rarely | **Yes** (and the Executor framework for real applications) |

---

## 3. Thread Related API

### a. Starting point

1. **`java.lang.Runnable`**: functional interface, SAM: `public void run()`. The programmer **MUST override `run()`** to supply the thread's execution logic (B.L).
2. **`java.lang.Thread`**: a **class** that implements `Runnable`. It has an implementation of `run()` in a **blank** manner.

```
              java.lang.Runnable  (i/f)         SAM : public void run()
                     ^
                     |  implements
              java.lang.Thread    (concrete class)  run() : blank logic
                     ^
                     |  extends
                MyThread                          overrides run()
```

### b. Constructors of the `Thread` class

| Scenario | Constructor | Description |
|---|---|---|
| `extends` | `Thread()` | Creates a new **un-named** thread |
| `extends` | `Thread(String name)` | Creates a new **named** thread |
| `implements` | `Thread(Runnable instance)` | Creates a new un-named thread |
| `implements` | `Thread(Runnable instance, String name)` | Creates a new named thread |

An un-named thread gets a name like `Thread-0`, `Thread-1`.... There are other constructors with a `ThreadGroup`.

### c. Methods of the `Thread` class

| # | Method | Description |
|---|---|---|
| 1 | `public void start()` | Causes the transition from **NEW to RUNNABLE**. Throws `IllegalThreadStateException` if the thread is already runnable or dead |
| 2 | `public static void yield()` | Requests the underlying native scheduler to **release the CPU** and the thread enters the **ready pool**. Use case: **cooperative multitasking** (to allow lesser priority threads to access the processor). It is only a hint |
| 3 | `public void setName(String nm)` | Sets the thread name |
| 4 | `public String getName()` | Returns the thread name |
| 5 | `public void setPriority(int prio)` | Sets the priority. Scale **1 to 10**. Constants: `MIN_PRIORITY = 1`, `NORM_PRIORITY = 5`, `MAX_PRIORITY = 10` |
| 6 | `public static Thread currentThread()` | Returns the **invoker (current) thread** reference |
| 7 | `public String toString()` | Overrides `Object`'s method. Returns the thread name, priority and name of the thread group |
| 8 | `public static void sleep(long ms) throws InterruptedException` | **Blocks the invoker thread** for the specified milliseconds |
| 9 | `public void join() throws InterruptedException` | **Blocking method.** Causes the invoker thread to block till the specified thread gets over |

More important methods (not in the class notes):

| Method | Description |
|---|---|
| `public void run()` | The thread's logic. Never call it directly to start a thread |
| `public final boolean isAlive()` | `true` after `start()` and until the thread is dead |
| `public final void join(long ms)` | Waits at most `ms` milliseconds for the thread to die |
| `public void interrupt()` | Sets the interrupt flag of the thread. A thread that is sleeping or waiting gets an `InterruptedException` |
| `public boolean isInterrupted()` | Tests the interrupt flag (does not clear it) |
| `public static boolean interrupted()` | Tests and **clears** the interrupt flag of the current thread |
| `public final void setDaemon(boolean on)` / `isDaemon()` | Marks a thread as a daemon (background) thread. Must be called **before** `start()` |
| `public Thread.State getState()` | Returns the current state: `NEW`, `RUNNABLE`, `BLOCKED`, `WAITING`, `TIMED_WAITING`, `TERMINATED` |
| `public long threadId()` | Unique id of the thread (`getId()` before Java 19, now deprecated) |
| `public static void onSpinWait()` | Hint for busy-wait loops |
| `public void setUncaughtExceptionHandler(...)` | Handles an exception that ends the thread |
| `Object.wait()`, `notify()`, `notifyAll()` | Thread communication, called on a **lock object** inside a `synchronized` block |

### d. Example: thread details, name, priority

```java
Thread m = Thread.currentThread();
System.out.println(m);
System.out.println(m.getName() + " " + m.getPriority() + " " + m.getThreadGroup().getName() + " " + m.isDaemon());
System.out.println(Thread.MIN_PRIORITY + " " + Thread.NORM_PRIORITY + " " + Thread.MAX_PRIORITY);

Thread t = new Thread(() -> {}, "child");
System.out.println("child priority " + t.getPriority());
t.setPriority(Thread.MAX_PRIORITY);
System.out.println("after set " + t.getPriority());
try { t.setPriority(11); } catch (IllegalArgumentException e) { System.out.println("setPriority(11) : " + e); }

Thread p = new Thread(() -> {
    Thread c = new Thread(() -> {});
    System.out.println("inherited priority " + c.getPriority() + ", daemon " + c.isDaemon());
});
p.setPriority(8);
p.start(); p.join();

t.setName("renamed");
System.out.println(t.getName());
System.out.println(t.isAlive() + " " + t.getState());     // before start
t.start(); t.join();
System.out.println(t.isAlive() + " " + t.getState());     // after it is over
try { t.start(); } catch (IllegalThreadStateException e) { System.out.println("second start : " + e); }
```

Output:

```
Thread[#1,main,5,main]
main 5 main false
1 5 10
child priority 5
after set 10
setPriority(11) : java.lang.IllegalArgumentException
inherited priority 8, daemon false
renamed
false NEW
false TERMINATED
second start : java.lang.IllegalThreadStateException
```

Points about priority:

- Default priority is **5** (`NORM_PRIORITY`). A new thread **inherits the priority and the daemon status of the thread that creates it** (the child created inside priority 8 thread got 8).
- A value outside 1 to 10 throws `IllegalArgumentException`.
- Priority is only a **hint** to the scheduler. A higher priority thread does **not guarantee** that it runs first. Never use priority for correct program logic.

### e. `sleep()`

```java
Thread.sleep(500);        // current thread : RUNNING -> TIMED_WAITING (blocked) for about 500 ms
```

- It is `static`: it always puts the **current** thread to sleep, whichever thread object it is called on.
- It throws the checked **`InterruptedException`**, so it needs `try-catch` or `throws`.
- It **does not release any lock** that the thread holds.
- After the time is over, the thread does not run at once. It goes back to the ready pool and waits for the scheduler.

### f. `join()`

The invoker thread waits until the specified thread is dead.

```java
Thread a = new Thread(() -> { try { Thread.sleep(800); } catch (Exception e) {} System.out.println("a over"); }, "a");
Thread b = new Thread(() -> { try { Thread.sleep(300); } catch (Exception e) {} System.out.println("b over"); }, "b");
a.start(); b.start();
System.out.println("main waits...");
a.join();          // main : BLOCKED till a is over
b.join();
System.out.println("main continues after a and b are dead");
```

Output:

```
main waits...
b over
a over
main continues after a and b are dead
```

`b` finishes first (300 ms), but `main` continues only after **both** are dead. Without `join()` the line `main continues ...` could be printed before the others.

`join(long ms)` waits for at most `ms`:

```java
Thread c = new Thread(() -> { try { Thread.sleep(1500); } catch (Exception e) {} }, "c");
c.start();
c.join(200);
System.out.println("after join(200), c alive : " + c.isAlive());     // true
```

Typical use: the main thread starts many worker threads and uses `join()` to wait for all of them before printing the final result.

### g. `yield()`

```java
Thread.yield();      // hint : "I am willing to give up the CPU now"
```

The current thread goes from running to the **ready pool**. The scheduler may immediately select the same thread again, so the behaviour is **not guaranteed** and cannot be tested reliably. Use case: cooperative multitasking.

### h. `interrupt()`

```java
Thread s = new Thread(() -> {
    try {
        Thread.sleep(10000);
    } catch (InterruptedException e) {
        System.out.println("sleep interrupted : " + e.getMessage()
                + ", flag now " + Thread.currentThread().isInterrupted());
    }
});
s.start();
Thread.sleep(200);
s.interrupt();            // wakes the sleeping thread
s.join();
```

Output:

```
sleep interrupted : sleep interrupted, flag now false
```

When a thread blocked in `sleep()`, `wait()` or `join()` is interrupted, it gets an `InterruptedException` and the interrupt flag is **cleared**. A long running loop should check `Thread.currentThread().isInterrupted()` and end cleanly. Never swallow `InterruptedException` silently. Either stop the work or call `Thread.currentThread().interrupt()` again.

> `Thread.stop()`, `suspend()` and `resume()` are **deprecated** and unsafe. Use `interrupt()` and a stop flag.

---

## 4. Thread State Transitions

### a. State diagram (from the class notes)

```
  Doesn't exist
       |
       |  new MyThread(...) / new Thread(runnable)
       |  (program managed: 1. extends Thread, 2. implements Runnable,
       |   3. java.util.concurrent Executor framework : auto creation and management of threads)
       v
  New Thread
       |
       |  start()
       v
 +-------------------------------- RUNNABLE ---------------------------------+
 |                                                                            |
 |   +------------------------------+                                         |
 |   | Ready-to-run                 |<------------------------+               |
 |   | (pool, priority queue)       |                         |               |
 |   +--------------+---------------+                         |               |
 |                  |                                         |               |
 |                  | scheduler selects the thread            | yield()       |
 |                  v                                         |               |
 |   +------------------------------+-------------------------+               |
 |   | Running                      |                                         |
 |   | run() : B.L of the thread    |                                         |
 |   | is executed                  |                                         |
 |   +--------------+---------------+                                         |
 +------------------|----------------------------------|----------------------+
                    |                                  |
        run() returns                          sleep / join / lock / i/o / wait
                    |                                  |
                    v                                  v
             Dead Thread                         BLOCKED state
   (dead threads can't be restarted,                   |
    otherwise IllegalThreadStateException)             | un-blocking trigger
                                                       | (goes back to the Ready-to-run pool)
                                                       +--------> Ready-to-run

   BLOCKED state : 1. sleep
                   2. join (waiting for a thread to finish exec)
                   3. blocked on monitor (lock) : trying to access a locked shared resource
                   4. blocked on i/o
                   5. blocked on wait (signal)
```

Steps:

1. **Doesn't exist**: no thread object yet.
2. **New Thread**: the object is created (`new MyThread()`, `new Thread(runnable)`). It is only an object, no thread of execution yet.
3. `start()` moves it to **RUNNABLE**. RUNNABLE includes two sub-states:
   - **Ready-to-run**: waiting in the pool (priority queue) for the scheduler to give it the CPU.
   - **Running**: `run()`, that is the business logic, is being executed.
4. A running thread can go back to ready-to-run by **`yield()`** (or when its time slice ends).
5. A running thread can become **BLOCKED** (cannot run even if the CPU is free):
   1. `sleep()`
   2. `join()`: waiting for another thread to finish
   3. blocked on a **monitor (lock)**: trying to access a locked shared resource
   4. blocked on **I/O**
   5. blocked on **`wait()`** (waiting for a signal)
6. When the blocking condition is over (the **un-blocking trigger**: sleep time over, joined thread dead, lock acquired, `notify()` received, I/O ready), the thread does **not** run directly. It returns to the **ready-to-run pool**.
7. When `run()` returns (or ends with an uncaught exception), the thread is **dead**. A dead thread **cannot be restarted**. Calling `start()` again throws **`IllegalThreadStateException`**.

### b. The states in `java.lang.Thread.State`

```java
public enum Thread.State { NEW, RUNNABLE, BLOCKED, WAITING, TIMED_WAITING, TERMINATED }
```

| Java state | Meaning | Notes diagram | How the thread gets there |
|---|---|---|---|
| `NEW` | Created, `start()` not yet called | New Thread | `new Thread(...)` |
| `RUNNABLE` | Ready to run **or** running. The JVM does not separate the two | Ready-to-run + Running | `start()`, un-blocking trigger, `yield()` |
| `BLOCKED` | Waiting to **enter a `synchronized` block/method** (monitor lock held by another thread) | Blocked on monitor | Trying to enter a locked `synchronized` region |
| `WAITING` | Waiting **without a time limit** for another thread's action | Blocked on join / wait | `Object.wait()`, `join()`, `LockSupport.park()` |
| `TIMED_WAITING` | Waiting for a **fixed time** | Blocked on sleep | `sleep(ms)`, `join(ms)`, `wait(ms)` |
| `TERMINATED` | `run()` has finished | Dead thread | `run()` returns or throws |

A thread that is blocked on **I/O** (reading a socket or file) is reported by `getState()` as `RUNNABLE`.

### c. Example: observing the states

```java
public class StateDemo {
    static final Object lock = new Object();

    public static void main(String[] args) throws Exception {
        Thread t = new Thread(() -> {
            try { Thread.sleep(600); } catch (InterruptedException e) {}
        });
        System.out.println("1 before start      : " + t.getState());
        t.start();
        System.out.println("2 right after start : " + t.getState());
        Thread.sleep(200);
        System.out.println("3 inside sleep()    : " + t.getState());
        t.join();
        System.out.println("4 after run() ends  : " + t.getState());

        // WAITING : wait() without timeout
        Thread w = new Thread(() -> { synchronized (lock) { try { lock.wait(); } catch (InterruptedException e) {} } });
        w.start(); Thread.sleep(200);
        System.out.println("5 inside wait()     : " + w.getState());
        synchronized (lock) { lock.notify(); }          // un-blocking trigger
        w.join();

        // BLOCKED : waiting for a monitor
        Thread holder  = new Thread(() -> { synchronized (lock) { try { Thread.sleep(700); } catch (InterruptedException e) {} } });
        Thread blocked = new Thread(() -> { synchronized (lock) { } });
        holder.start(); Thread.sleep(150);
        blocked.start(); Thread.sleep(150);
        System.out.println("6 waiting for lock  : " + blocked.getState());
        holder.join(); blocked.join();
        System.out.println("7 blocked finished  : " + blocked.getState());

        // main thread inside join() as seen by another thread
        Thread target = new Thread(() -> { try { Thread.sleep(500); } catch (InterruptedException e) {} });
        Thread mainRef = Thread.currentThread();
        Thread watcher = new Thread(() -> {
            try { Thread.sleep(200); } catch (InterruptedException e) {}
            System.out.println("8 main is in join() : " + mainRef.getState());
        });
        target.start(); watcher.start();
        target.join();
        watcher.join();
    }
}
```

Output:

```
1 before start      : NEW
2 right after start : RUNNABLE
3 inside sleep()    : TIMED_WAITING
4 after run() ends  : TERMINATED
5 inside wait()     : WAITING
6 waiting for lock  : BLOCKED
7 blocked finished  : TERMINATED
8 main is in join() : WAITING
```

Explanation:

- Line 2: right after `start()` the thread is RUNNABLE (ready, maybe already running).
- Line 3: `sleep(ms)` gives `TIMED_WAITING`, the "blocked on sleep" of the notes.
- Line 5: `wait()` gives `WAITING`. It leaves that state when `notify()` is called (un-blocking trigger).
- Line 6: the second thread cannot enter `synchronized (lock)` while `holder` owns the lock, so it is `BLOCKED`.
- Line 8: `join()` without a timeout gives `WAITING`.

### d. Thread lifecycle summary table

| From | Event | To |
|---|---|---|
| NEW | `start()` | RUNNABLE (ready-to-run) |
| Ready-to-run | Scheduler selects the thread | RUNNABLE (running) |
| Running | `yield()` / time slice over | Ready-to-run |
| Running | `sleep(ms)`, `join(ms)`, `wait(ms)` | TIMED_WAITING |
| Running | `join()`, `wait()` | WAITING |
| Running | Enters a locked `synchronized` region | BLOCKED |
| TIMED_WAITING | Time over / interrupt | Ready-to-run |
| WAITING | `notify()`, `notifyAll()`, joined thread dead, interrupt | Ready-to-run (may first be BLOCKED while it re-acquires the lock) |
| BLOCKED | Lock becomes free and is acquired | Ready-to-run |
| Running | `run()` returns / uncaught exception | TERMINATED (dead) |
| TERMINATED | `start()` again | `IllegalThreadStateException` |

---

## 5. Other Important Points

### a. Main thread

- When a Java program starts, the JVM creates one thread called **`main`**, with priority 5, in thread group `main`. It runs `public static void main(String[] args)`.
- Other threads created by `main` are its **child threads**. The program ends when all **non-daemon** threads are over (including `main`).
- `Thread.currentThread()` gives the thread that executes the current code. Inside `main` it returns the main thread.

### b. User thread vs daemon thread

| User (non-daemon) thread | Daemon thread |
|---|---|
| Default type of thread | Background service thread (for example the garbage collector) |
| The JVM **waits** for it to finish | The JVM does **not** wait. When only daemon threads are left, the JVM exits and they are stopped abruptly |
| `isDaemon()` is `false` | `setDaemon(true)` **before** `start()` |

```java
Thread d = new Thread(() -> {
    while (true) { try { Thread.sleep(100); } catch (Exception e) {} }
}, "daemon-worker");
d.setDaemon(true);
d.start();
System.out.println("daemon : " + d.isDaemon());
try {
    Thread x = new Thread(() -> {});
    x.start();
    x.setDaemon(true);
} catch (IllegalThreadStateException e) {
    System.out.println("setDaemon after start : " + e);
}
```

Output:

```
daemon : true
setDaemon after start : java.lang.IllegalThreadStateException
```

The daemon loops forever, but the JVM still exits when `main` is over. A new thread **inherits** the daemon status of its creator. Do not use daemon threads for work that must complete (file writing, database commit), because they can be cut off at any point.

### c. Exception inside a thread

An uncaught exception ends **only that thread**. The other threads, including `main`, continue.

```java
Thread bad = new Thread(() -> { throw new RuntimeException("boom"); }, "bad");
bad.start(); bad.join();
System.out.println("main still alive after child failure");

Thread bad2 = new Thread(() -> { throw new RuntimeException("boom2"); }, "bad2");
bad2.setUncaughtExceptionHandler((th, ex) ->
        System.out.println("handler got " + ex.getMessage() + " from " + th.getName()));
bad2.start(); bad2.join();
```

Output:

```
Exception in thread "bad" java.lang.RuntimeException: boom
	at ...
main still alive after child failure
handler got boom2 from bad2
```

The exception cannot be caught by a `try-catch` in `main` around `start()`: it happens in a different call stack. Handle it inside `run()` or with an `UncaughtExceptionHandler`. `run()` cannot declare a checked exception (so `sleep()` must be wrapped in `try-catch`).

### d. Thread safety: race condition and `synchronized`

All threads of a process share the **heap**. When several threads update the same object, the result may be wrong. This is a **race condition**.

```java
static int unsafe = 0;
static int safe = 0;
static synchronized void incSafe() { safe++; }

Runnable r1 = () -> { for (int i = 0; i < 5_000_000; i++) unsafe++; };           // not atomic
Runnable r2 = () -> { for (int i = 0; i < 5_000_000; i++) incSafe(); };

// 4 threads run r1, then 4 threads run r2, main joins them all
System.out.println("unsynchronized : " + unsafe + "  (expected 20000000)");
System.out.println("synchronized   : " + safe   + "  (expected 20000000)");
```

Output of three runs:

```
unsynchronized : 20000000  (expected 20000000)     <- the race did not show this time
synchronized   : 20000000  (expected 20000000)

unsynchronized : 20000000  (expected 20000000)
synchronized   : 20000000  (expected 20000000)

unsynchronized : 9047289  (expected 20000000)      <- updates were lost
synchronized   : 20000000  (expected 20000000)
```

`unsafe++` is three steps (read, add, write). Two threads can read the same old value, and one update is lost. The result is **unpredictable and not repeatable**, which is what makes such bugs hard. The `synchronized` version is always correct.

| Tool | Purpose |
|---|---|
| `synchronized` method / block | Only one thread at a time can enter (it needs the **monitor lock** of the object). Other threads become **BLOCKED** |
| `wait()`, `notify()`, `notifyAll()` | Threads signal each other. Must be called inside `synchronized` on the same lock object, otherwise `IllegalMonitorStateException` |
| `volatile` | Makes a change of a variable immediately **visible** to other threads (does not make `count++` atomic) |
| `AtomicInteger`, `ConcurrentHashMap`, `ReentrantLock` | `java.util.concurrent` classes for safe sharing |

```java
synchronized (lock) {          // synchronized block : smaller region than a whole method
    // access shared data
}
```

**Deadlock:** thread A holds lock 1 and waits for lock 2, while thread B holds lock 2 and waits for lock 1. Both are BLOCKED forever. Avoid it by always taking locks in the **same order**, holding locks for a short time, and using `tryLock()` with a timeout.

### e. Good practices

- Prefer `Runnable` / `Callable` with an **Executor** to creating threads by hand.
- Do **not** call `run()` directly, and never `start()` the same thread twice.
- Give threads meaningful **names** (it makes debugging and logs much easier).
- Always handle `InterruptedException` properly.
- Keep shared mutable data to a minimum, and use `synchronized` or `java.util.concurrent` for the shared data.
- Do not use `stop()`, `suspend()`, `resume()` (deprecated).
- Do not rely on thread priority or `yield()` for program correctness.
- Java 21 adds **virtual threads** (very lightweight threads managed by the JVM): `Thread.startVirtualThread(runnable)` or `Executors.newVirtualThreadPerTaskExecutor()`.

---

## 6. Interview Questions

1. **What is the difference between a process and a thread?** A process is a program in execution with its own memory space (heavyweight). A thread is a lightweight path of execution inside a process. Threads of one process share the heap and code, and each has its own stack and program counter.
2. **What is multitasking? What are its types?** Executing several tasks at the same time. Process based (heavyweight) and thread based (lightweight).
3. **Which thread starts when a Java program runs?** The `main` thread.
4. **What are the ways to create a thread?** `extends Thread`, `implements Runnable`, and the Executor framework (a lambda or anonymous class is a short form of `Runnable`).
5. **What is `Runnable`? Is it a functional interface?** An interface with the single abstract method `public void run()`. Yes, it is a functional interface and existed even before Java 8.
6. **What happens if a class implements `Runnable` but does not implement `run()`?** Compile time error.
7. **What happens if a class extends `Thread` and does not override `run()`?** No error. The thread does nothing, because `Thread.run()` is blank.
8. **What is the difference between `start()` and `run()`?** `start()` creates a new call stack and the JVM calls `run()` in the new thread. Calling `run()` directly is an ordinary method call in the current thread.
9. **Can a thread be started twice?** No. `IllegalThreadStateException` is thrown (if the thread is already runnable or dead).
10. **Why is `Runnable` preferred over extending `Thread`?** The class can still extend another class, the task is separate from the thread, the same task can be used by many threads, and lambdas and executors can be used.
11. **What are the constructors of `Thread`?** `Thread()`, `Thread(String name)`, `Thread(Runnable)`, `Thread(Runnable, String name)`.
12. **What are the thread priorities? What is the default?** 1 (`MIN_PRIORITY`) to 10 (`MAX_PRIORITY`). The default is 5 (`NORM_PRIORITY`). A child inherits its creator's priority. Priority is only a hint.
13. **What does `currentThread()` return?** The reference of the thread that is executing the code (the invoker).
14. **What does `Thread.toString()` return?** The thread name, priority and thread group name, for example `Thread[main,5,main]` (Java 21 also prints the id: `Thread[#1,main,5,main]`).
15. **What is the difference between `sleep()` and `join()`?** `sleep(ms)` blocks the current thread for a fixed time. `join()` blocks the invoker thread until the specified thread is dead.
16. **What is `yield()`?** A hint to the scheduler that the current thread is willing to release the CPU and go to the ready pool, to let other threads run.
17. **What are the thread states?** In `Thread.State`: `NEW`, `RUNNABLE`, `BLOCKED`, `WAITING`, `TIMED_WAITING`, `TERMINATED`.
18. **How does a thread go from NEW to RUNNABLE?** Through `start()`.
19. **What is the difference between ready-to-run and running?** Both are `RUNNABLE`. Ready-to-run threads wait in the pool for the CPU. The running thread is executing `run()`.
20. **What moves a thread to the blocked state?** `sleep`, `join`, trying to enter a locked `synchronized` region, I/O, and `wait()`.
21. **When is a thread dead? Can it be restarted?** When `run()` returns or ends with an uncaught exception. It cannot be restarted (`IllegalThreadStateException`).
22. **What is a daemon thread?** A background thread that does not stop the JVM from exiting. Use `setDaemon(true)` before `start()`.
23. **What is a race condition?** A bug where the result depends on the timing of threads that update shared data. Prevent it with `synchronized` or the `java.util.concurrent` classes.
24. **What is the difference between `BLOCKED` and `WAITING`?** `BLOCKED`: waiting to get a monitor lock to enter a synchronized region. `WAITING`: waiting indefinitely for another thread's action (`wait()`, `join()`).
25. **What is a deadlock?** Two or more threads each hold a lock that the other needs, and wait forever.
26. **Does `sleep()` release the lock?** No. `wait()` releases the lock of the object it is called on.
27. **Why does `wait()` need a `synchronized` block?** The thread must own the monitor of the object. Otherwise `IllegalMonitorStateException` is thrown.
28. **What is the Executor framework?** `java.util.concurrent` classes that create and manage a pool of threads automatically and reuse them for submitted tasks.
29. **What is the difference between `Runnable` and `Callable`?** `Callable.call()` returns a value and can throw a checked exception. `Runnable.run()` returns nothing.
30. **If an exception occurs in a child thread, does `main` stop?** No. Only that thread ends.

---

## Quick Revision

| Requirement | Use |
|---|---|
| Create a thread (own class) | `class MyThread extends Thread` + override `run()` |
| Create a task | `class Task implements Runnable` + `run()` |
| Start a thread | `start()` (never `run()`) |
| Give a name | `new Thread(task, "name")` / `setName()` |
| Pause the current thread | `Thread.sleep(ms)` |
| Wait for another thread to finish | `t.join()` |
| Give up the CPU | `Thread.yield()` |
| Stop a sleeping / waiting thread | `t.interrupt()` |
| Get the running thread | `Thread.currentThread()` |
| Check the life cycle | `isAlive()`, `getState()` |
| Background thread | `setDaemon(true)` before `start()` |
| Protect shared data | `synchronized`, `AtomicInteger`, `Lock` |
| Thread pool and results | `ExecutorService`, `Callable`, `Future` |

---

## Learning Outcomes

- Understood multitasking, and the difference between a process and a thread.
- Created threads in the `extends Thread` and `implements Runnable` ways, and with a lambda, an anonymous class and the Executor framework.
- Understood the difference between `start()` and `run()`, and why a thread cannot be restarted.
- Learned the thread related API: constructors, `start`, `yield`, `setName`, `getName`, `setPriority`, `currentThread`, `toString`, `sleep`, `join`, `isAlive`, `interrupt`, `setDaemon`.
- Understood the thread state transitions: new, runnable (ready-to-run and running), blocked, and dead, and their mapping to `Thread.State`.
- Observed the thread states with `getState()`.
- Understood the main thread, daemon threads, uncaught exceptions in threads, race conditions and `synchronized`.

## Repository Contents

- `extends Thread` programs (`MyThread`, `Tester` with the main thread and child threads).
- `implements Runnable` programs, including lambda and anonymous class versions.
- Executor framework program (`ExecutorService`, `Callable`, `Future`).
- Thread API programs (name, priority, `sleep`, `join`, `interrupt`, daemon thread).
- Thread state programs using `getState()`.
- Race condition and `synchronized` program.
- Thread state transition diagram, class notes and supporting learning materials.
