//+------------------------------------------------------------------+
//|                                                         List.mqh |
//|                                Copyright 2023, Vladefix Software |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Vladefix Software"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include "iterator.mqh"

template <typename I>
class List {

private:

   I* items [];
   int index;
   int iteratorIndex;
   
   bool clearable;

public:
   List(bool);
   ~List();
   
   int add(I* item){
   
      ArrayResize(items, index + 1, 1);
      
      items[index++] = item;
      
      return index;
   }

   bool hasNext(){
   
      if(iteratorIndex < index)
         return true;
      
      iteratorIndex = 0;

      return false; 
   }
   
   I* next(){
   
      return items[iteratorIndex++];
   }
   
   void remove (int indexToBeRemoved){
   
      int elmts = ArraySize(items);
      
      if((elmts -1) > indexToBeRemoved){
         for(int i = indexToBeRemoved + 1; i < elmts; i++)
             items[i-1] = items[i];
      }
     
      elmts--;
      index--; 
      ArrayResize(items,    elmts , 1);     
   }
   
   I* get(int indexToGet){
   
      if(indexToGet >= ArraySize(items))
         return NULL;
         
      return items[indexToGet];
   }
   
   int size(){
      return ArraySize(items);
   }
   
   // iterator is used in order to safely break cycles
   Iterator<I>* iterator(){
      return new Iterator<I>(items);
   }
};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
template <typename I>
List::List(bool _clearable = true) {
   clearable = _clearable;
}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
template <typename I>
List::~List() {

   if(! clearable) 
      return; 

   for(int i = 0; i < index; i++){
   
      I* item = items[i];
   
      delete item;
   }
}
//+------------------------------------------------------------------+
