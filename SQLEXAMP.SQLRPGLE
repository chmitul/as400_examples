**FREE
Ctl-Opt Main(SQLEXAMP) option(*srcstmt:*nodebugio) ;
ctl-opt DFTACTGRP(*NO) ;
// ----------------------------------------------------------------
// File declaration
// ----------------------------------------------------------------
//dcl-f QSYSPRT printer oflind(EndOfPage);

// ----------------------------------------------------------------
// Data Structures declaration
// ----------------------------------------------------------------
dcl-ds TeacherRec qualified template;
  id packed(2:0);
  name char(25) ;
end-ds;

dcl-ds ProgramStatus psds ;
  StatusCode char(5) pos(1);
  ProgramName char(8) pos(8);
  linenum packed(5:0) pos(36);
  RoutineName Char(8) pos(40);
end-ds;

// ----------------------------------------------------------------
// Global Variables
// ----------------------------------------------------------------
  dcl-ds pTeachDS likeds(TeacherRec) ;
  dcl-s gTeacherid packed(2:0);
  dcl-s gAction varchar(10) ;
  dcl-s greturnCode int(5);
  dcl-s grecordCount int(5);
  dcl-s gSqlCode int(5);
  dcl-s gSqlState char(5) ;

// ----------------------------------------------------------------
// named Constants Variables
// ----------------------------------------------------------------
  dcl-c SQL_SUCCESS     0;
  dcl-c SQL_NOTFOUND 100 ;
  dcl-c SQL_IOERROR -910 ;
  dcl-c MAX_TEACHER_ID 99 ;
  dcl-c MAX_NAME_LEN 25 ;

// ----------------------------------------------------------------
// Main Procedure.
// ----------------------------------------------------------------
Dcl-Proc SQLEXAMP;
  Dcl-Pi *N ;
    pAction char(10)  ;
    pteacherid packed(2:0);
    pteachername char(25);
  End-Pi;

  gAction = pAction ;
  gTeacherid = pteacherid ;

  Exec sql
    Include SQLCA;

  select;
    when gAction = 'FETCH' ;
      fetchTeacher(pteacherid);
    when gAction = 'CREATE' ;
      createTeacher(pteacherid:pteachername);
    when gAction = 'UPDATE' ;
      updateTeacher(pteacherid:pteachername);
    when gAction = 'DELETE' ;
      deleteTeacher(pteacherid) ;
    when gAction = 'LIST' ;
      //listAllTeachers() ;
    other;
      logError('Invalid Action' + pAction) ;
  endsl;

  *inlr = *on ;
End-Proc;

// ************************************************************************
// Fetch single teacher record
// ************************************************************************
dcl-proc fetchTeacher;
  dcl-pi *n ;
    pTeacherId packed(2:0) ;
  end-pi;

  dcl-s lFound ind ;

  reset pTeachDS ;
  lfound = *off ;
  gSqlCode = SQL_SUCCESS ;

  exec sql
    declare getTeacher cursor for
    select teachid, teachnam
    from mismlc/teacher
    where teachid = :pTeacherId
    fetch first 1 row only ;

  exec sql
    open getTeacher ;

  gSqlCode = sqlcode;

  if gSqlCode = SQL_SUCCESS ;
    exec sql
      fetch from getTeacher into
        :pTeachDS.id, :pTeachDS.name ;

      gSqlCode = sqlcode ;

      if gSqlCode = SQL_SUCCESS ;
        lfound = *ON ;
        greturnCode = 0 ;
        //printRecord(pTeacher) ;
      elseif gSqlCode = SQL_NOTFOUND ;
        logError('Teacher id ' + %char(pTeachDS.id) + 'not found') ;
        greturnCode = 1 ;
      else ;
        logSqlError('Issue with Declare Cursor') ;
        greturnCode = -1 ;
      endif ;
  endif ;

    exec sql
      close getTeacher ;

end-proc;

// ********************************************************
// Create a new Teacher record
// ********************************************************

dcl-proc createTeacher;
  dcl-pi *n ;
    pTeacherid packed(2:0) const ;
    pTeacherName char(25) const ;
  end-pi;

  dcl-s lexists ind ;

  //validate input parameters
  if not validateTeacher(pTeacherid) ;
    logError('Invalid Teacher id' + %char(pTeacherid)) ;
    greturnCode = -2 ;
    return ;
  endif ;

  if %len(%trim(pTeacherName)) = 0;
    logError('Teacher Name cannot be Blank') ;
    greturnCode = -2 ;
    return ;
  endif ;

  // Check if teacher already exists
  lexists = recordExists(pTeacherid) ;
  if lexists ;
    logError('Teacher with given id already exists') ;
    greturnCode = -2 ;
    return ;
  endif ;

  //if bypassed all checked, then create record of teacher.
  exec sql
    insert into mismlc/teacher (teachid, teachnam)
    values (:pTeacherid,:pTeacherName) ;

  gSqlCode = sqlcode ;

  if gSqlCode = SQL_SUCCESS ;
    greturnCode = 0;
    logInfo('Teacher' + %trim(pTeacherName)+'created successfully') ;
  else;
    logSqlError('Error in Create teacher') ;
    greturnCode = -1 ;
  endif ;

