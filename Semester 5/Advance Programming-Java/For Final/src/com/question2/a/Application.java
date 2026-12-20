package com.question2.a;

public class Application {
    public static void main(String[] args){
        Student<Integer,String,Double> student=new Student<>(101,"Arif",3.75);
        student.display();
    }
}
