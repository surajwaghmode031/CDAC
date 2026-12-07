package com.app.utils;

import java.time.LocalDate;
import java.util.HashMap;

import com.app.banking.AccountType;
import com.app.banking.BankAccount;
import com.app.exception.AccountHandlingException;

public class CollectionUtils {
	
	 // static method to return populated map of bank account using put() method of HashMap
	public static HashMap<Integer, BankAccount> populatedMap(){
		// create empty map
		HashMap<Integer, BankAccount> map = new HashMap<>();

		// put(key, value) : this method add the key value pair to the map and return previous value associated with the key if present otherwise null

		System.out.println("added : put "+map.put(10, new BankAccount(10, AccountType.SAVING, 5000,LocalDate.parse("2010-04-23"), "Reema")));
		System.out.println("added : put "+map.put(101, new BankAccount(101, AccountType.CURRENT, 3500, LocalDate.parse("2011-06-21"), "Sameer")));
		System.out.println("added : put "+map.put(76, new BankAccount(76, AccountType.FD, 150000,LocalDate.parse("2009-04-01"), "Mohan")));
		System.out.println("added : put "+map.put(56, new BankAccount(56, AccountType.SAVING, 7800,LocalDate.parse("2020-04-07"), "Meera")));
		System.out.println("added : put "+map.put(10, new BankAccount(10, AccountType.SAVING, 9500,LocalDate.parse("2015-11-23"), "Riya")));

        System.out.println(map);
        return map;
	}
	
	 // static method to return populated map of bank account
	public static HashMap<Integer, BankAccount> populatedMapBYputIfAbsent(){
		// create empty map
		HashMap<Integer, BankAccount> map = new HashMap<>();

		// putIfAbsent(key, value) : this method add the key value pair to the map and return the previous value if the key is already present, otherwise null

		System.out.println("added : put "+map.putIfAbsent(10, new BankAccount(10, AccountType.SAVING, 5000,LocalDate.parse("2010-04-23"), "Reema")));
		System.out.println("added : put "+map.putIfAbsent(101, new BankAccount(101, AccountType.CURRENT, 3500, LocalDate.parse("2011-06-21"), "Sameer")));
		System.out.println("added : put "+map.putIfAbsent(76, new BankAccount(76, AccountType.FD, 150000,LocalDate.parse("2009-04-01"), "Mohan")));
		System.out.println("added : put "+map.putIfAbsent(56, new BankAccount(56, AccountType.SAVING, 7800,LocalDate.parse("2020-04-07"), "Meera")));
		System.out.println("added : put "+map.putIfAbsent(10, new BankAccount(10, AccountType.SAVING, 9500,LocalDate.parse("2015-11-23"), "Riya")));

	    System.out.println(map);
	    return map;
	}

	// static method to return account details 
	public static BankAccount findByAccountNo(HashMap<Integer, BankAccount> accounts, int accNo) {
		BankAccount account = accounts.get(accNo);
		if(account == null)
			throw new RuntimeException("Invalid account number!");
		return account;
	}

	// static method to return account detain of matching type
	public static HashMap<Integer, BankAccount> findByAccountType(HashMap<Integer, BankAccount> accounts,AccountType type) throws AccountHandlingException{
		 HashMap<Integer, BankAccount> typeAccounts= new HashMap<>();
		 for(BankAccount a : accounts.values())
				if(a.getType()==type) {
					typeAccounts.put(a.getAccNo(), a);
				}
			if(typeAccounts.isEmpty())
				throw new AccountHandlingException("No account of type "+type+" found!");
		
		return typeAccounts;
	}


	// 
		
	
	

}
