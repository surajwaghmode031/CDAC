package list.arraylist;

import java.util.ArrayList;
import java.util.Iterator;

public class Test1 {

    public static void main(String[] args) {

        // Create ArrayList
        ArrayList<Integer> list = new ArrayList<>();   // size =0, capacity=10


        // 1. add(Object obj)
        list.add(10);  // auto boxing int-> Integer
        list.add(20);
        list.add(30);

        System.out.println("After add() : " + list);   // used toString of ArrayList : list.toString()


        // 2. add(int index, Object obj)
        list.add(1, 15);  // it add element in 1 position and other element move to right side

        System.out.println("After add(index,obj) : " + list);


        // 3. get(int index)
        System.out.println("get(2) : " + list.get(2));


        // 4. set(int index, Object obj)
        list.set(2, 25);

        System.out.println("After set() : " + list);


        // 5. remove(Object obj)
        list.remove(Integer.valueOf(15));      // valueOf() : primitive type to wrapper(int--> Integer)

        System.out.println("After remove(Object) : " + list);


        // 6. remove(int index)
        list.remove(1);

        System.out.println("After remove(index) : " + list);


        // Add duplicate elements
        list.add(10);
        list.add(40);
        list.add(10);

        System.out.println("Updated List : " + list);


        // 7. contains(Object obj)
        System.out.println("contains(40) : " + list.contains(40));


        // 8. indexOf(Object obj)
        System.out.println("indexOf(10) : " + list.indexOf(10));


        // 9. lastIndexOf(Object obj)
        System.out.println("lastIndexOf(10) : " + list.lastIndexOf(10));


        // 10. size()
        System.out.println("size() : " + list.size());


        // 11. isEmpty()
        System.out.println("isEmpty() : " + list.isEmpty());


        // 12. clear()
        System.out.println("new arrayList temp :");
        ArrayList<Integer> temp = new ArrayList<>();

        temp.add(1);
        temp.add(2);

        System.out.println("Before clear() : " + temp);

        temp.clear();

        System.out.println("After clear() : " + temp);


        // 13. addAll(Collection c)
        ArrayList<Integer> list2 = new ArrayList<>();

        list2.add(100);
        list2.add(200);

        list.addAll(list2);

        System.out.println("After addAll() : " + list);


        // 14. removeAll(Collection c)
        ArrayList<Integer> removeList = new ArrayList<>();

        removeList.add(10);

        list.removeAll(removeList);

        System.out.println("After removeAll() : " + list);


        // 15. retainAll(Collection c)
        ArrayList<Integer> retainList = new ArrayList<>();

        retainList.add(40);
        retainList.add(100);

        list.retainAll(retainList);    // retain matching

        System.out.println("After retainAll() : " + list);


        // 16. subList(start,end)
        ArrayList<Integer> numbers = new ArrayList<>();

        numbers.add(10);
        numbers.add(20);
        numbers.add(30);
        numbers.add(40);
        numbers.add(50);
        numbers.add(null);

        System.out.println("Original List : " + numbers);

        System.out.println("subList(1,4) : "
                + numbers.subList(1, 4));


        // 17. iterator()
        Iterator<Integer> itr = numbers.iterator();

        System.out.println("Using iterator() : ");

        while (itr.hasNext()) {

            System.out.println(itr.next());
        }
    }
}