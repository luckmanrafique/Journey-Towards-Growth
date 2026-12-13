package com.test.bankSystem.account;

public class BankAccount {
    private String accountNumber;
    private double balance;

    public BankAccount(String accountNumber, double balance) {
        this.accountNumber = accountNumber;
        this.balance = balance;
    }

    public String getAccountNumber() {
        return accountNumber;
    }

    public void setAccountNumber(String accountNumber) {
        this.accountNumber = accountNumber;
    }

    public double getBalance() {
        return balance;
    }

    public void setBalance(double balance) {
        this.balance = balance;
    }

    public void withdraw(double amount){
        if(amount<=0 || amount> balance){
            System.out.println("Withdrawl Failed: "+ amount);
            return;
        }else {
            balance-=amount;
            System.out.println("Withdrawn: "+amount);
        }
    }
    public void deposit(double amount){
        if(amount<=0){
            System.out.println("Invalid Amount");
            return;
        }else{
            balance+=amount;
            System.out.println("Deposited: "+amount);
        }
    }
    public void displayInfo(){
        System.out.println("Account: "+accountNumber+" | "+"Balance: "+balance);
    }

}
