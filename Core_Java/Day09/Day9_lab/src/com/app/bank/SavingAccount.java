package com.app.bank;

import static com.app.utils.BankValidationRules.*;

import com.app.exceptions.BankException;
import com.app.exceptions.InsufficientBalanceException;
import com.app.exceptions.validateAmountException;
public class SavingAccount extends BankAccount {
	private double interestRate;

	public SavingAccount(int accountNo, double balance, String customerName, String phoneNumber,AccountType accountType, double interestRate) {
		super(accountNo, balance, customerName, phoneNumber, accountType);
		this.interestRate = interestRate;
	}

	public double getInterestRate() {
		return interestRate;
	}

	public void setInterestRate(double interestRate) {
		this.interestRate = interestRate;
	}
	
	public void applyInterestRate() {
		double interest=(getBalance()*interestRate)/100;
		setBalance(interest+getBalance());
		System.out.println("interestRate apply successfully....");
	}
	
	public void withdraw(double amount) throws  validateAmountException, InsufficientBalanceException, BankException {
		validateAmount(amount,"withdraw");
		validateMinBalance(amount);
		validateWithdraw(getBalance(), amount);
		setBalance(getBalance()-amount);

	}
	
	

}
