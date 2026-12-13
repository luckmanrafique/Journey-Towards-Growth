package String;

import java.util.Scanner;

public class CharFrequency {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        System.out.print("Enter a string: ");
        String s = sc.nextLine();

        int[] freq = new int[256];
        for (int i = 0; i < s.length(); i++) {
            freq[s.charAt(i)]++;
        }

        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            if (freq[ch] > 0 && ch != ' ') {
                System.out.println(ch + " = " + freq[ch]);
                freq[ch] = 0;   // to avoid printing again
            }
        }
    }
}
// hello -> h=1, e=1, l=2, o=1