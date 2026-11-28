package com.app.bank;

import java.util.Objects;

import com.app.exceptions.BankException;
import com.app.exceptions.InsufficientBalanceException;
import com.app.exceptions.validateAmountException;

import static com.app.utils.BankValidationRules.*;
public abstract class BankAccount {
	private int accountNo;
	private double balance;
	private String customerName;
	private String phoneNumber;
	private AccountType accountType;
	
	
	// all argument constructor
	public BankAccount(int accountNo,double balance,String customerName,String phoneNumber,AccountType accountType) {
		this.accountNo=accountNo;
		this.balance=balance;
		this.customerName=customerName;
		this.phoneNumber=phoneNumber;
		this.accountType=accountType;
	}
	
	// pk constructor
	public BankAccount(int accountNo) {
		this.accountNo=accountNo;
	}

	public double getBalance() {
		return balance;
	}

	public void setBalance(double balance) {
		this.balance = balance;
	}

	public String getCustomerName() {
		return customerName;
	}

	public void setCustomerName(String customerName) {
		this.customerName = customerName;
	}

	public String getPhoneNumber() {
		return phoneNumber;
	}

	public void setPhoneNumber(String phoneNumber) {
		this.phoneNumber = phoneNumber;
	}

	public AccountType getAccountType() {
		return accountType;
	}

	public void setAccountType(AccountType accountType) {
		this.accountType = accountType;
	}

	public int getAccountNo() {
		return accountNo;
	}

	@Override
	public String toString() {
		return "accountNo=" + accountNo + ", balance=" + balance + ", customerName=" + customerName
				+ ", phoneNumber=" + phoneNumber + ", accountType=" + accountType ;
	}

	@Override
	public int hashCode() {
		return Objects.hash(accountNo);
	}

	@Override
	public boolean equals(Object obj) {
		// we need to down casting obj to bankAccount : use instanceof
		// then down cast :BankAccount bankAccount=(BankAccount)obj;
		if(obj instanceof BankAccount) {
			BankAccount bankAccount=(BankAccount)obj;
			return accountNo == bankAccount.accountNo;
		}
		return false;
	}
	
	// abstract method
	public abstract void withdraw(double amount) throws validateAmountException, InsufficientBalanceException, BankException;
	
	public void deposit(double amount) throws validateAmountException {
		validateAmount(amount, "deposit");
		setBalance(getBalance()+amount);
		System.out.println(amount+" amount deposite successfully....");
	}
	
	

}
