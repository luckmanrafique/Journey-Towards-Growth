package com.question3.b;

public class Student implements Comparable<Student>{
    int id;
    Student(int id){
        this.id=id;
    }
    public int compareTo(Student other){
        return Integer.compare(this.id,other.id);
    }
}
