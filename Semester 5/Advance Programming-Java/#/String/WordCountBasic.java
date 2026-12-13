package String;

import java.util.Scanner;

public class WordCountBasic {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter a sentence: ");
        String s = sc.nextLine();

        int count = 0;
        String word = "";

        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);

            if (ch != ' ') {
                word = word + ch;          // shobdo gothon hocche
            } else {
                if (word.length() > 0) {   // shobdo shesh hoyeche
                    count++;
                    System.out.println("Word " + count + ": " + word + " (length " + word.length() + ")");
                    word = "";
                }
            }
        }

        // shesh shobdo, karon shesh e space thake na
        if (word.length() > 0) {
            count++;
            System.out.println("Word " + count + ": " + word + " (length " + word.length() + ")");
        }

        System.out.println("Total words: " + count);
        sc.close();
    }
}