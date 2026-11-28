package com.app.core;
// in this class we are going to demonstrate HAS-A relation between Employee and AdharCard class
// HAS-A relation : Employee HAS-A AdharCard
// aggregation : Employee HAS-A AdharCard : weak association : Employee and AdharCard can exist independently

public class Employee {
	private int empId;
	private String name;
	private double salary;

	// HAS-A relation : Employee HAS-A Adhar Card
	private AdharCard card; // this is a reference type variable which can hold AdharCard object reference

	public Employee(int empId, String name, double salary) {
		super();
		this.empId = empId;
		this.name = name;
		this.salary = salary;
	}

	// linking method 
	public void linkAdharCard(AdharCard card) {
		this.card = card;   
	}

	public int getEmpId() {
		return empId;
	}

	@Override
	public String toString() {
		return "Employee [empId=" + empId + ", name=" + name + ", salary=" + salary + ", card=" + card + "]";
	}
}