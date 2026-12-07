package com.app.tester;
import java.util.HashMap;
import java.util.Map;

import com.app.banking.BankAccount;
import static com.app.utils.CollectionUtils.*;

public class TestCollectionView {

    public static void main(String[] args) {
        // get populated sample map
        HashMap<Integer, BankAccount> map = populatedMap();

    // display only key
    System.out.println("Keys:");
    for (int i : map.keySet()) {
        System.out.println(i+" ");
    }
    // display only value
    System.out.println("Values:");
    for (BankAccount a : map.values()) {
        System.out.println(a);
    }
    // display both key and value
    System.out.println("Key-Value pairs:");
    for (Map.Entry<Integer, BankAccount> e : map.entrySet()) {
        System.out.println(e.getKey() + " : " + e.getValue());
    }

}

}
