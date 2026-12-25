**FREE
Ctl-Opt Main(SQLEX05) option(*nodebugio:*srcstmt);

Dcl-Proc SQLEX05 ;
  Dcl-Pi *N;
  End-Pi;

  dcl-s id packed(2:0) ;
  dcl-s name char(25) ;
  dcl-s newName char(25) ;
  dcl-s num packed(2:0) inz(1) ;

// By using for update of xxxx we can update only that field nothing else.
  exec sql
    declare teacherc cursor for
      select teachid, teachnam
      from mismlc.teacher
      for update of teachnam ;

  exec sql
    open teacherc ;

  exec sql
    fetch next from teacherc into :id, :name ;

  dow sqlcode = 0 ;

    newName = 'teacher' + %char(num) ;
//By using current of cursor(name) the row in the cursor will be used.
    exec sql
      update mismlc.teacher
      set teachnam = :newName
      where CURRENT of teacherc ;

    exec sql
      fetch next from teacherc into :id, :name ;

    num += 1 ;

  enddo ;

  //close cursor
  exec sql
    close teacherc ;

End-Proc;
