package com.app.exception;

@SuppressWarnings("serial")
public class AccountNotFoundException extends Exception {
	public AccountNotFoundException(String msg) {
		super(msg);
	}
}
