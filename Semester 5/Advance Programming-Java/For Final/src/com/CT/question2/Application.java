package com.CT.question2;

import com.CT.question2.customException.InvalidWorkingHourException;
import com.CT.question2.customUtil.Performance;

import java.util.Scanner;

public class Application {
    public static void main(String[] args){
        try{
            Scanner scanner=new Scanner(System.in);
            System.out.println("Enter total employee: ");
            int n=scanner.nextInt();
            Performance.employeePerformance(n);
        }catch (InvalidWorkingHourException e){
            System.out.println("Custom exception: "+e.getMessage());
        }
    }
}
