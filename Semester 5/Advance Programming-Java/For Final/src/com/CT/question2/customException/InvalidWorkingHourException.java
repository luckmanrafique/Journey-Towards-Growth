package com.CT.question2.customException;

public class InvalidWorkingHourException extends RuntimeException{
    public InvalidWorkingHourException(String msg){
        super(msg);
    }
}
