package com.tester;
// in this class we are going to demonstrate HAS-A relation between Employee and AdharCard class
// HAS-A relation : Employee HAS-A AdharCard
// aggregation : Employee HAS-A AdharCard : weak association : Employee and AdharCard can exist independently


import com.app.core.AdharCard;
import java.util.Date;
public class TestAssociation {

	public static void main(String[] args) {
		// can you create AdharCard instance directly? : YES  : lose coupling, so we can create AdharCard instance directly without creating Employee instance
		AdharCard card=new AdharCard("ABCD1234567",new Date(), "Mumbai");

	}

}
