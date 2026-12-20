package com.CT.question1;

import java.util.Scanner;

public class Application {
    public static void main(String[] args){
        Scanner scanner=new Scanner(System.in);
        System.out.println("Enter a sentence: ");
        String sentence=scanner.nextLine();

        sentence=sentence.trim();
        sentence=sentence.replaceAll("\\."," ");
        sentence=sentence.replaceAll("\\,"," ");
        String[] words=sentence.split("\\s+");

        String maxWord=" ",minWord=" ";

        int max=0,min=999;

        for(String word:words){
            int len=word.length();
            if(len>max){
                max=len;
                maxWord=word;
            }
            if(len<min){
                min=len;
                minWord=word;
            }
        }
        System.out.println("Longest: "+maxWord+"\t | \t Length: "+maxWord.length());
        System.out.println("Smallest: "+minWord+"\t| \t Length: "+minWord.length());

        scanner.close();
    }
}
