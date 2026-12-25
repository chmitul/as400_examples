**free

// ***************************************************************//
// Program:
// Description:
//
// Author:
// Date:
//
// Change Log:
//
//****************************************************************//

Ctl-Opt
 Option(*NoDebugIO:*SrcStmt:*NoUnref)
 AlwNull( *UsrCtl )
 Copyright('© your company | V1.0.0 your date | your program name')
 BndDir( 'QC2LE' );

// Parameter List
// Dcl-PI TSTRPGPGM0 ExtPgm('TSTRPGPGM0');
//   i_Parm0001  Char(10);
//   i_Parm0002  Char(10);
//   i_Parm0003  Char(6);
//   o_Parm0001  Char(1);
// End-PI;

// File Specs
// Dcl-F ;

// Named Constants
Dcl-C TRUE '1' ;
Dcl-C FALSE '0' ;
Dcl-C QUOTE '''' ;
Dcl-C OK 0 ;
Dcl-C EOF 100 ;
Dcl-C NOAPIERROR 0 ;
Dcl-C CRLF x'0d25' ;
Dcl-C ENTER x'F1' ;
Dcl-C HEXZEROS x'00' ;

// Global Definitions
Dcl-Ds dsGlobal;
  SQLStatement VarChar( 4096 ) ;
  w_Command VarChar( 4096 ) ;
  Error Ind Inz( '0' ) ;
  Today Date Inz( *Sys ) ;
  SysMsgF Char(20) Inz( 'QCPFMSG   *LIBL' ) ;
  File Char( 10 ) ;
  Object Char( 10 ) ;
  Member Char( 10 ) ;
  ErrCode Int(10) Inz( 0 ) ;
  CurrentUser Char(10) Inz( *User ) ;
End-ds;

// DataAreas
Dcl-Ds pgm_Status PSDS ;
  Status *Status ;
  Routine *Routine ;
  Library Char(10) Pos(81) ;
End-ds;


// Mainline

// Set SQL Options
  Exec Sql
    Set Option DatFmt = *Iso,
    Commit = *None,
    CloSqlCsr = *EndMod ;



*InLr = '1';
Return;

// Procedures & Subroutines

