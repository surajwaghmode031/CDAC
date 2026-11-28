package com.app.exception;

//custom checked exception
@SuppressWarnings("serial")
public class DuplicateBankAccountException extends Exception {
	public DuplicateBankAccountException(String msg) {
		super(msg);
	}
}
