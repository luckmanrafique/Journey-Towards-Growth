package com.test.bankSystem;

import com.test.bankSystem.account.BankAccount;
import com.test.bankSystem.customer.Customer;

public class Application {
    public static void main(String[] args){
        Customer c=new Customer("Rahim","c001");
        BankAccount acc=new BankAccount("A100",5000);
        c.addAccount(acc);
        c.deposit("A100",2000);
        c.withdraw("A100",1000);
        c.withdraw("A100",10000);
        c.displayInfo();

    }
}
