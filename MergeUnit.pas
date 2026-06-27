UNIT MergeUnit;
INTERFACE
USES  
  StrUnit, TreeUnit;  
PROCEDURE MergeChunk; {пополнение файла новыми словами из дерева}
PROCEDURE FinalizeMerge(VAR F: TEXT); {выводим результат текущего файла}

IMPLEMENTATION
VAR
  Chunk, Sorted1, Sorted2: TEXT;
  WriteInOutMergeFile: BOOLEAN;
 
PROCEDURE ReadNext(VAR F: TEXT; VAR W: Str; VAR I: INTEGER);
BEGIN{ReadNext}
  W := NIL;
  IF NOT EOF(F)
  THEN
    BEGIN
      ReadChars(F, W, TRUE);
      READ(F, I);
      READLN(F)
    END
END;{ReadNext}

PROCEDURE MergeFiles(VAR M1: TEXT; VAR M2: TEXT; VAR O: TEXT);
VAR
  W1, W2: Str;
  I1, I2, Sum, Cmp: INTEGER;
BEGIN{MergeFiles}
  ReadNext(M1, W1, I1);
  ReadNext(M2, W2, I2);
  WHILE (W1 <> NIL) AND (W2 <> NIL)
  DO
    BEGIN
      Cmp := CompareStr(W1, W2);
      IF Cmp = -1
      THEN
        BEGIN
          WriteStr(O, W1);
          WRITELN(O, ' ', I1);
          DisposeStr(W1);
          ReadNext(M1, W1, I1)
        END
      ELSE
        IF Cmp = 1
        THEN
          BEGIN
            WriteStr(O, W2);
            WRITELN(O, ' ', I2);
            DisposeStr(W2);
            ReadNext(M2, W2, I2)
          END
        ELSE
          BEGIN
            Sum := I1 + I2;
            WriteStr(O, W1);
            WRITELN(O, ' ', Sum);
            DisposeStr(W1);
            DisposeStr(W2);
            ReadNext(M1, W1, I1);
            ReadNext(M2, W2, I2)
          END
    END;
  WHILE W1 <> NIL
  DO
    BEGIN
      WriteStr(O, W1);
      WRITELN(O, ' ', I1);
      DisposeStr(W1);
      ReadNext(M1, W1, I1)
    END;
  WHILE W2 <> NIL
  DO
    BEGIN
      WriteStr(O, W2);
      WRITELN(O, ' ', I2);
      DisposeStr(W2);
      ReadNext(M2, W2, I2)
    END
END;{MergeFiles}

PROCEDURE InitMerge;
BEGIN {InitMerge}
  REWRITE(Sorted1);
  WriteInOutMergeFile := TRUE
END; {InitMerge}

PROCEDURE MergeChunk;
BEGIN {MergeChunk}
  REWRITE(Chunk);
  CallPrintTree(Chunk);
  CallDisposeTree;
  RESET(Chunk);
  IF WriteInOutMergeFile = TRUE
  THEN
    BEGIN
      RESET(Sorted1);
      REWRITE(Sorted2);
      MergeFiles(Chunk, Sorted1, Sorted2) ;
      WriteInOutMergeFile := FALSE
    END
  ELSE
    BEGIN
      RESET(Sorted2);
      REWRITE(Sorted1);
      MergeFiles(Chunk, Sorted2, Sorted1);
      WriteInOutMergeFile := TRUE
    END;
END; {MergeChunk}

PROCEDURE CopyFile(VAR InF, OuF: TEXT);
VAR
  C: CHAR;
BEGIN{CopyFile}
  WHILE NOT EOF(InF)
  DO
    BEGIN
      WHILE NOT EOLN(InF)
      DO
        BEGIN
          READ(InF, C);
          WRITE(OuF, C)
        END;
      READLN(InF);
      WRITELN(OuF)
    END
END;{CopyFile}

PROCEDURE FinalizeMerge(VAR F: TEXT);
VAR                                                                                                    
  C: CHAR;
BEGIN {FinalizeMerge}
  IF WriteInOutMergeFile = TRUE
  THEN
    BEGIN
      RESET(Sorted1);
      CopyFile(Sorted1, F)
    END
  ELSE 
    BEGIN
      RESET(Sorted2);
      CopyFile(Sorted2, F)
    END 
END; {FinalizeMerge}

BEGIN
  InitMerge
END.
