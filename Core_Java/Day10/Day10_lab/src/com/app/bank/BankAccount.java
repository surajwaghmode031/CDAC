package com.app.bank;

import java.util.Objects;

import com.app.exception.InsufficientBalanceException;
import com.app.exception.ValidateAmountException;

import static com.app.utils.BankValidationRules.*;
public abstract class BankAccount {
	int accountNo;
	double balance;
	String customerName;
	String phoneNumber;
	AccountType accountType;

	public BankAccount(int accountNo, double balance, String customerName, String phoneNumber,AccountType accountType) {
		this.accountNo = accountNo;
		this.balance = balance;
		this.customerName = customerName;
		this.phoneNumber = phoneNumber;
		this.accountType = accountType;
	}

	public double getBalance() {
		return balance;
	}

	public void setBalance(double balance) {
		this.balance = balance;
	}

	public String getPhoneNumber() {
		return phoneNumber;
	}

	public void setPhoneNumber(String phoneNumber) {
		this.phoneNumber = phoneNumber;
	}

	public int getAccountNo() {
		return accountNo;
	}

	public String getCustomerName() {
		return customerName;
	}

	public AccountType getAccountType() {
		return accountType;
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

	// equals
	@Override
	public boolean equals(Object obj) {
		if(obj instanceof BankAccount) {
			BankAccount otherAccount=(BankAccount)obj;
			return this.accountNo==otherAccount.accountNo;
		}
		return false;
	}
	
	// withdraw 
	public abstract void withdraw(double amount) throws ValidateAmountException, InsufficientBalanceException;
	
	// deposit
	public void deposit(double amount) throws ValidateAmountException {
		validateAmount(amount,"deposit");
		setBalance(getBalance()+amount);
		System.out.println(amount+" amount deposite successfully....");
	}
	
	
}
