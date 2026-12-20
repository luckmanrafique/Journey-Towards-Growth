package com.question2.a;

public class Student <T,U,V>{
    T id;
    U name;
    V cgpa;
    Student(T id,U name,V cgpa){
        this.id=id;
        this.name=name;
        this.cgpa=cgpa;
    }
    void display(){
        System.out.println("ID: "+this.id+
                "\nName: "+this.name+
                "\nCGPA: "+this.cgpa);
    }
}
