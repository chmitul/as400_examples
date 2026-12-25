**FREE
Ctl-Opt Main(JSONEX06G) option(*nodebugio:*srcstmt) dftactgrp(*No);

//------- Global Variables
Dcl-S wschoolName Varchar(50);
Dcl-S wyearLevel packed(4:0);
Dcl-S wstudentCount Int(5) inz(0);
Dcl-S wsqlcode Int(10);
Dcl-S wmsg Varchar(52);
Dcl-S wid packed(3:0);
dcl-S wname Varchar(25);

//------- Main Procedure
Dcl-Proc JSONEX06G;
  Dcl-Pi *N;
    pinputJson Varchar(2000);
  End-Pi;

  initialize(pinputJson);
  parseJson(pinputJson);
  displayResults();
  exit();
End-Proc;

//------- Initialize
Dcl-Proc initialize;
  Dcl-Pi *N;
    pinputJson Varchar(2000);
  End-Pi;

  if pinputJson = *blanks;
    wmsg = 'Error: JSON parameter is empty';
    dsply wmsg;
    *inlr = *on;
    return;
  endif;

  wmsg = 'Step 6: JSON Parameter Input';
  dsply wmsg;
End-Proc;

//------- Parse JSON from parameter
Dcl-Proc parseJson;
  Dcl-Pi *N;
    pinputJson Varchar(2000);
  End-Pi;

  // Parse root-level fields
  Exec Sql
    Select schoolName, yearLevel
      Into :wschoolName, :wyearLevel
      From JSON_TABLE(
        :pinputJson,
        '$' Columns (
          schoolName Varchar(50) Path '$.schoolName',
          yearLevel Numeric(4,0) Path '$.yearLevel'
        )
      )
      Fetch First 1 Row Only;

  wsqlcode = sqlcode;

  if wsqlcode = 0;
    wmsg = 'Root fields parsed OK';
    dsply wmsg;
  else;
    wmsg = 'Root parse failed, SQLCODE:';
    dsply wmsg;
    wmsg = %char(wsqlcode);
    dsply wmsg;
    return;
  endif;

  // Parse array using cursor
  Exec Sql
    Declare student_cursor Cursor For
    Select id, name
      From JSON_TABLE(
        :pinputJson,
        '$.students[*]' Columns (
          id Numeric(2,0) Path '$.id',
          name Varchar(25) Path '$.name'
        )
      );

  Exec Sql Open student_cursor;
  wsqlcode = sqlcode;

  if wsqlcode = 0;
    wmsg = 'Student cursor opened';
    dsply wmsg;

    // Fetch and process each student
    Exec Sql
      Fetch Next From student_cursor Into :wid, :wname;
      wsqlcode = sqlcode;

    DoW wsqlcode = 0;
      wstudentCount = wstudentCount + 1;

      wmsg = 'Student ' + %char(wstudentCount) + ':';
      dsply wmsg;

      wmsg = 'ID: ' + %char(wid);
      dsply wmsg;

      wmsg = 'Name: ' + wname;
      dsply wmsg;

      // Fetch next row
      Exec Sql Fetch Next From student_cursor Into :wid, :wname;
      wsqlcode = sqlcode;
    EndDo;

    Exec Sql Close student_cursor;
  else;
    wmsg = 'Cursor open failed';
    dsply wmsg;
  endif;
End-Proc;

//------- Display Results
Dcl-Proc displayResults;
  wmsg = 'School Name:';
  dsply wmsg;

  wmsg = wschoolName;
  dsply wmsg;

  wmsg = 'Year Level: ' + %char(wyearLevel);
  dsply wmsg;

  wmsg = 'Total Students: ' + %char(wstudentCount);
  dsply wmsg;
End-Proc;

//------- Exit
Dcl-Proc exit;
  wmsg = 'End JSONEX06';
  dsply wmsg;
  *inlr = *on;
End-Proc;
