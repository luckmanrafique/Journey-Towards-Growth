package com.test.bankSystem.customer;
import com.test.bankSystem.account.BankAccount;

import java.util.ArrayList;
import java.util.List;

public class Customer {
    private String name;
    private String customerID;
    private List<BankAccount> accounts=new ArrayList<BankAccount>();

    public Customer(String name,String customerID){
        this.name=name;
        this.customerID=customerID;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getCustomerID() {
        return customerID;
    }

    public void setCustomerID(String customerID) {
        this.customerID = customerID;
    }

    public List<BankAccount> getAccounts() {
        return accounts;
    }

    public void setAccounts(List<BankAccount> accounts) {
        this.accounts = accounts;
    }

    public void addAccount(BankAccount account){
        accounts.add(account);
    }
    private BankAccount find(String number){
        for(BankAccount account:accounts){
            if(account.getAccountNumber().equals(number)) {return account;}
        }
        return null;
    }

    public void deposit(String number,double amount){
        BankAccount a=find(number);
        if(a!=null){
            a.deposit(amount);
        }else{
            System.out.println("Account not Found");
        }
    }
    public void withdraw(String number,double amount){
        BankAccount a=find(number);
        if(a!=null){
            a.withdraw(amount);
        }else{
            System.out.println("Account not found");
        }
    }
    public void displayInfo(){
        System.out.println("Customer: "+name+" ("+customerID+") ");
        for (BankAccount a:accounts){
            a.displayInfo();
        }
    }
}
