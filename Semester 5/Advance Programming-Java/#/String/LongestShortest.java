package String;

import java.util.Scanner;

public class LongestShortest {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        System.out.print("Enter a sentence: ");
        String[] words = sc.nextLine().trim().split("\\s+");

        String longest = words[0];
        String shortest = words[0];

        for (int i = 1; i < words.length; i++) {
            if (words[i].length() > longest.length()) {
                longest = words[i];
            }
            if (words[i].length() < shortest.length()) {
                shortest = words[i];
            }
        }
        System.out.println("Longest: " + longest);
        System.out.println("Shortest: " + shortest);
    }
}
// I love programming -> Longest: programming, Shortest: I