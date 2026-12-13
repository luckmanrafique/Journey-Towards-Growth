package String;
import java.util.Scanner;

public class VowelCompare {

    static int countChars(String s, String label) {
        int vowel = 0, consonant = 0, digit = 0, space = 0, other = 0;

        for (int i = 0; i < s.length(); i++) {
            char ch = Character.toLowerCase(s.charAt(i));

            if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
                vowel++;
            } else if (ch >= 'a' && ch <= 'z') {
                consonant++;
            } else if (ch >= '0' && ch <= '9') {
                digit++;
            } else if (ch == ' ') {
                space++;
            } else {
                other++;
            }
        }

        System.out.println("\n" + label + ": \"" + s + "\"");
        System.out.println("Vowels     : " + vowel);
        System.out.println("Consonants : " + consonant);
        System.out.println("Digits     : " + digit);
        System.out.println("Spaces     : " + space);
        System.out.println("Others     : " + other);

        return vowel;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter first sentence: ");
        String s1 = sc.nextLine();
        System.out.print("Enter second sentence: ");
        String s2 = sc.nextLine();

        int v1 = countChars(s1, "Sentence 1");
        int v2 = countChars(s2, "Sentence 2");

        System.out.println();
        if (v1 > v2) {
            System.out.println("Sentence 1 has more vowels (" + v1 + " vs " + v2 + ")");
        } else if (v2 > v1) {
            System.out.println("Sentence 2 has more vowels (" + v2 + " vs " + v1 + ")");
        } else {
            System.out.println("Both sentences have equal vowels (" + v1 + ")");
        }

        sc.close();
    }
}