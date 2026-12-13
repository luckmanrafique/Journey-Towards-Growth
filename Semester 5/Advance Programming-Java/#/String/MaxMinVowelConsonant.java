package String;

import java.util.Scanner;

public class MaxMinVowelConsonant {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter first sentence: ");
        String s1 = sc.nextLine().toLowerCase();
        System.out.print("Enter second sentence: ");
        String s2 = sc.nextLine().toLowerCase();

        int v1 = 0, c1 = 0, v2 = 0, c2 = 0;

        for (int i = 0; i < s1.length(); i++) {
            char ch = s1.charAt(i);
            if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
                v1++;
            } else if (ch >= 'a' && ch <= 'z') {
                c1++;
            }
        }

        for (int i = 0; i < s2.length(); i++) {
            char ch = s2.charAt(i);
            if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
                v2++;
            } else if (ch >= 'a' && ch <= 'z') {
                c2++;
            }
        }

        System.out.println("\nSentence 1 -> Vowels: " + v1 + ", Consonants: " + c1);
        System.out.println("Sentence 2 -> Vowels: " + v2 + ", Consonants: " + c2);

        // Vowel max & min
        if (v1 > v2) {
            System.out.println("Maximum vowels: Sentence 1 (" + v1 + ")");
            System.out.println("Minimum vowels: Sentence 2 (" + v2 + ")");
        } else if (v2 > v1) {
            System.out.println("Maximum vowels: Sentence 2 (" + v2 + ")");
            System.out.println("Minimum vowels: Sentence 1 (" + v1 + ")");
        } else {
            System.out.println("Vowels are equal (" + v1 + ")");
        }

        // Consonant max & min
        if (c1 > c2) {
            System.out.println("Maximum consonants: Sentence 1 (" + c1 + ")");
            System.out.println("Minimum consonants: Sentence 2 (" + c2 + ")");
        } else if (c2 > c1) {
            System.out.println("Maximum consonants: Sentence 2 (" + c2 + ")");
            System.out.println("Minimum consonants: Sentence 1 (" + c1 + ")");
        } else {
            System.out.println("Consonants are equal (" + c1 + ")");
        }

        sc.close();
    }
}