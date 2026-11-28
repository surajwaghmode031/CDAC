package using_inner_class.com.app.terster;
import java.text.SimpleDateFormat;

import java.util.Date;
import java.util.Scanner;

import using_inner_class.com.app.core.Employee;
import com.app.exception.EmployeeNotFoundException;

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

					Date date = null;
					try {

						System.out.print("Enter creation date (yyyy-mm-dd) : ");
						SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
						date = sdf.parse(sc.next());
						sc.nextLine();

					} catch (Exception e) {
						System.out.println("Invalid date format");
					}
					System.out.print("Enter location : ");
					String location = sc.nextLine();

					boolean found = false;
					for (Employee e : employees) {
						if (e.getEmpId() == empId) {
							e.linkAdharCard(cardNo, date, location);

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