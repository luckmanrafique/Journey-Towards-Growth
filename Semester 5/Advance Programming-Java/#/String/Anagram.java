package String;

import java.util.Arrays;
import java.util.Scanner;

public class Anagram {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        System.out.print("Enter first string: ");
        String s1 = sc.nextLine().replace(" ", "").toLowerCase();
        System.out.print("Enter second string: ");
        String s2 = sc.nextLine().replace(" ", "").toLowerCase();

        char[] a = s1.toCharArray();
        char[] b = s2.toCharArray();
        Arrays.sort(a);
        Arrays.sort(b);

        if (Arrays.equals(a, b)) {
            System.out.println("Anagram");
        } else {
            System.out.println("Not Anagram");
        }
    }
}
// listen, silent -> Anagram
/* char[] a = s1.toCharArray();
char[] b = s2.toCharArray();

for (int i = 0; i < a.length - 1; i++) {
    for (int j = 0; j < a.length - 1 - i; j++) {
        if (a[j] > a[j + 1]) {
            char temp = a[j];
            a[j] = a[j + 1];
            a[j + 1] = temp;
        }
    }
}

for (int i = 0; i < b.length - 1; i++) {
    for (int j = 0; j < b.length - 1 - i; j++) {
        if (b[j] > b[j + 1]) {
            char temp = b[j];
            b[j] = b[j + 1];
            b[j + 1] = temp;
        }
    }
} */
