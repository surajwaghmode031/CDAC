package com.app.banking;

import java.time.LocalDate;

import com.app.exception.InsufficientFund;

import static com.app.utils.BankValidationRule.*;

public class BankAccount {
	private int accNo;
	private AccountType type;
	private double balance;
	private LocalDate creationDate;
	private String customerName;
	
	
	
	public BankAccount(int accNo, AccountType type, double balance, LocalDate creationDate, String customerName) {
		super();
		this.accNo = accNo;
		this.type = type;
		this.balance = balance;
		this.creationDate = creationDate;
		this.customerName = customerName;
	}



	@Override
	public String toString() {
		return "BankAccount [accNo=" + accNo + ", type=" + type + ", balance=" + balance + ", creationDate="
				+ creationDate + ", customerName=" + customerName + "]";
	}
	
	
	// deposit fund
	private void deposit(double amount) {
		balance+=amount;
	}
	
	// withdraw amount
	public void withdraw(double amount) throws InsufficientFund {
		validateBalance(balance-amount);
		balance-=amount;
	}
	
	// transfer fund
	public void transferFunds(BankAccount dest,double transferAmount) throws InsufficientFund {
		// withdraw from source account
		this.withdraw(transferAmount);
		dest.deposit(transferAmount);
	}



    public AccountType getType() {
        return type;
    }



    public double getBalance() {
		return balance;
    }



    public int getAccNo() {
        return accNo;
    }



	public LocalDate getCreationDate() {
		return creationDate;
	}

}
