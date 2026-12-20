package com.question2.b;

import java.io.*;
import java.util.*;

public class Application {
    public static void main(String[] args){
        try{
            BufferedReader br=new BufferedReader(new FileReader("E:\\#\\Journey-Towards-Growth\\Semester 5\\Advance Programming-Java\\For Final\\src\\com\\question2\\b\\products.txt"));

            String line=br.readLine();
            br.close();

            String[] words=line.split(" ");
            StringBuilder result=new StringBuilder();

            for(String word:words){
                word=word.toUpperCase();
                word=word.replaceAll("[AEIOU]","#");

                if(result.length()>0){
                    result.append(" ");
                }
                result.append(word);
            }
            BufferedWriter bw=new BufferedWriter(new FileWriter("E:\\#\\Journey-Towards-Growth\\Semester 5\\Advance Programming-Java\\For Final\\src\\com\\question2\\b\\transformed.txt"));
            bw.write(result.toString());
            bw.close();
            System.out.println("File Processed Successfully.");
        } catch (IOException e) {
            System.out.println("File error: "+e.getMessage());
        }
    }
}
