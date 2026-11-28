package com.app.core;

import java.util.Date;

public class AdharCard {
	private String cardNo;
	private Date creationDate;
	private String location;

	public AdharCard(String cardNo, Date creationDate, String location) {
		super();
		this.cardNo = cardNo;
		this.creationDate = creationDate;
		this.location = location;
	}

	@Override
	public String toString() {
		return "AdharCard [cardNo=" + cardNo + ", creationDate=" + creationDate + ", location=" + location + "]";
	}
}