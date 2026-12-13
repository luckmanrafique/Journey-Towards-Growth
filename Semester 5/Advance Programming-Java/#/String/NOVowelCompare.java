package String;
import java.util.Scanner;

public class NOVowelCompare {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter first sentence: ");
        String s1 = sc.nextLine().toLowerCase();
        System.out.print("Enter second sentence: ");
        String s2 = sc.nextLine().toLowerCase();

        int v1 = 0, c1 = 0, sp1 = 0;
        int v2 = 0, c2 = 0, sp2 = 0;

        // First sentence
        for (int i = 0; i < s1.length(); i++) {
            char ch = s1.charAt(i);
            if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
                v1++;
            } else if (ch >= 'a' && ch <= 'z') {
                c1++;
            } else if (ch == ' ') {
                sp1++;
            }
        }

        // Second sentence
        for (int i = 0; i < s2.length(); i++) {
            char ch = s2.charAt(i);
            if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
                v2++;
            } else if (ch >= 'a' && ch <= 'z') {
                c2++;
            } else if (ch == ' ') {
                sp2++;
            }
        }

        System.out.println("\nSentence 1 -> Vowels: " + v1 + ", Consonants: " + c1 + ", Spaces: " + sp1);
        System.out.println("Sentence 2 -> Vowels: " + v2 + ", Consonants: " + c2 + ", Spaces: " + sp2);

        if (v1 > v2) {
            System.out.println("Sentence 1 has more vowels.");
        } else if (v2 > v1) {
            System.out.println("Sentence 2 has more vowels.");
        } else {
            System.out.println("Both have equal vowels.");
        }

        sc.close();
    }
}
