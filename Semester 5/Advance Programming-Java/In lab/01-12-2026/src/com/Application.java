package com;

public class Application {
    public static <T extends Comparable<T>> void findMax(T[] arr){
        T max=arr[0];
        T min=arr[0];
        for(int i=0;i<arr.length;i++){
            if(arr[i].compareTo(max)>0) max=arr[i];
            if(arr[i].compareTo(min)<0) min=arr[i];
        }
        System.out.println("Maximum: "+max+"\nMinimum: "+min);

    }
    public static void main(String[] args){
        Integer[] array={5,2,6,3,85,1};
        findMax(array);
        Double[] dArray={1.2,0.5,20.6,13.6};
        findMax(dArray);
        String[] test={"Hello","A","Z"};
        findMax(test);
    }
}
