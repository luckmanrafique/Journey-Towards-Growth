package com.question3.b;

import java.util.Set;
import java.util.TreeSet;

public class Application {
    public static void main(String[] args){
        Set<Student> students=new TreeSet<>();
        students.add(new Student(103));
        students.add(new Student(101));
        students.add(new Student(102));
        students.add(new Student(101));
        students.add(new Student(105));
        students.add(new Student(103));

        System.out.println("Student IDs in stored order: ");
        for(Student student:students){
            System.out.println(student.id);
        }
    }
}
