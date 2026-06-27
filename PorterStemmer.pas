UNIT PorterStemmer;
INTERFACE
USES  
  StrUnit;
PROCEDURE CallAddGroup(VAR Word: Str);{добавляет слово в текущую группу}
FUNCTION CallRPSWordAndGroup(Word: Str): BOOLEAN;{возвращает результат сравнения слова с текущей группой}
PROCEDURE CallWriteGroup(VAR F: TEXT);{выписать текущую группу через ","}
PROCEDURE CallDisposeGroup;{очищает текущую группу (DISPOSE + NIL)}
  
IMPLEMENTATION
TYPE
  MySet = ^SetType;
  SetType = RECORD
              Key:Str;
              Next: MySet
            END;
VAR
  RootGroup: MySet;  
  SUFFILE: TEXT;
  
PROCEDURE CutSuf(Suf: Str; RPrev: Str; VAR R: Str);
VAR
  Curr, Prev: Str;
  Cut: BOOLEAN;
BEGIN{CutSuf}
  Cut := FALSE;
  IF CompareStr(Suf, R) = 0
  THEN
    BEGIN
      RPrev^.Next := NIL;
      R := NIL;
      Cut := TRUE
    END;
  Prev := NIL;
  Curr := R;
  WHILE (Curr <> NIL) AND (NOT Cut) 
  DO
    BEGIN
      IF CompareStr(Suf, Curr) = 0
      THEN
        BEGIN
          Prev^.Next := NIL;
          Cut := TRUE
        END
      ELSE
        BEGIN
          Prev := Curr;
          Curr := Curr^.Next
        END
    END  
END;{CutSuf}

FUNCTION Before(Suf, R: Str): BOOLEAN;
VAR
  Curr, Prev: Str;
  Found: BOOLEAN;
BEGIN{Before}
  Curr := R;
  Prev := Curr;
  Found := FALSE;
  Before := FALSE;
  WHILE (NOT Found) AND (Curr <> NIL)
  DO
    BEGIN
      IF CompareStr(Suf, Curr) = 0
      THEN
        BEGIN
          IF Prev^.Ch IN ['а', 'я']
          THEN
            Before := TRUE
          ELSE
            Before := FALSE;
          Found := TRUE
        END
      ELSE
        BEGIN
          Prev := Curr;
          Curr := Curr^.Next
        END
    END
END;{Before}
                           
PROCEDURE DefSuf(VAR SUFFILE: TEXT; VAR R: Str; RPrev: Str; VAR Cutting: BOOLEAN);
VAR
  Suf, CurrChars: Str;
  Flag: CHAR;
BEGIN{DefSuf}
  Cutting := FALSE;
  WHILE (NOT EOLN(SUFFILE)) AND (NOT Cutting)
  DO
    BEGIN
      Suf := NIL;
      ReadChars(SUFFILE, Suf, False);
      IF Suf <> NIL
      THEN
        BEGIN
          Read(SUFFILE, Flag);
          CurrChars := R;
          WHILE (CurrChars <> NIL)  AND (NOT Cutting)
          DO
            BEGIN 
              IF CompareStr(Suf, CurrChars) = 0
              THEN
                IF Flag = '1' 
                THEN
                  BEGIN
                    IF Before(Suf, R)
                    THEN
                      BEGIN
                        CutSuf(Suf, R, RPrev);
                        Cutting := TRUE
                      END
                  END
                ELSE
                  BEGIN
                    CutSuf(Suf, R, RPrev);
                    Cutting := TRUE
                  END;
              CurrChars := CurrChars^.Next        
            END
        END
    END;  
  READLN(SUFFILE)    
END;{DefSuf}

PROCEDURE Normalization(VAR Word: Str);
BEGIN{Normalization}
  IF Word <> NIL
  THEN
    BEGIN
      IF Word^.Ch = 'ё'
      THEN
        Word^.Ch := 'е';
      Normalization(Word^.Next)
    END 
END;{Normalization}

PROCEDURE RZone(VAR Word: Str; VAR R1: Str; VAR RPrev: Str);
VAR
  Found: BOOLEAN;
  CurrChar: Str;
BEGIN{RZone}
  R1 := NIL;
  RPrev := NIL;
  CurrChar := Word;
  Found := FALSE;
  WHILE (Found = FALSE) AND (CurrChar <> NIL) AND (CurrChar^.Next <> NIL)
  DO
    BEGIN
      IF CurrChar^.Ch IN ['а', 'е', 'и', 'о', 'у', 'ы', 'э', 'ю', 'я']
      THEN
        IF CurrChar^.Next^.Ch IN ['б', 'в', 'г', 'д', 'ж', 'з', 'й', 'к', 'л', 'м', 'н', 'п', 'р', 'с', 'т', 'ф', 'х', 'ц', 'ч', 'ш', 'щ', 'ъ', 'ь']
        THEN
          BEGIN 
            R1 := CurrChar^.Next^.Next;
            Found := TRUE;
            RPrev := CurrChar^.Next
          END;
      CurrChar := CurrChar^.Next;
    END      
