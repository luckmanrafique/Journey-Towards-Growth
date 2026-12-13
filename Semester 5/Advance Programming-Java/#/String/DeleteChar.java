package String;

import java.util.Scanner;

public class DeleteChar {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Enter a sentence: ");
        StringBuilder sb = new StringBuilder(sc.nextLine());

        System.out.print("Enter position to delete: ");
        int pos = sc.nextInt();

        sb.deleteCharAt(pos);
        System.out.println("After delete: " + sb);

        sc.close();
    }
}