package String;

import java.util.Scanner;

public class VowelConsonantWord {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter a sentence: ");
        String sentence = sc.nextLine();

        String[] words = sentence.split(" ");

        String maxVowel = "";
        String minVowel = "";
        String maxConsonant = "";
        String minConsonant = "";

        for (int i = 0; i < words.length; i++) {
            String w = words[i];

            if (w.length() == 0) {
                continue;
            }

            char first = w.charAt(0);

            // Vowel diye shuru
            if (first == 'a' || first == 'e' || first == 'i' || first == 'o' || first == 'u' ||
                    first == 'A' || first == 'E' || first == 'I' || first == 'O' || first == 'U') {

                if (maxVowel.equals("") || w.length() > maxVowel.length()) {
                    maxVowel = w;
                }
                if (minVowel.equals("") || w.length() < minVowel.length()) {
                    minVowel = w;
                }
            }
            // Consonant diye shuru
            else if ((first >= 'a' && first <= 'z') || (first >= 'A' && first <= 'Z')) {

                if (maxConsonant.equals("") || w.length() > maxConsonant.length()) {
                    maxConsonant = w;
                }
                if (minConsonant.equals("") || w.length() < minConsonant.length()) {
                    minConsonant = w;
                }
            }
        }

        // Vowel output
        if (maxVowel.equals("")) {
            System.out.println("No word starts with a vowel.");
        } else {
            System.out.println("Highest length word (Vowel): " + maxVowel + ", Length: " + maxVowel.length());
            System.out.println("Smallest length word (Vowel): " + minVowel + ", Length: " + minVowel.length());
        }

        // Consonant output
        if (maxConsonant.equals("")) {
            System.out.println("No word starts with a consonant.");
        } else {
            System.out.println("Highest length word (Consonant): " + maxConsonant + ", Length: " + maxConsonant.length());
            System.out.println("Smallest length word (Consonant): " + minConsonant + ", Length: " + minConsonant.length());
        }

        sc.close();
    }
}