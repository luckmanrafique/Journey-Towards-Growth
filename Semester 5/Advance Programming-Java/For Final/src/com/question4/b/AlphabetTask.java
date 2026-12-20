package com.question4.b;

public class AlphabetTask implements Runnable{
    public void run(){
        String result="";
        for(char ch='A';ch<='E';ch++){
            result+=ch+" ";
        }
        System.out.println(result);
    }
}
