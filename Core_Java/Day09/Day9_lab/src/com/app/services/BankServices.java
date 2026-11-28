package com.app.services;

import com.app.exceptions.AccountNotFoundException;
import com.app.exceptions.DuplicateBankAccountException;
import com.app.exceptions.BankException;
import com.app.exceptions.InsufficientBalanceException;
import com.app.exceptions.validateAmountException;

public interface BankServices {

	String openSavingAccount(int accountNumber, double balance, String customerName, String phoneNumber, double interestRate) throws DuplicateBankAccountException, BankException;

	String openCurrentAccount(int accountNumber, double balance, String customerName, String phoneNumber, double overdraftLimit) throws DuplicateBankAccountException, BankException;

	void displayAllAccounts() throws BankException;
	
	void displayAccountByAccNo(int accNo) throws AccountNotFoundException;
	
	String deposit(int accNo,double amount)throws AccountNotFoundException, validateAmountException;

	String withdraw(int accNo,double amount)throws AccountNotFoundException,InsufficientBalanceException, validateAmountException, BankException;
}
	
	

