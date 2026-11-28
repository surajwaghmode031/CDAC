package com.app.service;

import com.app.bank.AccountType;
import com.app.bank.BankAccount;
import com.app.exception.AccountNotFoundException;
import com.app.exception.BankException;
import com.app.exception.DuplicateBankAccountException;
import com.app.exception.InsufficientBalanceException;
import com.app.exception.ValidateAmountException;

public interface BankService {
	BankAccount openSavingAccount(int accountNumber, double balance, String customerName, String phoneNumber, double interestRate) throws ValidateAmountException, DuplicateBankAccountException, BankException;

	BankAccount openCurrentAccount(int accountNumber, double balance, String customerName, String phoneNumber, double overdraftLimit) throws ValidateAmountException, DuplicateBankAccountException, BankException;

	void displayAllAccounts() throws BankException;

	void displayAccountByAccNo(int accNo) throws AccountNotFoundException, BankException;

	String withdraw(int accNo, double amount)throws AccountNotFoundException, InsufficientBalanceException,ValidateAmountException, BankException;

	String deposit(int accNo, double amount)throws AccountNotFoundException, InsufficientBalanceException, ValidateAmountException, BankException;
	
	String  transferFunds(int src, int dest, double amount) throws AccountNotFoundException, ValidateAmountException, InsufficientBalanceException;

	String closeAccount(int accNo) throws AccountNotFoundException;

	void applyInterestToSavingAccounts();

	void displayPhoneNumbers(AccountType type, double minBalance);

	void sortAccounts();

	void deleteCurrentAccounts();
}
