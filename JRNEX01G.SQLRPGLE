**FREE
Ctl-Opt Main(JRNEX01G) option(*NODEBUGIO:*srcstmt) dftactgrp(*NO);

// Global variables
Dcl-S entry_type Char(2);
Dcl-S table_name Varchar(30);
Dcl-S entry_time Timestamp;
Dcl-S user_name Varchar(10);
Dcl-S seq_number packed(21:0);
Dcl-S journal_code Char(1);
Dcl-S display_msg Varchar(50);

// Module-level cursor declaration
Exec Sql
  Declare jrn_csr Cursor For
    Select
      ENTRY_TIMESTAMP,
      SEQUENCE_NUMBER,
      JOURNAL_CODE,
      JOURNAL_ENTRY_TYPE,
      OBJECT,
      USER_NAME
    From Table(
      Qsys2.Display_Journal(
        'MISMLC', 'MLCJRN', 'MISMLC'
      )
    )
    Order By ENTRY_TIMESTAMP Desc
    Fetch First 20 Rows Only;

Dcl-Proc JRNEX01G;
  Dcl-Pi *N;
  End-Pi;

  performOperation();
  readJournal();
  displayJournal();
  exitPgm();

End-Proc;

Dcl-Proc performOperation;
  Dcl-Pi *N;
  End-Pi;

  dsply 'Performing INSERT operations...';

  Exec Sql
    Insert Into Mismlc.Teacher (Teachid, Teachnam)
    Values (15, 'John Smith'),
           (16, 'Jane Doe');

  If sqlcode <> 0;
    display_msg = 'INSERT Failed: ' + %char(sqlcode);
    dsply display_msg;
    *inlr = *on;
    return;
  Endif;

  dsply 'INSERT Successful';

  Exec Sql
    Update Mismlc.Teacher
    Set Teachnam = 'Jonathan Smith'
    Where Teachid = 15;

  If sqlcode <> 0;
    display_msg = 'UPDATE Failed: ' + %char(sqlcode);
    dsply display_msg;
  Else;
    dsply 'UPDATE Successful';
  Endif;

End-Proc;

Dcl-Proc readJournal;
  Dcl-Pi *N;
  End-Pi;

  Exec Sql
    Open jrn_csr;

  If sqlcode <> 0;
    display_msg = 'OPEN Failed: ' + %char(sqlcode);
    dsply display_msg;
  Else;
    dsply 'Cursor opened successfully';
  Endif;

End-Proc;

Dcl-Proc displayJournal;
  Dcl-Pi *N;
  End-Pi;

  dsply ' ';
  dsply '=== JOURNAL ENTRIES ===';
  dsply ' ';

  Dow sqlcode = 0;
    Exec Sql
      Fetch From jrn_csr Into
      :entry_time, :seq_number, :journal_code,
      :entry_type, :table_name, :user_name;

    If sqlcode <> 0;
      If sqlcode = 100;
        dsply 'End of cursor - all rows fetched';
      Else;
        display_msg = 'FETCH Failed: ' + %char(sqlcode);
        dsply display_msg;
      Endif;
      Leave;
    Endif;

    // Display Sequence, Type, Code
    display_msg = 'Seq: ' + %char(seq_number) +
                  ' | Type: ' + entry_type +
                  ' | Code: ' + journal_code;
    dsply display_msg;

    // Display Table, User
    display_msg = 'Table: ' + %trimr(table_name) +
                  ' | User: ' + %trimr(user_name);
    dsply display_msg;

    // Display Time
    display_msg = 'Time: ' + %char(entry_time);
    dsply display_msg;

    dsply '---';

  Enddo;

  Exec Sql
    Close jrn_csr;

End-Proc;

Dcl-Proc exitPgm;
  Dcl-Pi *N;
  End-Pi;

  dsply ' ';
  dsply 'Program exiting...';
  *inlr = *on;
  Return;

End-Proc;
