package com.question1.b;

public class Employee {
    private String id;
    private String name;
    double salary;
    Employee(String id,String name,double salary){
        this.id=id;
        this.name=name;
        this.salary=salary;
    }
    void display(){
        System.out.println("ID: "+this.id+
                "\nName: "+this.name+
                "\nSalary: "+this.salary);
    }
}
