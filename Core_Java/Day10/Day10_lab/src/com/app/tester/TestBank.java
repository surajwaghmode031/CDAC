package com.app.tester;

import java.util.Scanner;

import com.app.bank.AccountType;
import com.app.bank.BankAccount;
import com.app.service.BankService;
import com.app.service.BankServiceImpl;

/*
# Advanced Banking Management System Using ArrayList

Develop a console-based Banking Management System in Java using:

* OOP concepts
* Inheritance
* Abstraction
* Interfaces
* Exception Handling
* ArrayList
* Collections Framework
* Layered Architecture

---

PROJECT REQUIREMENTS

Create a banking application that allows users to:

1. Open Saving Account
2. Open Current Account
3. Withdraw Amount
4. Deposit Amount
5. Transfer Funds
6. Close Account
7. Apply Interest to all Saving Accounts
8. Display phone numbers for customers with specified account type and minimum balance
9. Display accounts sorted by account number
10. Delete all Current Accounts
11. Exit Application

---

1. Create AccountType Enum
Create an enum named:AccountType
with constants:
* SAVING
* CURRENT
-----

2. Create Abstract Class BankAccount
Create an abstract class:BankAccount
with the following private fields:
* int accountNo
* double balance
* String customerName
* String phoneNumber
* AccountType accountType
----

Required Features
Constructors:
* all argument constructor
* constructor with only account number

Methods:
* Getter and Setter methods
* Override toString()
* Override equals()
* Override hashCode()
* 
equals() should compare accounts based on:
* account number

Add abstract method:
* withdraw(double amount)

Add concrete method:
* deposit(double amount)

Rules:
* amount must be greater than 0
* update balance
* print success message

---
3. Create SavingAccount Class
Create class:SavingAccount

that extends BankAccount.
Additional Field:

* double interestRate

Required Methods:
applyInterestRate()
Apply interest on current balance.

Override withdraw()

Rules:
* withdrawal amount must be valid
* minimum balance must remain ₹5000
* sufficient balance check required

---
4. Create CurrentAccount Class
Create class:CurrentAccount
that extends BankAccount.
Additional Field:
* double overdraftLimit

Override withdraw()

Rules:

* allow withdrawal using overdraft facility
* if withdrawal exceeds overdraft limit throw exception

---

5. Create Custom Exceptions
Create the following checked exceptions:

1. BankException
   * General banking exception

2. DuplicateBankAccountException
   * Thrown when duplicate account number exists

3. AccountNotFoundException
   * Thrown when account does not exist

4. InsufficientBalanceException
   * Thrown when balance is insufficient

5. ValidateAmountException
   * Thrown when amount is invalid

---
6. Create Validation Utility Class

Create utility class:
BankValidationRules

Add constant:
* MIN_BALANCE = 5000

Add validation methods:
1. validateAmount()
   Rule:

   * amount > 0

2. validateWithdraw()
   * Check sufficient balance

3. validateDuplicateAccount()
   * Check duplicate account number using equals()

4. validateMinBalance()
   * Saving account minimum balance must remain ₹5000

5. validateAllInputs()
   * Call all required validation methods

---

7. Create Service Interface

Create interface:

BankServices

Add methods:

* openSavingAccount()
* openCurrentAccount()
* withdraw()
* deposit()
* transferFunds()
* closeAccount()
* applyInterestToSavingAccounts()
* displayPhoneNumbers()
* sortAccounts()
* deleteCurrentAccounts()

---

8. Create Service Implementation Class
Create class:BankServicesImpl
that implements BankServices.

Requirements:
Create:
* ArrayList<BankAccount> accounts

to store account references.
Implement logic for:

1. Open Account
   * validate inputs
   * create account object
   * store object in ArrayList

2. Withdraw
   * search account
   * withdraw amount

3. Deposit
   * search account
   * deposit amount

4. Transfer Funds
   Input:

   * source account number
   * destination account number
   * transfer amount

   Logic:
   * withdraw amount from source account
   * deposit amount into destination account

5. Close Account
   Input:

   * account number

   Logic:
   * remove account object from ArrayList

6. Apply Interest to Saving Accounts
   * apply interest to all saving account objects

7. Display Phone Numbers

   Input:
   * account type
   * minimum balance

   Display phone numbers of customers matching the criteria.

8. Sort Accounts
   * display accounts sorted by account number

9. Delete Current Accounts
   * remove all current account objects from ArrayList

---

9. Create Tester Class
Create class:

TestBank

Create menu driven program:

1. Open Saving Account
2. Open Current Account
3. Withdraw
4. Deposit
5. Transfer Funds
6. Close Account
7. Apply Interest to all Saving Accounts
8. Display Phone Numbers
9. Sort Accounts
10. Delete Current Accounts
11. Exit

Use Scanner class for input.

---

Exception Handling

Handle all exceptions using:

* try-catch

Print proper exception messages.

---

Concepts That Must Be Used

* Abstraction
* Inheritance
* Polymorphism
* Method Overriding
* Encapsulation
* Custom Exceptions
* ArrayList
* Interface
* Enum
* Utility Class
* Collections Framework
* Comparator / Comparable

---

Expected Output Example

----- BANK MENU -----

1. Open Saving Account
2. Open Current Account
3. Withdraw
4. Deposit
5. Transfer Funds
6. Close Account
7. Apply Interest to all Saving Accounts
8. Display Phone Numbers
9. Sort Accounts
10. Delete Current Accounts
11. Exit

Enter choice : 1

Enter account number : 101
Enter balance : 10000
Enter customer name : Ankush
Enter phone number : 9876543210
Enter interest rate : 5

Saving account opened successfully

 */
