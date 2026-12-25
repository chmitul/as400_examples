       ctl-opt dftactgrp(*no) option(*nodebugio : *srcstmt) ;

       dcl-s @json varchar(5000) ;

       //dcl-pr datacustomer ;
       //end-pr;

       datacustomer() ;

       *inlr = *on ;
       return ;

       dcl-proc datacustomer ;
          dcl-ds @customer qualified;
            name varchar(40);
            address varchar(40)    ;
            city varchar(20) ;
            country varchar(40) ;
          end-ds;

          clear @customer ;

          @json = '{' +
              '"name"    : "My name",' +
              '"address" : "My Address",' +
              '"city"    : "My City",' +
              '"country" : "My Country"' +
          '}';

          data-into @customer %data(@json) %parser('YAJL/YAJLINTO');

       end-proc;
