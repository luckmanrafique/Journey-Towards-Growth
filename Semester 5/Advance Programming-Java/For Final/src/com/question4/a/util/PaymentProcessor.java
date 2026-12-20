package com.question4.a.util;

import com.question4.a.Customer;
import com.question4.a.customExceptions.AccountNotFoundException;
import com.question4.a.customExceptions.InsufficientBalanceException;

public class PaymentProcessor {
    public static void processPayment(Customer c) throws
            AccountNotFoundException,InsufficientBalanceException{
        if (c.payment<0){
            throw new IllegalArgumentException("Payment cannot be negative.");
        }
        if(!c.accountFound){
            throw new AccountNotFoundException("Customer account cannot found.");
        }
        if(c.balance<c.payment){
            throw new InsufficientBalanceException("Not enough balance for payment.");
        }
        System.out.println("Name: "+c.name);
        System.out.println("Payment successfull!");
    }
}
