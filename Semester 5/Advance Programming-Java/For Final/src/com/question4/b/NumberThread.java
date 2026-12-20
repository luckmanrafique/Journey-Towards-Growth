package com.question4.b;

public class NumberThread  extends Thread{
    public void run(){
        String result="";
        for(int i=1;i<=5;i++){
            result+=i+" ";
        }
        System.out.println(result);
    }
}
