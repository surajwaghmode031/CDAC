package com.app.service;

import com.app.bank.AccountType;

import com.app.bank.BankAccount;
import com.app.bank.CurrentAccount;
import com.app.bank.SavingAccount;
import com.app.exception.BankException;
import com.app.exception.DuplicateBankAccountException;
import com.app.exception.ValidateAmountException;
import com.app.exception.InsufficientBalanceException;
import com.app.exception.AccountNotFoundException;

import static com.app.utils.BankValidationRules.*;

import java.util.ArrayList;
import java.util.Iterator;

public class BankServiceImpl implements BankService {

	ArrayList<BankAccount>accounts;
	
	public BankServiceImpl() {
		accounts= new ArrayList<>();
	}
	
	
	private BankAccount findAccount(int accNo) throws AccountNotFoundException {
		for(BankAccount acc: accounts) {
			if(acc.getAccountNo()==accNo) {
				return acc;
				}
			}
		throw new AccountNotFoundException("Account not found...");
		}   
	

	@Override
	public BankAccount openSavingAccount(int accountNumber, double balance, String customerName, String phoneNumber,double interestRate) throws ValidateAmountException, DuplicateBankAccountException, BankException {
		validateAll(accountNumber,balance,accounts,AccountType.SAVINGACCOUNT);
		BankAccount account=new SavingAccount(accountNumber, balance,customerName, phoneNumber,AccountType.SAVINGACCOUNT, interestRate);
		accounts.add(account);
		System.out.println("Saving account opened successfully");
		return account;
	}

	@Override
	public BankAccount openCurrentAccount(int accountNumber, double balance, String customerName, String phoneNumber,double overdraftLimit) throws ValidateAmountException, DuplicateBankAccountException, BankException {
		validateAll(accountNumber,balance,accounts,AccountType.SAVINGACCOUNT);
		BankAccount account=new CurrentAccount(accountNumber, balance,customerName, phoneNumber,AccountType.CUREENTACCOUNT, overdraftLimit);
		accounts.add(account);
		System.out.println("Current account opened successfully");
		return account;
	}
	
	
	@Override
	public void displayAllAccounts() throws BankException {
		if (accounts.isEmpty()) {
			throw new BankException("No accounts found...");
		} else {
			for (BankAccount acc:accounts) {
				System.out.println(acc);
			}
		}
	}
	
	@Override
	public void displayAccountByAccNo(int accNo) throws AccountNotFoundException, BankException {

		if (accounts.isEmpty()) {
			throw new BankException("No accounts found...");
		} else {
			BankAccount acc = findAccount(accNo);
				System.out.println(acc);
			}
		}
	
	
		@Override
		public String withdraw(int accNo, double amount) throws AccountNotFoundException, InsufficientBalanceException, ValidateAmountException, BankException {
			// Using for loop
			for (int i = 0; i < accounts.size(); i++) {
				if (accounts.get(i).getAccountNo() == accNo) {
					accounts.get(i).withdraw(amount);
					System.out.println("Total Balance after withdraw : "+accounts.get(i).getBalance());
					return "Amount withdrawn successfully";
				}
			}

			throw new AccountNotFoundException("Account not found");
		}
		
		@Override
		public String deposit(int accNo, double amount) throws AccountNotFoundException, InsufficientBalanceException, ValidateAmountException, BankException {
			// using for-Each
			for (BankAccount acc: accounts) {
				if (acc.getAccountNo() == accNo) {
					acc.deposit(amount);
					System.out.println(" Total Balance after deposit : "+acc.getBalance());
					return "Amount deposit successfully";
				}
			}

			throw new AccountNotFoundException("Account not found");
		}
		
		
		
		
		@Override
		public String  transferFunds(int sourceAccNo, int destAccNo, double amount) throws AccountNotFoundException, ValidateAmountException, InsufficientBalanceException{
			BankAccount sourceAcc= findAccount(sourceAccNo);
			BankAccount destAcc= findAccount(destAccNo);
			sourceAcc.withdraw(amount);
			destAcc.deposit(amount);
			return (amount+" fund tranfet successfully");
			
		}
		

		@Override
		public String closeAccount(int accNo) throws AccountNotFoundException {
			BankAccount acc=findAccount(accNo);
			accounts.remove(acc);
			System.out.println(acc);
			return"Account colsed succesfully....!";
		}
		
		private AccountType checkAccountType(AccountType type) {
			if(AccountType.SAVINGACCOUNT==type) {
				return AccountType.SAVINGACCOUNT;
			}
			return AccountType.CUREENTACCOUNT;
		}

		@Override
		public void applyInterestToSavingAccounts() {
			for(BankAccount acc : accounts) {
				if(acc instanceof SavingAccount) {
					SavingAccount sa=(SavingAccount)acc;
					sa.applyInterestRate();
				}
			}
			System.out.println("Interest Rate Apply To All Saving Account");	
		}

		@Override
		public void displayPhoneNumbers(AccountType type, double minBalance) {
			for(BankAccount acc : accounts) {
				if(acc.getAccountType()==type && acc.getBalance()>minBalance) {
					acc.getPhoneNumber();
				}
			}
			System.out.println("All PhoneNumber of "+type+" accounts with "+minBalance+" minimum balance displayed successfully");
			
		}

		@Override
		public void sortAccounts() {
			
			
		}

		@Override
		public void deleteCurrentAccounts() {
			Iterator<BankAccount>itr = accounts.iterator();
			while(itr.hasNext()) {
				BankAccount acc =itr.next();
				if(acc instanceof CurrentAccount) {
					itr.remove();
				}
			}
			}
		}


	



