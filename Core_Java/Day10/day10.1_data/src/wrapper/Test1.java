package wrapper;

import java.util.Date;

public class Test1 {

	public static void main(String[] args) {

		Integer i1=Integer.valueOf(1234); // boxing : int --->Integer , if you want to convert int to Integer then we can use valueOf method of Integer class
		System.out.println("Integer's toString :"+i1); // Integers toString , it will use Integer's toString method to convert Integer to String

		int data= i1.intValue(); // un boxing : Integer--->int , if you want to convert Integer to int then we can use intValue method of Integer class
		System.out.println("int value: "+data); // Integer's intValue method will convert Integer to int

		Integer i2=200; // auto boxing : int --->Integer , done by java compiler 
		data=i2; // auto un boxing : Integer--->int , done by java compiler 
		
		String s=new String("1234");
		s+=10;  // Concatenation -> s="1234"+10 : s="123410"
		System.out.println(s);
		//s++;   // s is reference type variable we can't do arithmetic  operation on reference
		
		Date d1=new Date();
		//d1++; // d1 is reference type variable we can't do arithmetic  operation on reference
		
		i1++; // auto  un boxing : Integer--->int : increment : boxing : int --->Integer 
		      // because of wrapper classes we can do arithmetic operation on reference type variable also
		System.out.println(i1);
		
		i1+=10; // auto  un boxing : Integer--->int : increment : boxing : int --->Integer
		
		Double d2 = 123.45; // auto boxing (double ---> Double)
		double dbValue=d2++; // auto un boxing -->assignment-->increment-->auto boxing
		System.out.println(d2);
	}

}
