package com.app.exceptions;

//custom checked exception
@SuppressWarnings("serial")
public class DuplicateBankAccountException extends Exception {
	public DuplicateBankAccountException(String msg) {
		super(msg);
	}
}
