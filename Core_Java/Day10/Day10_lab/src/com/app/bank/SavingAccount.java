package com.app.bank;

import static com.app.utils.BankValidationRules.*;

import com.app.exception.InsufficientBalanceException;
import com.app.exception.ValidateAmountException;
public class SavingAccount extends BankAccount {
	double interestRate;
	
	

	public SavingAccount(int accountNo, double balance, String customerName, String phoneNumber,AccountType accountType, double interestRate) {
		super(accountNo, balance, customerName, phoneNumber, accountType);
		this.interestRate = interestRate;
	}
	
	

	@Override
	public String toString() {
		return "SavingAccount ["+super.toString()+"interestRate=" + interestRate + "]";
	}





	public double getInterestRate() {
		return interestRate;
	}

	public void setInterestRate(double interestRate) {
		this.interestRate = interestRate;
	}
	
	// applyInterestRate
	public void applyInterestRate() {
		double interest = getBalance()*interestRate/100;
		setBalance(interest+getBalance());
		System.out.println("interestRate apply successfully....");
	}


	//withdraw
	@Override
	public void withdraw(double amount) throws ValidateAmountException, InsufficientBalanceException {
		validateAmount(amount,"withdraw");
		validateWithdraw(AccountType.SAVINGACCOUNT, getBalance(),amount);
		setBalance(getBalance()-amount);
		System.out.println(amount+" amount withdraw successfully...");
	}

}
