% example for Advent of Code
% - read a sample file and parse lines of integers one at a time

N	IS    1000                % range of data is assumed 0 - N
id      IS    $0
t       IS    $1
c       IS    $2

Nreg    GREG  N
i       IS    $0
c1      IS    $3
c2      IS    $4
c3      IS    $5
i1      IS    $6
i2      IS    $7
i3      IS    $8
f       IS    $9

        LOC     Data_Segment
        GREG    @
Name    BYTE    "day-01/sample.txt",0
Buffer  BYTE    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        BYTE    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
Args	OCTA	0,0
RangeMsg BYTE   "value out of range (must be < N)",10,0	
        LOC     (@+7)&-8            % align to an octabyte
TopOut  OCTA    0,0,0,0,0,0         % Top3 results: 3 ids, then their 3 counts
Counts  GREG    @                   % the count table
        LOC     @+8*N               % N zeroed octabytes

        LOC     #100
Main    LDA     $2,Args
        LDA     $1,Name
        STO     $1,$2,0
        SET     $1,TextRead
        STO     $1,$2,8
        SET     $255,$2
        TRAP    0,Fopen,3
        BN      $255,Fail

        SET     $5,0                % lines read
        LDA     $6,Buffer

Next    STO     $6,$2,0
        SET     $1,32
        STO     $1,$2,8
        SET     $255,$2
        TRAP    0,Fgets,3
        BN      $255,Done

        SET     $7,0
        SET     $8,0
Digit   LDBU    $9,$6,$8
        SUB     $9,$9,'0'
        CMPU    $10,$9,10
        BNN     $10,Parsed
        MUL     $7,$7,10
        ADD     $7,$7,$9
        INCL    $8,1
        JMP     Digit
Parsed  BZ      $8,Next
        INCL    $5,1
        SET     $12,$7
        PUSHJ   $11,Incr
        JMP     Next

Done    SET     $255,3
        TRAP    0,Fclose,3

        % --- top three values by frequency
        PUSHJ   $11,Top3            % no arguments; results land in TopOut
        LDA     $2,TopOut
        LDO     $8,$2,0             % $8,$9,$10   = the three values
        LDO     $9,$2,8
        LDO     $10,$2,16
        LDO     $11,$2,24           % $11,$12,$13 = their counts
        LDO     $12,$2,32
	LDO	$13,$2,40

% answer = $8 * $9 * $10, the three values loaded from TopOut above
        MUL     $14,$8,$9
        MUL     $14,$14,$10         % $14 = product

        SET     $255,0              % exit code: the product is far above 255
        TRAP    0,Halt,0
Fail    SET     $255,1
        TRAP    0,Halt,0

% Incr: Counts[id] += 1
Incr    SET     c,N
        CMPU    t,id,c              % t = -1 if id < N
        BN      t,InRange
        LDA     $255,RangeMsg
        TRAP    0,Fputs,StdErr
        SET     $255,2              % exit code 2
        TRAP    0,Halt,0
InRange SLU     t,id,3              % t = id*8
        LDO     c,Counts,t
        ADD     c,c,1
        STO     c,Counts,t
        POP     0,0

% Top3: scan Counts[0..N-1] for the three largest counts
% Ties keep the lower value. Stores ids then counts in TopOut
% reversed for part 2 the least 3
Top3    SET   i,0
        SET   c1,#7FFF      % start at "infinity": no real count is above it
        SET   c2,#7FFF
        SET   c3,#7FFF
Loop    SLU   t,i,3
        LDO   c,Counts,t
        BZ    c,TNext       % never seen: not a candidate
        CMP   f,c,c1
        BN    f,New1        % c < c1
        CMP   f,c,c2
        BN    f,New2
        CMP   f,c,c3
        BN    f,New3
TNext   ADD   i,i,1
        CMP   f,i,Nreg
        BN    f,Loop        % i < N
        LDA   t,TopOut
        STO   i1,t,0
        STO   i2,t,8
        STO   i3,t,16
        STO   c1,t,24
        STO   c2,t,32
        STO   c3,t,40
        POP   0,0

New1    SET   c3,c2
        SET   i3,i2
        SET   c2,c1
        SET   i2,i1
        SET   c1,c
        SET   i1,i
        JMP   TNext
New2    SET   c3,c2
        SET   i3,i2
        SET   c2,c
        SET   i2,i
        JMP   TNext
New3    SET   c3,c
        SET   i3,i
        JMP   TNext

