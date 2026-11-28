package com.app.services;

import com.app.bank.AccountType;

import com.app.bank.BankAccount;
import com.app.bank.CurrentAccount;
import com.app.bank.SavingAccount;
import com.app.exceptions.AccountNotFoundException;
import com.app.exceptions.DuplicateBankAccountException;
import com.app.exceptions.BankException;
import com.app.exceptions.InsufficientBalanceException;
import com.app.exceptions.validateAmountException;

import static com.app.utils.BankValidationRules.*;
 
public class BankServicesImpl implements BankServices {

	// array of bank accounts references
	private BankAccount[] accounts;
	// counter
	private int count;

	// constructor
	public BankServicesImpl(int a) {
		accounts = new BankAccount[a];
		count = 0;
	}

	@Override
	public String openSavingAccount(int accountNumber, double balance, String customerName, String phoneNumber,
			double interestRate) throws DuplicateBankAccountException, BankException {
		// validation
		validateAllInputs(accountNumber, balance, AccountType.SAVING, accounts, count);
		// create account object
		BankAccount account = new SavingAccount(accountNumber, balance, customerName, phoneNumber, AccountType.SAVING,
				interestRate);
		// add account reference in array
		accounts[count] = account;
		count++;
		return "Saving account opened successfully";
	}

	@Override
	public String openCurrentAccount(int accountNumber, double balance, String customerName, String phoneNumber,
			double overdraftLimit) throws DuplicateBankAccountException, BankException {
		validateAllInputs(accountNumber, balance, AccountType.CURRENT, accounts, count);
		BankAccount account = new CurrentAccount(accountNumber, balance, customerName, phoneNumber, AccountType.CURRENT,
				overdraftLimit);
		accounts[count] = account;
		count++;
		return "Current account opened successfully";
	}

	@Override
	public void displayAllAccounts() throws BankException {
		if (count == 0) {
			throw new BankException("No accounts found...");
		} else {
			for (int i = 0; i < count; i++) {
				System.out.println(accounts[i]);
			}
		}
	}

	@Override
	public void displayAccountByAccNo(int accNo) throws AccountNotFoundException {
		boolean found = false;
		for (int i = 0; i < count; i++) {
			if (accounts[i].getAccountNo() == accNo) {
				System.out.println(accounts[i].toString());
				found = true;
				break;
			}
		}
		if (!found) {
			throw new AccountNotFoundException("Invalid Account Number");
		}

	}

	@Override
	public String deposit(int accNo, double amount) throws AccountNotFoundException, validateAmountException {
		for (int i = 0; i < count; i++) {
			if (accounts[i].getAccountNo() == accNo) {
				accounts[i].deposit(amount);
				return "Amount deposited successfully";
			}
		}
		throw new AccountNotFoundException("Account not found");
	}

	@Override
	public String withdraw(int accNo, double amount) throws AccountNotFoundException, InsufficientBalanceException, validateAmountException, BankException {
		for (int i = 0; i < count; i++) {
			if (accounts[i].getAccountNo() == accNo) {
				accounts[i].withdraw(amount);
				return "Amount withdrawn successfully";
			}
		}

		throw new AccountNotFoundException("Account not found");
	}

}
