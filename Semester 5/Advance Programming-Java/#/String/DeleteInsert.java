package String;

import java.util.Scanner;

public class DeleteInsert {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter a sentence: ");
        StringBuilder sb = new StringBuilder(sc.nextLine());

        // Delete
        System.out.print("Enter position to delete: ");
        int delPos = sc.nextInt();
        sb.deleteCharAt(delPos);
        System.out.println("After delete: " + sb);

        // Insert
        System.out.print("Enter position to insert: ");
        int insPos = sc.nextInt();
        System.out.print("Enter character to insert: ");
        char ch = sc.next().charAt(0);
        sb.insert(insPos, ch);
        System.out.println("After insert: " + sb);

        sc.close();
    }
}