package com.app.utils;

import com.app.exception.InsufficientFund;

public class BankValidationRule {
	public static final double MIN_BALANCE;
	
	static {
		MIN_BALANCE=1000;
	}

	//validate Balance
	public static double validateBalance(double balance) throws InsufficientFund {
		if(balance < MIN_BALANCE) {
			throw new InsufficientFund("Insufficient Funds..!!!");
		}
		return balance;
	}
	
	//
}
