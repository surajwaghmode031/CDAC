package nested_classes;

public class A {    // allow only public and default access specifier for outer class
	private int i;
	private static int j;
	static {
		j=100;
	}
	
	public A(int i) {
		this.i=i;
	}
	
	// add static method 
	public static void show() {
		//System.out.println("in static method : show,i="+i); // static method can't access non static data member i directly we want to access i then we need to create object of outer class
		System.out.println("in static method : show,j="+j);
	}
	
	// add non static (instance) method
	public void print() {
		System.out.println("in non-static method : print: i="+i+"j="+j);
		// can outer class's non static method , access inner class members? :NO
		//System.out.println("from inner's show: i="+i+"j="+j+"k="+K+"l="+l);
		
		System.out.println("inner static data member :"+B.K);
		// create inner class instance
		B b1=new B(12);
		System.out.println("inner,s non static data member : l="+b1.l);
	}
	
	// can add a nested class definition? YES-- non static nested class (inner class)
	// any access specifier
	
	class B{
		// can add static data member in inner class? : No;
		//private static int j=1234;

		// JDK 1.8 onwards : can you declare static final data member : YESS
		private static final int K=1234;
		// can you declare non static (instance) data member ?: YES
		private int l;
		// we can't declare static initializer block in inner class
//		static {
//			k=110;
//		}
		
		// can you declare static methods in inner class ? No
		//public static void innerShow() {
		//	System.out.println("from inner's show: i="+i+"j="+j+"k="+K+"l="+l);
		//}


		// can you add  constructors in inner class : YES
		public B(int l) {
			this.l=l;   // inmer class can access outer class's non static data member directly : YES
		}


		// can you declare non static method in inner class ?: YES
		public void innerShow() {
			//  what all you can access directly from inner's method : outer as well as inner class members : DIRECTLY : yes
			System.out.println("from inner's show: i="+i+"j="+j+"k="+K+"l="+l);
		}
	}

}
