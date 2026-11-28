package com.app.tester;

/*
 * 2. Hands on lab work
Re factor , your banking assignment using these layers

2.1 BankingTester
2.2 BankingService
- openSavingAccount 
- openCurrentAccount
2.3 BankingServiceImpl
 - create bank account[].
 - In opening account method - 
  - invoke validation rules(call method of BankingValidations)
   In case of success , create bank account & add its reference to the array.
   Otherwise delegate the exception to the caller(Tester)
 
3. BankingValidations
 Add single method (preferably !) to call different validation rules.
  Validation rules - 
  - dup account no (has to based on equals)
  - if its a saving account , initial balance > MIN BALANCE

4. Custom exception

5. Core classes 
 - BankAccount
(If you want , you can add a field accountType : enum - AccountType
SAVING , CURRENT)


 */

import java.util.Scanner;

import com.app.services.BankServices;
import com.app.services.BankServicesImpl;

public class TestBank {

	public static void main(String[] args) {

		Scanner sc = new Scanner(System.in);
		System.out.println("Enter Limit of Accounts in bank");
		int TotalBankAccountLimit = sc.nextInt();
		BankServices service = new BankServicesImpl(TotalBankAccountLimit);

		boolean exit = false;
		while (!exit) {
			System.out.println("\n----- BANK MENU -----");
			System.out.println("1. Open Saving Account");
			System.out.println("2. Open Current Account");
			System.out.println("3. Display Account Summary");
			System.out.println("4. Deposit");
			System.out.println("5. Withdraw");
			System.out.println("6. disply all accounts");
			System.out.println("7. Exit");

			System.out.print("Enter choice : ");
			int choice = sc.nextInt();

			switch (choice) {
			case 1: {

				System.out.print("Enter account number : ");
				int accNo = sc.nextInt();
				System.out.print("Enter balance : ");
				double balance = sc.nextDouble();
				sc.nextLine();
				System.out.print("Enter customer name : ");
				String name = sc.nextLine();
				System.out.print("Enter phone number : ");
				String phone = sc.nextLine();
				System.out.print("Enter interest rate : ");
				double rate = sc.nextDouble();

				try {
					String msg = service.openSavingAccount(accNo, balance, name, phone, rate);
					System.out.println(msg);
				} catch (Exception e) {
					System.out.println(e);
				}

				break;
			}

			case 2: {
				System.out.print("Enter account number : ");
				int accNo = sc.nextInt();
				System.out.print("Enter balance : ");
				double balance = sc.nextDouble();
				sc.nextLine();

				System.out.print("Enter customer name : ");
				String name = sc.nextLine();

				System.out.print("Enter phone number : ");
				String phone = sc.nextLine();
				sc.nextLine();
				System.out.print("Enter overdraft limit : ");
				double overdraft = sc.nextDouble();

				try {
					String msg = service.openCurrentAccount(accNo, balance, name, phone, overdraft);
					System.out.println(msg);
				} catch (Exception e) {
					System.out.println(e);
				}

				break;
			}

			case 3:
				System.out.println("Enter Account Number");
				int accNo = sc.nextInt();
				try {
					service.displayAccountByAccNo(accNo);
				} catch (Exception e) {
					System.out.println(e);
				}

				break;

			case 4:
				try {
					System.out.print("Enter account no : ");
					int depAcc = sc.nextInt();
					System.out.print("Enter amount : ");
					double depAmt = sc.nextDouble();
					System.out.println(service.deposit(depAcc, depAmt));
				} catch (Exception e) {
					System.out.println(e);
				}
				break;
				
			case 5:
				try {
					System.out.print("Enter account no : ");
					int wdAcc = sc.nextInt();
					System.out.print("Enter amount : ");
					double wdAmt = sc.nextDouble();
					System.out.println(service.withdraw(wdAcc, wdAmt));
				} catch (Exception e) {
					System.out.println(e);
				}

				break;

			case 6:
				try {
				service.displayAllAccounts();
				} catch (Exception e) {
					System.out.println(e);
			}
				break;
				

			case 7:
				exit = true;
				System.out.println("Thank you...");
				break;

			default:
				System.out.println("Invalid choice...");
			}
		}
		sc.close();
	}
}
