package com.CT.question2.customUtil;

import com.CT.question2.customException.InvalidWorkingHourException;

import java.util.Scanner;

public class Performance {
    public static void employeePerformance(int n) throws InvalidWorkingHourException {
        try{
            Scanner scanner=new Scanner(System.in);
            int arr[] =new int[n];
            int sum=0;

            for(int i=0;i<n;i++){
                System.out.println("Enter working hours: ");
                arr[i]=scanner.nextInt();

                if(arr[i]>240){
                    throw new InvalidWorkingHourException("Working hour cannot exceed 240.");
                }
                if (arr[i]<0){
                    throw new InvalidWorkingHourException("Working hour cannot be negative.");
                }
                sum=sum+arr[i];
            }
            int avg=sum/n;
            System.out.println("Average woring hours: "+avg);
            System.out.println("Enter array index: ");
            int index=scanner.nextInt();
            System.out.println("Selected hours: "+arr[index]);
            scanner.close();
        }catch (NegativeArraySizeException e){
            System.out.println("Negative array size: "+e.getMessage());
        }catch (ArrayIndexOutOfBoundsException e){
            System.out.println("Invalid array index: "+e.getMessage());
        }catch (ArithmeticException e){
            System.out.println("Division by zero: "+e.getMessage());
        }
    }
}
