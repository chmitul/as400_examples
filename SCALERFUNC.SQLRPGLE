**FREE
Ctl-Opt Main(SCALERFUNC) option(*Nodebugio:*srcstmt) dftactgrp(*no);

dcl-s add_hour timestamp ;

Dcl-Proc SCALERFUNC;
  Dcl-Pi *N;
  End-Pi;

  exec sql
    set :add_hour = add_hours(current_timestamp,1) ;

  exec sql
    set :add_hour=add_hours(current_timestamp,-4) ;


End-Proc;
