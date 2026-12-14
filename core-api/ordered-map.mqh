//+------------------------------------------------------------------+
//|                                                   OrderedMap.mqh |
//|                                Copyright 2023, Vladefix Software |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
//+                                                                  |
//+ This file is part of Vladefix's fx-api framework                 |
//+                                                                  |
//+ fx-api framework is free software: you can redistribute it and/or|
//+ modify it under the terms of the GNU General Public License as   |
//+ published by the Free Software Foundation, either version 3 of   |
//+ the License, or (at your option) any later version.              |
//+                                                                  |
//+ This program is distributed in the hope that it will be useful,  |
//+ but WITHOUT ANY WARRANTY; without even the implied warranty of   |
//+ MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.             |
//+                                                                  |
//+ See the full license at:                                         |
//+ https://github.com/vladefix/fx-api/blob/main/LICENSE             |
//+                                                                  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Vladefix Software"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include "iterator.mqh"

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+

template <typename V>

class OrderedMap {

private:

   int buff;

   string keys [];
   //V* values[];
   V* values[];

   int iteratorIndex;
   bool iterating;
   
   bool clearable;
   
   int binarySearch(string search, int l, int r) {
   
     if (r >=l ) {
     
         int mid = l + (r - l)/2;
         
         if(mid < 0 || mid >= ArraySize(keys))
            return -1;

         // If the element is present at the 
         // middle itself
         string test = keys[mid];
         int dir = StringCompare(test, search, false);
         
         if ( dir == 0)
            return mid;

         // If element is smaller than mid, then 
         // it can only be present in left subarray
         if (dir > 0)
            return binarySearch(search, l, mid-1);

         // Else the element can only be present
         // in right subarray
         return binarySearch(search, mid+1, r);
     }

     // We reach here when element is not present
     //  in array
     return -1;
   }

public:
   OrderedMap(bool);
   ~OrderedMap();
   
   int find(string key){
      
      return binarySearch(key, 0, buff-1);
   }
   
   string getByIndex(int index){
      
      return keys[index];
   }
   
   V* put(string key, V* value){
 
  
      int existingPos = find(key);
      
      if(existingPos > -1){
         V* toBeDeleted = values[existingPos];
         
         delete toBeDeleted;
         
         values[existingPos] = value;
         return value;
      }
         
      ArrayResize(keys,    buff + 1, 1);
      ArrayResize(values,  buff + 1, 1);
      
      keys[buff] = key;
      values[buff]  = value;
      
      buff++;
      
      int i, j;
      string test;
      V* val; 

      for (i = 1; i < buff; i++) {
      
          test = keys[i];
          val = values[i];
          j = i-1;
    
          // Move elements of arr[0..i-1], that are
          // greater than key, to one position ahead
          // of their current position 
          while (j >= 0 && StringCompare(keys[j], test) > 0) {
          
              keys[j+1] = keys[j];
              values[j+1] = values[j];
              j = j-1;
          }
          keys[j+1] = test;
          values[j+1] = val;
      }
      
      return value;
   }
   
   V* first(){
   
      int existingPos = 0;
      
      if(existingPos > -1)
         return values[existingPos];
      
      return NULL;
   }

   V* get(string key){
   
      int existingPos = find(key);
      
      if(existingPos > -1)
         return values[existingPos];
      
      return NULL;
   }
   
   V* remove(string key){

      int existingPos = find(key);
      
      if(existingPos < 0)
         return NULL; 
      
      V* val = values[existingPos];
      
      for(int i = existingPos + 1; i < buff; i++){
      
          keys[i-1] = keys[i];
          values[i-1] = values[i];
      }
     
      buff--; 
      ArrayResize(keys,    buff , 1);     
      ArrayResize(values,    buff , 1); 
      
      return val;
   }
   
   bool hasNext(){
   
      if(iteratorIndex < buff){
         iteratorIndex++;
         return true;
      }
      
      iteratorIndex = 0;

      return false; 
   }
   
   string next(){
   
      return keys[iteratorIndex - 1];
   }
   
   void resetIndex (){
      iteratorIndex = 0;
   }
   
   int size(){
      return buff; 
   }
   
   Iterator<V>* iterator(){

      return new Iterator<V>(values);
   }
};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
template <typename V>

OrderedMap::OrderedMap(bool _clearable = true) {
   clearable = _clearable;
}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
template <typename V>
OrderedMap::~OrderedMap() {
   
   if(!clearable)
      return; 

   // if map is clearable, then delete all items 
   for(int i = 0; i < buff; i++){
      V* item = values[i];
      
      delete item;
   }
}
//+------------------------------------------------------------------+
