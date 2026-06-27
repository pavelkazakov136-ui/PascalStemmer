UNIT StrUnit;
INTERFACE
TYPE
  Str = ^StrinGG;
  StrinGG = RECORD  {символ и ссылка на следующий}
              Ch: CHAR;
              Next: Str
            END;
PROCEDURE ReadChars(VAR F: TEXT; VAR Word: Str; FirstLetter: BOOLEAN);{прочитать следующее слово}
FUNCTION CompareStr(W1, W2: Str): INTEGER; {сравнить слова по длине возращает 1,0,-1 при w1>w2, w1=w2, w1<w2 соответственно}
PROCEDURE WriteStr(VAR F: TEXT; Wrd: Str);{вывод слова}
PROCEDURE DisposeStr(VAR W: Str); {очистка str типа}
FUNCTION CopyStr(Src: Str): Str;{Вызывает копию str, в случаях когда нужно сохранить оригинальный str}
PROCEDURE CallReadChars(VAR F: TEXT; VAR Word: Str);{прочитать слово}
IMPLEMENTATION
CONST
  LettersSet = ['a' .. 'z', 'A' .. 'Z', 'а' .. 'я', 'А' .. 'Я', 'ё', 'Ё'];
  BeforeYO = ['а' ..  'е'];
  AfterYO = ['ж' .. 'я'];
PROCEDURE ToLower(VAR Ch: CHAR);
BEGIN {ToLower}
  CASE Ch OF
    'A': Ch := 'a';
    'B': Ch := 'b';
    'C': Ch := 'c';
    'D': Ch := 'd';
    'E': Ch := 'e';
    'F': Ch := 'f';                   
    'G': Ch := 'g';
    'H': Ch := 'h';
    'I': Ch := 'i';
    'J': Ch := 'j';
    'K': Ch := 'k';
    'L': Ch := 'l';
    'M': Ch := 'm';
    'N': Ch := 'n';
    'O': Ch := 'o';
    'P': Ch := 'p';
    'Q': Ch := 'q';
    'R': Ch := 'r';
    'S': Ch := 's';
    'T': Ch := 't';
    'U': Ch := 'u';
    'V': Ch := 'v';
    'W': Ch := 'w';
    'X': Ch := 'x';
    'Y': Ch := 'y';
    'Z': Ch := 'z';
    'А': Ch := 'а';
    'Б': Ch := 'б';
    'В': Ch := 'в';
    'Г': Ch := 'г';
    'Д': Ch := 'д';
    'Е': Ch := 'е';
    'Ё': Ch := 'ё';
    'Ж': Ch := 'ж';
    'З': Ch := 'з';
    'И': Ch := 'и';
    'Й': Ch := 'й';
    'К': Ch := 'к';
    'Л': Ch := 'л';
    'М': Ch := 'м';
    'Н': Ch := 'н';
    'О': Ch := 'о';
    'П': Ch := 'п';
    'Р': Ch := 'р';
    'С': Ch := 'с';
    'Т': Ch := 'т';
    'У': Ch := 'у';
    'Ф': Ch := 'ф';
    'Х': Ch := 'х';
    'Ц': Ch := 'ц';
    'Ч': Ch := 'ч';
    'Ш': Ch := 'ш';
    'Щ': Ch := 'щ';
    'Ъ': Ch := 'ъ';
    'Ы': Ch := 'ы';
    'Ь': Ch := 'ь';
    'Э': Ch := 'э';
    'Ю': Ch := 'ю';
    'Я': Ch := 'я'
  END                                     
END; {ToLower}

FUNCTION CopyStr(Src: Str): Str;
VAR
  Ptr: Str;
BEGIN{CopyStr}
  IF Src = NIL
  THEN
    CopyStr := NIL
  ELSE
    BEGIN
      NEW(Ptr);
      Ptr^.Ch := Src^.Ch;
      Ptr^.Next := CopyStr(Src^.Next);
      CopyStr := Ptr
    END
END; {CopyStr}

FUNCTION IsLetter(Ch: CHAR): BOOLEAN;
BEGIN{IsLetter}
  IF Ch IN LettersSet
  THEN
    IsLetter := TRUE
  ELSE
    IsLetter := FALSE
END; {IsLetter}

PROCEDURE ReadChars(VAR F: TEXT; VAR Word: Str; FirstLetter: BOOLEAN);
VAR
  C: CHAR;
BEGIN{ReadChars}
  IF NOT EOF(F)
  THEN
    BEGIN
      READ(F, C);
      IF IsLetter(C) OR ((C = '-') AND (NOT FirstLetter))
      THEN
        BEGIN
          NEW(Word);
          ToLower(C);
          Word^.Ch := C;
          Word^.Next := NIL;
          ReadChars(F, Word^.Next, FALSE);
          IF (Word^.Ch = '-') AND (Word^.Next = NIL)
          THEN
            BEGIN
              DISPOSE(Word);
              Word := NIL
            END
          ELSE
            IF (Word^.Ch = '-') AND (Word^.Next^.Ch = '-') AND IsLetter(Word^.Next^.Next^.Ch)
            THEN
              BEGIN
                DISPOSE(Word^.Next);
                Word^.Next := Word^.Next^.Next
              END                                                
        END
    END                                                       
END;{ReadChars}

FUNCTION CompareStr(W1, W2: Str): INTEGER;
BEGIN {CmpStr}
  IF (W1 <> NIL) AND (W2 <> NIL)
  THEN                                                                                                                          
    IF ((W1^.Ch = 'ё') AND (W2^.Ch IN AfterYO)) OR ((W2^.Ch = 'ё') AND (W1^.Ch IN BeforeYO)) OR ((W1^.Ch <> 'ё') AND (W2^.Ch <> 'ё') AND (W1^.Ch < W2^.Ch))
    THEN
      CompareStr := -1                                                 
    ELSE                                                                                                                              
      IF ((W1^.Ch = 'ё') AND (W2^.Ch IN BeforeYO)) OR ((W2^.Ch = 'ё') AND (W1^.Ch IN AfterYO)) OR ((W1^.Ch <> 'ё') AND (W2^.Ch <> 'ё') AND (W1^.Ch > W2^.Ch)) 
      THEN
        CompareStr := 1
      ELSE
        CompareStr := CompareStr(W1^.Next, W2^.Next)
  ELSE
    IF (W1 = NIL) AND (W2 = NIL)
    THEN
      CompareStr := 0
    ELSE
      IF W1 = NIL
      THEN
        CompareStr := -1
      ELSE
        CompareStr := 1
END;{CmpStr}
PROCEDURE WriteStr(VAR F: TEXT; Wrd: Str);
BEGIN {WriteStr}
  IF Wrd <> NIL
  THEN
    BEGIN
      WRITE(F, Wrd^.Ch);
      WriteStr(F, Wrd^.Next)
    END
END;{WriteStr}

PROCEDURE DisposeStr(VAR W: Str);
VAR
  Next: Str;
BEGIN{DisposeStr}
  WHILE W <> NIL
  DO
    BEGIN
      Next := W^.Next;
      DISPOSE(W);
      W := Next
    END
END;{DisposeStr}

PROCEDURE CallReadChars(VAR F: TEXT; VAR Word: Str);
BEGIN
  ReadChars(F, Word, TRUE)
END;

BEGIN                               
END.
