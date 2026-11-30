package iterator;


import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;

public class TestIterator {

	public static void main(String[] args) {

		int[] data = {12,34,45,1,345,10,20,56};

		// create empty AL n populate it with array data
		ArrayList<Integer> list = new ArrayList<>();

		// i = data[0], i = data[1] : no implicit conversion
		for(int i : data)

			// int ---> Integer(list.add(Integer.valueOf(i))) : auto boxing
			list.add(i);

		// toString() of AL
		System.out.println(list);

		// for printing the list contents
		// can u attach for-each(implicit iterator) to the list ? YES

		for(int i : list) //// Integer ---> int (obj.intValue()) : auto un boxing
			System.out.println(i);



		// Can you attach an Iterator explicitly ? YES

		// HOW ?

		// attach iterator
		Iterator<Integer> itr = list.iterator();

		// position of this itr : before the 1st elem
		System.out.println("List elems via Iterator");

		while(itr.hasNext())
		{
			// rets next element n advances the iterator
			System.out.println(itr.next());
		}
		
		//System.out.println(itr.next());// cursor is after the last element in list : throw exception NoSuchElementException

		
		
		// java.util.Collections -- helper class for searching/sorting//shuffling ...on collection
		// public static void sort(List<T> list)
		// will we be able to sort the elements of ArrayList/LinkList/Vector/HashSet/LinkedHashSet/TreeSet/HashMap/LinkedHashMap/TreeMap
		// using above method?
		// ANS : ArrayList/LinkedList/Vector
		Collections.sort(list);
		System.out.println(list);
		
	}
}