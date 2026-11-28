package method_local_innerclass;

public class A {
	private int i;
	
	public A(int i) {
		this.i=i;
	}
	 // add a method to embed , enter inner class definition 
	public void test() {
		int data=100;
		System.out.println("in test");
		// method local inner class definition
		class B{
			private int j;
			
			public B(int j) {
				this.j=j;
			}
			
			void show(){
				System.out.println("from show : j="+j+" data:"+data);
			}
		}  // method local inner class over
		
		// how to invoke show inner show method
		
		B b1= new B(123);
		b1.show();
	}
}
