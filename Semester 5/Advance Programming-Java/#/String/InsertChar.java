package String;

import java.util.Scanner;

public class InsertChar {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter a sentence: ");
        StringBuilder sb = new StringBuilder(sc.nextLine());

        System.out.print("Enter position to insert: ");
        int pos = sc.nextInt();

        System.out.print("Enter character to insert: ");
        char ch = sc.next().charAt(0);

        sb.insert(pos, ch);
        System.out.println("After insert: " + sb);

        sc.close();
    }
}