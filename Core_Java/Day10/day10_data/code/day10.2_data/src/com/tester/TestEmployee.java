package com.tester;


// in this class we are going to demonstrate HAS-A relation between Employee and AdharCard class
// HAS-A relation : Employee HAS-A AdharCard
// aggregation : Employee HAS-A AdharCard : weak association : Employee and AdharCard can exist independently

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Scanner;

import com.app.core.AdharCard;
import com.app.core.Employee;

import com.app.exception.*;

public class TestEmployee {

	public static void main(String[] args) {

		Scanner sc = new Scanner(System.in);

		Employee[] employees = new Employee[3];

		employees[0] = new Employee(101, "Suraj", 50000);
		employees[1] = new Employee(102, "Rohit", 60000);
		employees[2] = new Employee(103, "Amit", 70000);

		boolean exit = false;

		while (!exit) {

			System.out.println("\n1. Link Your Card");
			System.out.println("2. Display All");
			System.out.println("0. Exit");

			System.out.print("Choose option : ");
			int choice = sc.nextInt();

			try {

				switch (choice) {

				case 1:

					System.out.print("Enter emp id : ");
					int empId = sc.nextInt();

					sc.nextLine();

					System.out.print("Enter card number : ");
					String cardNo = sc.nextLine();
					
					
					Date date = null; // because of scope problem we need to declare outside of block

					try {

						System.out.print("Enter creation date (yyyy-mm-dd) : ");

						SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd"); // this is a date format which we want to use to parse the date from string to date

						 date = sdf.parse(sc.next());  // parsing the date from string to date using SimpleDateFormat class

						sc.nextLine();

					} catch (Exception e) {

						System.out.println("Invalid date format");
					}

					System.out.print("Enter location : ");
					String location = sc.nextLine();

					boolean found = false;

					for (Employee e : employees) {

						if (e.getEmpId() == empId) {

							AdharCard card = new AdharCard(cardNo, date, location);

							e.linkAdharCard(card);

							found = true;

							System.out.println("Adhar card linked successfully!");
							break;
						}
					}

					if (!found)
						throw new EmployeeNotFoundException("Invalid Employee ID");

					break;

				case 2:

					for (Employee e : employees) {
						System.out.println(e);
					}

					break;

				case 0:
					exit = true;
					break;

				default:
					System.out.println("Invalid choice");
				}

			} catch (EmployeeNotFoundException e) {
				System.out.println(e.getMessage());
			}

		}

		sc.close();
	}
}