//+------------------------------------------------------------------+
//|                                                     iterator.mqh |
//|                                Copyright 2023, Vladefix Software |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
//|                                                                  |
//| This file is part of Vladefix's fx-api framework                 |
//|                                                                  |
//| fx-api framework is free software: you can redistribute it and/or|
//| modify it under the terms of the GNU General Public License as   |
//| published by the Free Software Foundation, either version 3 of   |
//| the License, or (at your option) any later version.              |
//|                                                                  |
//| This program is distributed in the hope that it will be useful,  |
//| but WITHOUT ANY WARRANTY; without even the implied warranty of   |
//| MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.             |
//|                                                                  |
//| See the full license at:                                         |
//| https://github.com/vladefix/fx-api/blob/main/LICENSE             |
//|                                                                  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Vladefix Software"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

template <typename V>
class Iterator {

private:

   int iteratorIndex;

   V* list[]; 
   
   int s;

public:
   Iterator(V* &src[]);
   ~Iterator();
   
   int getIteratorIndex(){
      return iteratorIndex;
   }
   
   bool hasNext(){
   
      if(s == 0)
         return false;
   
      if(iteratorIndex < s){
         iteratorIndex++;
         return true;
      }
      
      iteratorIndex = 0;

      return false; 
   }
   
   V* next(){
   
      if(s == 0) 
         return NULL;
         
//      if(iteratorIndex > s || iteratorIndex < 0){
//         PrintFormat("%s trying to get %d of %d", __FUNCSIG__, iteratorIndex - 1, s);
         
//      }
   
      return list[iteratorIndex - 1];
   }
   
   int size(){
      return s;
   }
   
   V* last(){
      return list[s - 1];
   }

   V* first(){
      return list[0];
   }
};

template <typename V>
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Iterator::Iterator(V* &src[]) {

   ArrayCopy(list,src,0,0,WHOLE_ARRAY);
   s = ArraySize(list);
//   PrintFormat("%s:%d:%s %d", __FILE__, __LINE__, __FUNCTION__, s);
}

template <typename V>
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Iterator::~Iterator() {
   ArrayFree(list);
}
//+------------------------------------------------------------------+