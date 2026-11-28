package using_inner_class.com.app.core;


import java.util.Date;

public class Employee {

	private int empId;
	private String name;
	private double salary;

	// HAS-A relation
	private AdharCard card;

	public Employee(int empId, String name, double salary) {
		super();
		this.empId = empId;
		this.name = name;
		this.salary = salary;
	}

	// linking method
	public void linkAdharCard(String cardNo, Date creationDate, String location) {

		card = new AdharCard(cardNo, creationDate, location);
	}

	public int getEmpId() {
		return empId;
	}

	@Override
	public String toString() {
		return "Employee [empId=" + empId + ", name=" + name + ", salary=" + salary + ", card=" + card + "]";
	}

	// Inner Class
	class AdharCard {

		private String cardNo;
		private Date creationDate;
		private String location;

		public AdharCard(String cardNo, Date creationDate, String location) {
			super();
			this.cardNo = cardNo;
			this.creationDate = creationDate;
			this.location = location;
		}

		@Override
		public String toString() {
			return "AdharCard [cardNo=" + cardNo + ", creationDate=" + creationDate + ", location=" + location + "]";
		}
	}
}