END;{RZone}

PROCEDURE FinalClear(VAR Word: Str);
VAR
  Prev, Curr: Str;
BEGIN{FinalClear}
  Prev := NIL;
  Curr := Word;
  WHILE Curr^.Next <> NIL
  DO
    BEGIN
      Prev := Curr;
      Curr := Curr^.Next
    END;
  IF Curr^.Ch = 'ь'
  THEN
    Prev^.Next := NIL
  ELSE 
    IF (Curr^.Ch = 'н') AND (Prev^.Ch = 'н')
    THEN
      Prev^.Next := NIL
END;{FinalClear}

FUNCTION RpsWord(VAR Word: Str): Str;
VAR
  R1, R2, R1Prev, R2Prev: Str;
  Step1, Step2, Step3, Step3a, Step4, Step5, Step6: BOOLEAN;
  I: INTEGER;
BEGIN{RpsWord}
  Normalization(Word);
  RZone(Word, R1, R1Prev);          
  RESET(SUFFILE);
  DefSuf(SUFFILE, R1, R1Prev, Step1);
  IF Step1 = FALSE
  THEN
    BEGIN                                       
      DefSuf(SUFFILE, R1, R1Prev, Step2);
      DefSuf(SUFFILE, R1, R1Prev, Step3);
      IF Step3 = TRUE
      THEN
        DefSuf(SUFFILE, R1, R1Prev, Step3a)
      ELSE
        BEGIN
           READLN(SUFFILE);
           DefSuf(SUFFILE, R1, R1Prev, Step4);
           IF Step4 = FALSE 
           THEN
             DefSuf(SUFFILE, R1, R1Prev, Step5)
        END    
    END;
  RESET(SUFFILE);
  FOR I := 1 TO 6 
  DO 
    READLN(SUFFILE);    
  RZone(R1, R2, R2Prev);  
  DefSuf(SUFFILE, R2, R2Prev, Step6);
  FinalClear(Word);
  RpsWord := Word
END;{RpsWord}  

FUNCTION RPSWordAndGroup(Word1: Str; Group: MySet): BOOLEAN;
VAR
  Stem1, Stem2: Str;
BEGIN{RPSWordAndGroup}
  Stem1 := CopyStr(Word1);
  Stem2 := CopyStr(Group^.Key);
  IF CompareStr(RpsWord(Stem1), RpsWord(Stem2)) = 0
  THEN
    RPSWordAndGroup := TRUE
  ELSE
    RPSWordAndGroup := FALSE;
  DisposeStr(Stem1);
  DisposeStr(Stem2)    
END;{RPSWordAndGroup}

PROCEDURE AddGroup(VAR CurrentWord: Str; VAR RootGroup: MySet);
BEGIN{AddGroup}
  IF RootGroup = NIL
  THEN
    BEGIN
      NEW(RootGroup);
      RootGroup^.Key := CurrentWord;      
      RootGroup^.Next := NIL
    END
  ELSE   
    AddGroup(CurrentWord, RootGroup^.Next)  
END;{AddGroup}

PROCEDURE WriteGroup(VAR F: TEXT; RootGroup: MySet);
BEGIN{WriteGroup}
  WriteStr(F, RootGroup^.Key);
  IF RootGroup^.Next = NIL
  THEN
    WRITE(F, ':')
  ELSE
    BEGIN
      WRITE(F, ',');
      WriteGroup(F, RootGroup^.Next)
    END
END;{WriteGroup}

PROCEDURE DisposeGroup(VAR RootGroup: MySet);
BEGIN{DisposeGroup}
  IF RootGroup <> NIL
  THEN
    BEGIN  
      DisposeGroup(RootGroup^.Next);
      DisposeStr(RootGroup^.Key);
      DISPOSE(RootGroup);
      RootGroup := NIL
    END
END;{DisposeGroup}

PROCEDURE CallAddGroup(VAR Word: Str);
BEGIN {CallAddGroup}
  AddGroup(Word, RootGroup)
END;{CallAddGroup}

FUNCTION CallRPSWordAndGroup(Word: Str): BOOLEAN;
BEGIN{CallRPSWordAndGroup}
  CallRPSWordAndGroup := RPSWordAndGroup(Word, RootGroup)
END;{CallRPSWordAndGroup}

PROCEDURE CallWriteGroup(VAR F: TEXT);
BEGIN{CallWriteGroup}
  WriteGroup(F, RootGroup)
END;{CallWriteGroup}

PROCEDURE CallDisposeGroup;
BEGIN{CallDisposeGroup}
  DisposeGroup(RootGroup)
END;{CallDisposeGroup}

PROCEDURE InitModule;
BEGIN
  ASSIGN(SUFFILE, 'SUFFILE.txt');
  RESET(SUFFILE);
  RootGroup := NIL
END;

BEGIN
  InitModule
END.
