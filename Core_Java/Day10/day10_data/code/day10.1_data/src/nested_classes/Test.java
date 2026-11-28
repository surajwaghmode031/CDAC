package nested_classes;

public class Test {
public static void main(String[] args) {
	// invoke inner class's instance method : innerShow
	//B b1=new B(12345); // JAVAC err , we want to create inner class instance then we need to create outer class instance first then we can create inner class instance
	
	A.B innerRef=new A(11).new B(22);  
	   // how many objects are created in above statement : 2 objects (one outer class object and one inner class object)
	innerRef.innerShow();
}
}
