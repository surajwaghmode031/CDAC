package com.app.utils;

import java.util.ArrayList;

import com.app.bank.AccountType;
import com.app.bank.BankAccount;
import com.app.exception.InsufficientBalanceException;
import com.app.exception.ValidateAmountException;
import com.app.exception.BankException;
import com.app.exception.DuplicateBankAccountException;

public class BankValidationRules {
	
	private static double MINIMUMBALANCE=5000;
	
	//validateAmount
	public static void validateAmount(double amount, String msg) throws ValidateAmountException {
		if(amount<0) {
			throw new ValidateAmountException(msg+" amount should be greter than 0");
		}
	}
	
	//valideMinimumBalance
	public static void valideMinimumBalance(double balance) throws ValidateAmountException {
		
		if(balance<=MINIMUMBALANCE) {
			throw new ValidateAmountException("Saving account minimum balance must be greater than 5000");
		}
	}
	
	//validatewithdraw
	public static void validateWithdraw(AccountType type,double balance,double amount) throws InsufficientBalanceException {
		if(type==AccountType.SAVINGACCOUNT) {
		if((balance-amount)<MINIMUMBALANCE) {
			throw new InsufficientBalanceException("Insufficient balance.., we cant withdraw " + amount + " amount");
		}
		}else {
			if((balance-amount)<0) {
				throw new InsufficientBalanceException("Insufficient balance.., we cant withdraw " + amount + " amount");
			}
		}
	}
	
	public static void validateDuplicateAccount(ArrayList<BankAccount> accounts,int accNo) throws DuplicateBankAccountException {
		for(BankAccount b:accounts) {
			if(accNo==b.getAccountNo()) {
				throw new DuplicateBankAccountException("Duplicate account number...");
			}
		}
	}
	
	
	
	public static void validateAll(int acountNumber,double balance,ArrayList<BankAccount> accounts, AccountType type) throws ValidateAmountException, DuplicateBankAccountException, BankException {
		if(type==AccountType.SAVINGACCOUNT) {
			valideMinimumBalance(balance);
			validateDuplicateAccount(accounts,acountNumber);
		}
		
		
	}

}
