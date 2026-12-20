package com.question1.b;
import java.util.LinkedList;
public class Application {
    public static void main(String[] args){
        LinkedList<Employee> employees=new LinkedList<>();
        employees.add(new Employee("101","Arif",30000));
        employees.add(new Employee("102","Nadia",32000));
        employees.add(new Employee("103","Rahim",28000));
        employees.add(new Employee("104","Mina",35000));
        employees.add(new Employee("105","Karim",40000));

        employees.removeFirst();
        Employee lastEmployee=employees.getLast();
        lastEmployee.display();

    }
}
