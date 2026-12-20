package com.question4.a;

import com.question4.a.customExceptions.AccountNotFoundException;
import com.question4.a.customExceptions.InsufficientBalanceException;
import com.question4.a.util.PaymentProcessor;

public class Application {
    public static void main(String[] args) {
        Customer[] customers = {
                new Customer("Anika", true, 5000, 2000),
                new Customer("Unknown", false, 3000, 1000),
                new Customer("Fahim", true, 500, 1000)
        };
        for(int i=0;i<customers.length;i++){
            System.out.println("Processing customer "+(i+1)+": ");
            try {
                PaymentProcessor.processPayment(customers[i]);
            }catch (AccountNotFoundException e){
                System.out.println("Error: "+e.getMessage()+
                        " skipping this customer.");
            } catch (InsufficientBalanceException e) {
                System.out.println("Exception caught: "+e.getMessage());
            }catch (IllegalArgumentException e){
                System.out.println("Invalid payment: "+e.getMessage());
            }
            System.out.println();
        }
    }
}
