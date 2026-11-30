package list.arraylist;

import java.util.ArrayList;

public class Test2 {

	public static void main(String[] args) {
		int[]ints= {10,1,2,3,34,-10,20,30,10};
		
		// create empty arraylist and populate it array data
		ArrayList<Integer>list=new ArrayList<>();
		// use for each and add
		for(int i:ints) {
			list.add(i); // auto boxing
		}
		System.out.println("Display list via toString :"+list);
		
		// can you attach iterator to the ArrayList? : YES , implicit form of Iterator : for-Each
		System.out.println("Display list via for Each: ");
		for(int i:list) {   // Integer-->int : auto done by javac : auto un boxing
			System.out.println(i);
		}
		
		// double the value if element >20
		System.out.println("\ndoubling the values: ");
		for(int i=0;i<list.size();i++) {
			if(list.get(i)>20) {
				list.set(i, list.get(i)*2);
			}
			
		}
		System.out.println(list);

	}

}
