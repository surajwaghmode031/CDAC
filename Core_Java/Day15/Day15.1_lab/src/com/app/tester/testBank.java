package com.app.tester;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Scanner;
import java.util.TreeMap;

import com.app.banking.AccountType;
import com.app.banking.BankAccount;
import com.app.exception.DuplicateAccountException;
import static com.app.utils.BankValidationRule.*;

import static com.app.utils.CollectionUtils.*;

public class testBank {

	public static void main(String[] args) {

		try(Scanner sc= new Scanner(System.in)){
		HashMap<Integer, BankAccount> accounts = populatedMap();
		boolean exit = false;
		
		while(!exit) {
			 System.out.println("\n1. Create A/C");
             System.out.println("2. Display all accounts");
             System.out.println("3. Get A/C summary");
             System.out.println("4. Funds Transfer");
             System.out.println("5. Close A/C");
             System.out.println("6. Display accounts by type");
             System.out.println("7. Search accounts by balance");
             System.out.println("8. Remove all loan accounts");
             System.out.println("9. Sort account details AS PER account number");
			 System.out.println("10. Sort account details AS PER account NUMBER in descending order");
			 System.out.println("11. Sort account details AS PER CREATION DATE");
             System.out.println("100. Exit");

             System.out.println("Enter your option:");
             
             try {
            	 switch (sc.nextInt()) {
				case 1:{ // create account
				System.out.println("Enter account number:");
				int accNo = sc.nextInt();
				if(accounts.containsKey(accNo))   // int-> Integer (autoboxing) 
					throw new DuplicateAccountException("Account already exists!");
				    System.out.println("Enter account type, balance, creationDate (yyyy-MM-dd, customerName");
					accounts.put(accNo, new BankAccount(accNo, AccountType.valueOf(sc.next().toUpperCase()), validateBalance(sc.nextDouble()), LocalDate.parse(sc.next()), sc.next()));
					System.out.println("Account created successfully!");
					
					break;
				}

				case 2:{
					// display all accounts
					System.out.println("All accounts details");
					for(BankAccount a : accounts.values())
						System.out.println(a);
					break;
				}

				case 3:{
					// get account summary
					System.out.println("Enter account number:");
					BankAccount account = findByAccountNo(accounts, sc.nextInt());
					System.out.println("Account summary : "+account);

					break;
				}


				case 4:{
					// funds transfer
					System.out.println("Enter sender and receiver account number and amount");
					BankAccount sender = findByAccountNo(accounts, sc.nextInt());
					BankAccount receiver = findByAccountNo(accounts, sc.nextInt());
					System.out.println("enter transfer amount");
					sender.transferFunds(receiver, sc.nextDouble());
					System.out.println("Funds transfer successful!");
					break;
				}


				case 5:{
					// close account
					System.out.println("Enter account number to close:");
					// remove method of map : remove(key) : remove the key value pair from the map and return the value associated with the key if present otherwise null
					BankAccount a = accounts.remove(sc.nextInt());
					System.out.println("Account closed successfully!"+a);
					break;
				}


				case 6:{
					// display accounts by type
					System.out.println("Enter account type to filter:");
					AccountType type = AccountType.valueOf(sc.next().toUpperCase());
					HashMap<Integer, BankAccount> typeAccounts = findByAccountType(accounts, type);
					System.out.println("Accounts of type "+type+" are : "+typeAccounts);
					break;
				}



				case 7:{
					// search accounts by balance
					System.out.println("Enter balance to filter:");
					double balance = sc.nextDouble();
					System.out.println("Accounts with balance greater than "+balance);
					for(BankAccount a : accounts.values())
						if(a.getBalance()>balance)
							System.out.println(a);
					break;
				}

				case 8:{
					// remove all loan accounts
					System.out.println("Removing all loan accounts");
					for(BankAccount a : accounts.values())
						if(a.getType()==AccountType.LOAN)
							System.out.println("Removed : "+accounts.remove(a.getAccNo()));
					break;
				}

				case 9:{
					// sort account details
					System.out.println("Sorting accounts as per account number");
					TreeMap<Integer, BankAccount> sortedAccounts = new TreeMap<>(accounts);
				    for(BankAccount b: sortedAccounts.values()) {
				    	System.out.println(b);
				    }
					break;
				}


				case 10:{
					// sort account details in descending order
					System.out.println("Sorting accounts as per account number in descending order");
					TreeMap<Integer, BankAccount> sortedAccounts = new TreeMap<>( new Comparator<Integer>() {
						@Override
						public int compare(Integer o1, Integer o2) {
							System.out.println("in compare : descending order");
							return o2.compareTo(o1);
						}
					});
					System.out.println("sortedAccounts : "+sortedAccounts);
					sortedAccounts.putAll(accounts);
				   
					break;
				}

				

				case 11:{
					// sort account details as per creation date
					// trremap : sorted map : sorted only for key based 
					// sorting as per creation date :we need to convert map into collection 
					System.out.println("Sorting accounts as per creation date");
					Collection<BankAccount> accountList = accounts.values();   // unordered collection of bank account

					// convert collection into arraylist : because set and collection are not sortable : only list is sortable
					// why set is not sortable : because set is unordered collection : no index based access : so sorti
					// ng is not possible
					ArrayList<BankAccount> accountArrayList = new ArrayList<>(accountList); 
					Collections.sort(accountArrayList, new Comparator<BankAccount>() {
						@Override
						public int compare(BankAccount o1, BankAccount o2) {
							return o1.getCreationDate().compareTo(o2.getCreationDate());
						}
					});

					
				}

					
				
				case 100:
					
					break;

				default:
					break;
				
             }
			}catch (Exception e) {
				e.printStackTrace();
			}
			// clear buffer : read off the pending newline from the console
             sc.nextLine();
		}
		
		}
	}
}
		


