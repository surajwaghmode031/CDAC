package com.app.exception;

@SuppressWarnings("serial")
public class InsufficientFund extends Exception {
	public InsufficientFund(String msg) {
		super(msg);
	}

}
