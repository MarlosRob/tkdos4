      ******************************************************************
      * PROGRAMADOR: JOSE ROBERTO - COBOL DICAS
      * DATA.......: 22/09/2025
      * DESCRICAO..: CONTROLE DE ESTOQUE SIMPLES
      * NOME.......: PROG023A
      ******************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG023A. 
      *================================================================*
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.  

       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQUIVO-ENT ASSIGN TO 'ESTOQUE.DAT'
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  ARQUIVO-ENT.
       01  FD-ARQ-ENT.
         05  FDE-COD-PRODUTO              PIC 9(05) VALUE ZEROS.
         05  FDE-NOME-PRODUTO             PIC X(20) VALUE SPACES.
         05  FDE-QTDE-PRODUTO             PIC 9(05) VALUE ZEROS.

       WORKING-STORAGE SECTION.
       01  WRK-FIM-ARQ                    PIC X(01) VALUE 'N'.
       01  WRK-IND1                       PIC 9(02) VALUE ZEROS.
       01  WRK-QTDE-REG                   PIC 9(02) VALUE ZEROS.
       01  WRK-ENCONTROU                  PIC X(01) VALUE 'N'.

       01  WRK-COD-PRODUTO                PIC 9(05) VALUE ZEROS.
       01  WRK-NOME-PRODUTO               PIC X(20) VALUE SPACES.
       01  WRK-QTDE-PRODUTO               PIC 9(05) VALUE ZEROS.

       01  WRK-VAL-CODIGO                 PIC X(01) VALUE 'N'.
       01  WRK-VAL-NOME                   PIC X(01) VALUE 'N'. 
       01  WRK-VAL-QTDE                   PIC X(01) VALUE 'N'. 

       01  WRK-OPCAO                      PIC 9(01) VALUE ZEROS.

       01  TAB-ENT-LINHA.
           05  TAB-ENT-LINHA OCCURS 50 TIMES.
               10  TAB-CODIGO         PIC 9(05) VALUE ZEROS. 
               10  TAB-NOME           PIC X(20) VALUE SPACES.
               10  TAB-QTDE           PIC 9(05) VALUE ZEROS.

      *================================================================*
       PROCEDURE                       DIVISION.
      *================================================================*

      *----------------------------------------------------------------*
      *    PROCESSAMENTO PRINCIPAL
      *----------------------------------------------------------------*
      *> COBOL-LINT CL002 0000-PROCESSAR
       0000-PROCESSAR SECTION.
           PERFORM 0011-CARREGAR-TABELA-INT
           STOP RUN.

      *----------------------------------------------------------------*
      *    LEITURA DE ARQUIVO DE ENTRADA 
      *----------------------------------------------------------------*
      *> COBOL-LINT CL002 0001-LER-ARQUIVO-ENT
       0001-LER-ARQUIVO-ENT            SECTION.
      *----------------------------------------------------------------*

           READ ARQUIVO-ENT INTO FD-ARQ-ENT
               AT END MOVE "S" TO WRK-FIM-ARQ 
           END-READ
           .
      *----------------------------------------------------------------*
      *> COBOL-LINT CL002 0001-END
       0001-END.                       EXIT.
      *----------------------------------------------------------------*

      *----------------------------------------------------------------*
      *    LEITURA DE ARQUIVO DE ENTRADA 
      *----------------------------------------------------------------*
      *> COBOL-LINT CL002 0001-LER-ARQUIVO-ENT
       0011-CARREGAR-TABELA-INT        SECTION.
      *----------------------------------------------------------------*

           OPEN INPUT ARQUIVO-ENT

      *    LE O ARQUIVO E CARREGA NA TABELA INTERNA
           PERFORM VARYING WRK-IND1 FROM 1 BY 1 UNTIL 
                                WRK-FIM-ARQ  EQUAL 'S' 
               PERFORM 0001-LER-ARQUIVO-ENT 
               IF WRK-FIM-ARQ          EQUAL 'N'
                  MOVE FDE-COD-PRODUTO TO TAB-CODIGO(WRK-IND1)
                  MOVE FDE-NOME-PRODUTO
                                       TO TAB-NOME(WRK-IND1)
                  MOVE FDE-QTDE-PRODUTO
                                       TO TAB-QTDE(WRK-IND1)
                  ADD 1                TO WRK-QTDE-REG
               END-IF 
           END-PERFORM 

           IF WRK-QTDE-REG >= 50
              DISPLAY 'AGENDA CHEIA! - MAXIMO 50 REGISTROS'
              DISPLAY ' FOI ATINGIDO A QUANTIDADE MAXIMA DE REGISTROS'
              CLOSE ARQUIVO-ENT
              PERFORM 9999-FINALIZAR
           ELSE
              CLOSE ARQUIVO-ENT
           END-IF

           MOVE ZEROS                  TO WRK-IND1
           .
      *----------------------------------------------------------------*
      *> COBOL-LINT CL002 0011-END
       0011-END.                       EXIT.
