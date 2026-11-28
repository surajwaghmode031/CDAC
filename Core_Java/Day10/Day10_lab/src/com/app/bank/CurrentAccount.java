package com.app.bank;

import static com.app.utils.BankValidationRules.*;

import com.app.exception.InsufficientBalanceException;
import com.app.exception.ValidateAmountException;

public class CurrentAccount extends BankAccount {
	private double overdraftLimit;
	
	
	public CurrentAccount(int accountNo, double balance, String customerName, String phoneNumber,AccountType accountType, double overdraftLimit) {
		super(accountNo, balance, customerName, phoneNumber, accountType);
		this.overdraftLimit = overdraftLimit;
	}


	public double getOverdraftLimit() {
		return overdraftLimit;
	}


	public void setOverdraftLimit(double overdraftLimit) {
		this.overdraftLimit = overdraftLimit;
	}


	@Override
	public String toString() {
		return "CurrentAccount [ "+super.toString()+" overdraftLimit=" + overdraftLimit + "]";
	}





	@Override
	public void withdraw(double amount) throws ValidateAmountException, InsufficientBalanceException {
		validateAmount(amount,"withdraw");
		if((getBalance()-amount)<0) {
			useOverdraftFacility(amount);
		} else {
			setBalance(getBalance()-amount);
			System.out.println(amount+" amount withdraw succesfully...");
		}

	}
	
	private void useOverdraftFacility(double amount) throws InsufficientBalanceException {
		if(getBalance()-amount>=(-overdraftLimit)) {
			setBalance(getBalance()-amount);
			System.out.println("amount " + amount + " withdraw successfully using overdraftLimit...");
		}else {
			validateWithdraw(AccountType.CUREENTACCOUNT,getBalance(),amount);
		}
	}

}
