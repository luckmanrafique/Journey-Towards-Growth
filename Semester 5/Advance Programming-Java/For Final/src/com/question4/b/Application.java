package com.question4.b;

public class Application {
    public static void main(String[] args){
        NumberThread t1=new NumberThread();
        AlphabetTask task=new AlphabetTask();
        Thread t2=new Thread(task);

        t1.start();
        t2.start();
    }
}
