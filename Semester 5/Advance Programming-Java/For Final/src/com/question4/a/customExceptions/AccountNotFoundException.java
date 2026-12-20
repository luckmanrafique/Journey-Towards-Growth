package com.question4.a.customExceptions;

public class AccountNotFoundException extends Exception{
    public AccountNotFoundException(String msg){
        super(msg);
    }
}
