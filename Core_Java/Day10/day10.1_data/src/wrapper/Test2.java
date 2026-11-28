package wrapper;

public class Test2 {

	public static void main(String[] args) {
		// primitives to primitives : widening (auto promotion) 
		int i1 = 123;
		double d1=i1; // int --> double : widening (auto promotion) : done javac



		// primitives to wrapper classes : auto boxing 

		//Double d2 =1234; //javac err : int ---> Double : we need narrowing (explicit type casting) : done by programmer, : then auto boxing (double ---> Double) : done by javac
		Double d2 =(double)1234;  // no javac err : narrowing (explicit type casting) : done by programmer + auto boxing : done by javac
		d1=23.45f; // float --> double : widening (auto promotion)
		
		d2=23.45f; // 1st-> float --> double : widening (auto promotion) : done javac 2nd-> double ---> Double : auto boxing : done by javac


		// primitives to primitives : narrowing (explicit type casting) : done by programmer

		float f1=123.45f;
		//f1=12.345;  // javac err : double ---> float :we need narrowing (explicit type casting) : done by programmer
		f1=(float)12.345; // narrowing (explicit type casting) : done by programmer


		// primitives to wrapper classes : narrowing (explicit type casting) : done by programmer + auto boxing : done by javac

		//Float f2=123.45;// javac err : double ---> Float : we need narrowing (explicit type casting) : done by programmer, : then auto boxing (float ---> Float) : done by javac
		Float f2=(float)123.45; // no javac err : narrowing (explicit type casting) : done by programmer + auto boxing : done by javac
		
		Number n1 =123.456f; // auto boxing(float --> Float) --> up casting ---> Number
		n1=1234;
		n1=12.34567;
		
		Object o=false; // auto boxing (boolean--->Boolean)-->upcasting -->Object
		o=123.45;
		o=12345;
		o=123456546l;
		o="hello";




		// why some conversion(boxing/unboxing) is done automatically and some conversion (boxing/unboxing) is not done automatically: because of hierarchy of wrapper classes 
		//object |-> Number -> Integer, Double, Float, Long, Short, Byte
		//       |-> Boolean
		//       |-> Character

		// when we try to convert Double to Integer is not done automatically because Double and Integer are not in same hierarchy (they are sibling classes) but Double and Number are in same hierarchy (Double is child of Number) so Double to Number conversion is done automatically (upcasting)
	}

}
