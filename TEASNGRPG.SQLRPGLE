       CTL-OPT option(*NODEBUGIO:*SRCSTMT) ;

       dcl-f TEASNGDSP WORKSTN SFILE(SNGSFL:RRN) INDDS(DS1) ;
       DCL-F TEACHER01 USAGE(*INPUT) KEYED ;

       DCL-DS DS1 ;
          EXIT     IND POS(03) ;
          PAGEUP   IND POS(07) ;
          PAGEDOWN IND POS(08) ;
          SFLDSP   IND POS(30) ;
          SFLCTL   IND POS(31) ;
          SFLCLR   IND POS(32) ;
          SFLEND   IND POS(33) ;
       END-DS ;
      //==========================================================
      //WORK VARIABLES.
       DCL-S  RRN       PACKED(4:0) ;
       DCL-S  PAGENO    PACKED(5:0) ;
       DCL-S  PAGESIZE  PACKED(4:0) INZ(5) ;
       DCL-S  SKIPCOUNT PACKED(9:0) ;
       DCL-S  READCOUNT PACKED(4:0) ;
       DCL-S  MORERECORDS  IND ;
       DCL-S  I         PACKED(9:0) ;


      //==========================================================
      // MAINLINE

       EXSR INIT ;

       DOW NOT EXIT ;
           EXSR CLRSFL ;
           EXSR LOADSFL ;
           EXSR DISPLAYSFL ;
           IF EXIT ;
              LEAVE ;
           ENDIF ;

           IF PAGEDOWN ;
              IF MORERECORDS ;
                 PAGENO += 1 ;
              ENDIF ;
           ELSEIF PAGEUP ;
              IF PAGENO > 1 ;
                 PAGENO -= 1 ;
              ENDIF ;
           ENDIF ;
       ENDDO ;

       *INLR = *ON ;

      //==========================================================
       BEGSR INIT ;
          PAGENO = 1 ;
          RRN = 0 ;
          MORERECORDS = *OFF ;
       ENDSR ;

      //==========================================================
       BEGSR CLRSFL ;
         SFLCLR = *ON ;
         RRN = 0 ;
         WRITE SNGSFLCTL ;
         SFLCLR = *OFF ;
       ENDSR ;

      //==========================================================
       BEGSR LOADSFL ;
          READCOUNT = 0 ;
          SKIPCOUNT = (PAGENO - 1) * PAGESIZE ;
          SETLL *LOVAL TEACHER01 ;

          I = 0 ;
          DOW I < SKIPCOUNT ;
             READ TEACHER01 ;
             IF %EOF(TEACHER01) ;
                 LEAVE ;
             ENDIF ;
             I += 1 ;
          ENDDO ;

          DOW READCOUNT < PAGESIZE ;

            READ TEACHER01 ;
            IF %EOF(TEACHER01) ;
               LEAVE ;
            ENDIF ;

            DTID   = TEACHID ;
            DTNAME = TEACHNAM ;

            RRN += 1 ;
            WRITE SNGSFL ;
            READCOUNT += 1 ;

          ENDDO ;

          IF NOT %EOF(TEACHER01) ;
             READ TEACHER01 ;
             IF NOT %EOF(TEACHER01) ;
                MORERECORDS = *ON ;
             ENDIF ;
          ENDIF ;

          IF MORERECORDS = *ON ;
             SFLEND = *ON ;
          ELSE ;
             SFLEND = *OFF ;
          ENDIF ;

       ENDSR ;
      //===========================================================
       BEGSR DISPLAYSFL  ;
         SFLDSP = *ON ;
         SFLCTL = *ON ;
         IF RRN = 0 ;
            SFLDSP = *OFF ;
         ENDIF ;

         WRITE FOOTER ;
         EXFMT SNGSFLCTL ;

       ENDSR ;