public class TestBank {

	public static void main(String[] args) {
		Scanner sc = new Scanner(System.in);

		BankService service = new BankServiceImpl();

		boolean exit = false;
		while (!exit) {
			System.out.println("\n----- BANK MENU -----");
			System.out.println("1. Open Saving Account");
			System.out.println("2. Open Current Account");
			System.out.println("3. Display Account Summary");
			System.out.println("4. Deposit");
			System.out.println("5. Withdraw");
			System.out.println("6. Transfer Funds");
			System.out.println("7. Close Account");
			System.out.println("8. Apply Interest all SavingAccounts");
			System.out.println("9. Display Phone Numbers");
			System.out.println("10. Sort Accounts");
			System.out.println("11. Delete Current Accounts");
			System.out.println("12. disply all accounts");
			System.out.println("13. Exit");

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
					BankAccount account = service.openSavingAccount(accNo, balance, name, phone, rate);
					System.out.println(account);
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
					BankAccount account = service.openCurrentAccount(accNo, balance, name, phone, overdraft);
					System.out.println(account);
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

					System.out.print("Enter source account no : ");
					int srcAccNo = sc.nextInt();

					System.out.print("Enter destination account no : ");
					int destAccNo = sc.nextInt();

					System.out.print("Enter amount : ");
					double amount = sc.nextDouble();

					System.out.println(service.transferFunds(srcAccNo, destAccNo, amount));

				} catch (Exception e) {
					System.out.println(e.getMessage());
				}

				break;

			case 7:

				try {

					System.out.print("Enter account no : ");
					int accountNo = sc.nextInt();

					System.out.println(service.closeAccount(accountNo));

				} catch (Exception e) {
					System.out.println(e.getMessage());
				}

				break;

			case 8:

				service.applyInterestToSavingAccounts();

				break;

			case 9:

				System.out.println("1. SAVING");
				System.out.println("2. CURRENT");

				int typeChoice = sc.nextInt();

				AccountType type = typeChoice == 1 ? AccountType.SAVINGACCOUNT : AccountType.CUREENTACCOUNT;

				System.out.print("Enter minimum balance : ");
				double minBalance = sc.nextDouble();

				service.displayPhoneNumbers(type, minBalance);
				break;

			case 10:

				service.sortAccounts();

				break;

			case 11:

				service.deleteCurrentAccounts();

				break;

			case 12:
				try {
					service.displayAllAccounts();
				} catch (Exception e) {
					System.out.println(e);
				}
				break;

			case 13:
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
