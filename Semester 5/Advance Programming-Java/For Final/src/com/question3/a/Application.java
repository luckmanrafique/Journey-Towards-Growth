package com.question3.a;
import java.util.Scanner;
public class Application {
    public static void main(String[] args){
        Scanner scanner=new Scanner(System.in);
        final int PRICE_PER_TICKET=500;

        try{
            System.out.println("Enter number of tickets: ");
            int tickets=scanner.nextInt();

            if(tickets<0){
                throw new IllegalArgumentException("Invalid number of tickets.");
            }else if(tickets==0){
                throw new IllegalArgumentException("No tickets selected.");
            }
            int totalCost=tickets*PRICE_PER_TICKET;
            System.out.println("Total cost: "+totalCost);
        }catch (IllegalArgumentException e){
            System.out.println("Error: "+e.getMessage());
        }finally {
            System.out.println("Booking process completed.");
        }
        scanner.close();
    }
}
