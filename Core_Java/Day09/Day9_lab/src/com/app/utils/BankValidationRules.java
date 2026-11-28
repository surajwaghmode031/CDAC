package com.app.utils;

import com.app.bank.AccountType;

import com.app.bank.BankAccount;
import com.app.exceptions.*;

public class BankValidationRules {

	// minimum balance for saving account
	public static final double MIN_BALANCE = 5000;

	public static void validateAmount(double amount, String msg) throws validateAmountException {
		// amount should be >0
		if (amount <= 0) {
			throw new validateAmountException(msg + "amount should be greter than 0");
		}
	}

	public static void validateWithdraw(double balance, double amount) throws InsufficientBalanceException {
		if (balance - amount < 0) {
			throw new InsufficientBalanceException("Insufficient balance.., we cant withdraw " + amount + " amount");
		}
	}

	
	public static void validateDuplicateAccount(int accNo, BankAccount[] bankAccounts, int count)
			throws DuplicateBankAccountException {
		for (int i = 0; i < count; i++) {
			if(bankAccounts[i].getAccountNo()==accNo){
    throw new DuplicateBankAccountException("Duplicate account number");
}
		}
	}

	public static void validateMinBalance(double balance) throws BankException {
		if (balance < MIN_BALANCE) {
			throw new BankException("Saving account balance must be greater than 5000");
		}
	}
	
	public static void validateBankLimit(BankAccount[]accounts,int count) throws BankException {
		if(count==accounts.length) {
			throw new BankException("Account Limit is Complete");
		}
	}
	
	public static void validateAllInputs(int accountNumber,double balance,AccountType accountType,BankAccount[]accounts,int count) throws DuplicateBankAccountException, BankException {
		validateDuplicateAccount(accountNumber, accounts, count);
		validateBankLimit(accounts,count);
		if(accountType==AccountType.SAVING) {
			validateMinBalance(balance);
		}
	}
}