end-proc;

// *****************************************************
// Update existing record
// *****************************************************
dcl-proc updateTeacher;

  dcl-pi *n ;
    pteacherid packed(2:0) const ;
    pteacherName char(25) const ;
  end-pi;

  dcl-s lexists ind ;
  dcl-s lrowsAffected int(5) ;

  //validate teacher before updating.

  if not validateTeacher(pteacherid) ;
    logError('Invalid teacher id ');
    greturnCode = -2 ;
    return ;
  endif ;

  if %len(%trim(pteacherName)) = 0;
    logError('Teacher name cannot be blank') ;
    greturnCode = -2 ;
    return ;
  endif ;

  // check if record exists

  lexists = recordExists(pteacherid) ;
  if not lexists ;
    logError('Teacher with given id is not found');
    greturnCode = -2 ;
    return ;
  endif ;

  // if all validations by passed then update the record.

  exec sql
    update mismlc/teacher
    set teachnam = :pteacherName
    where teachid = :pteacherid ;

  gSqlCode = sqlcode ;
  lrowsAffected = sqlerrd(3)  ;

  if gSqlCode = SQL_SUCCESS ;
    if lrowsAffected > 0 ;
      logInfo('Teacher updated successfully') ;
      greturnCode = 0 ;
    else ;
      logwarning('No row found to update') ;
      greturnCode =1 ;
    endif ;
  else;
    logSqlError('error in Update Teacher') ;
    greturnCode = -1 ;
  endif ;

end-proc;

// **************************************************
// Delete the record.
// **************************************************
dcl-proc deleteTeacher;
  dcl-pi *n ;
    pTeacherid packed(2:0) ;
  end-pi;

  dcl-s lrowsaffected int(3) ;

  // validate if teacher exists.

  if not validateTeacher(pTeacherid) ;
    logError('invalid teacher id, enter valid id.') ;
    greturnCode = -2;
    return;
  endif;

  //delete the record
  exec sql
    delete from mismlc/teacher
    where teachid = :pTeacherid ;

  gSqlCode =  sqlcode ;
  lrowsaffected = sqlerrd(3) ;

  if gSqlCode = SQL_SUCCESS ;
    if lrowsaffected > 0 ;
      logInfo('Requested record deleted successfully') ;
      greturnCode = 0;
    else;
      logwarning('no record found to delete') ;
      greturnCode = 1 ;
    endif;
  else ;
    logSqlError('Error in Delete record') ;
    greturnCode = -1 ;
  endif ;

end-proc;

// **********************************************************
// Utility procedure
// **********************************************************
dcl-proc recordexists;
  dcl-pi *n ind;
    pTeacherid packed(2:0) const;
  end-pi;

  dcl-s lexists ind inz(*off) ;
  dcl-s lcount int(3) ;

  exec sql
    select count(*) into :lcount
    from mismlc/Teacher
    where teachid = :pTeacherid ;

  if sqlcode = SQL_SUCCESS and lcount > 0 ;
    lexists = *on ;
  endif ;

  return lexists ;

end-proc;

//*******************************************************
// Validate teacher
// ******************************************************
dcl-proc validateTeacher;
  dcl-pi *n ind ;
    pteacherid packed(2:0) const;
  end-pi;

  if pteacherid > 0 and pteacherid < MAX_TEACHER_ID ;
    return *on ;
  endif ;

  return *off ;

end-proc;

//**********************************************************
// print single record
//**********************************************************
//dcl-proc printRecord;

//  dcl-pi *n ;
//    prec likeds(TeacherRec) const ;
//  end-pi;

//  if EndofPage ;
//    write *ctl ;
//  endif ;

//  write detailLine from pRec ;

//end-proc;

//**********************************************************
//Logging procedures
//**********************************************************
dcl-proc logInfo;
  dcl-pi *n ;
    pmsg varchar(250) const ;
  end-pi;

    logMessage('INFO':pmsg) ;

end-proc;

dcl-proc logwarning;
  dcl-pi *n ;
    pmsg varchar(250) const ;
  end-pi;

  logMessage('WARN':pmsg) ;

end-proc;

dcl-proc logError;
  dcl-pi *n ;
    pmsg varchar(250) const ;
  end-pi;

  logMessage('ERROR':pmsg) ;
end-proc;

dcl-proc logSqlError;
  dcl-pi *n ;
    pcontext varchar(256) const ;
  end-pi;

  dcl-s lmsg varchar(512) ;

  lmsg = 'SQL Error in ' + %trim(pContext) +
      ' - SQLCODE: ' + %char(sqlcode) +
      ' SQLSTATE: ' + sqlstate +
      ' SQLERRMSG: ' + %trim(sqlerrmc);

  logMessage('ERROR':lmsg) ;

end-proc;

dcl-proc logMessage;
  dcl-pi *n ;
    pLevel varchar(10) const ;
    pmsg varchar(512) const ;
  end-pi;

  // Implement custom logic where to write the data.

  end-proc;





