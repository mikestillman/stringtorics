--------------------------------------------------------------
-- CalabiYauInToric                                 ----------
--------------------------------------------------------------
-- steps:
--  1. data cache should not have spaxces in key names (for simplicity of coding).
CalabiYauInToric.synonym = "Calabi-Yau hypersurface in a normal toric variety"
CalabiYauInToric.GlobalAssignHook = globalAssignFunction
CalabiYauInToric.GlobalReleaseHook = globalReleaseFunction
expression CalabiYauInToric := X -> if hasAttribute(X, ReverseDictionary) 
     then expression toString getAttribute(X, ReverseDictionary) else 
     (describe X)#0
net CalabiYauInToric := X -> net expression X     
describe CalabiYauInToric := X -> Describe (
    "A Calabi-Yau "|dim X|"-fold hypersurface with h11="|hh^(1,1) X|" and h21="|hh^(1,2) X |" in a "|(dim X + 1)|"-dimensional toric variety"
    )

CYDataFields = {
    -- first entry: true means it must exist and be in the main hash table
    --   false: it might exist, and is in the cache table.
    "polytopeData" => {value, Q -> toString Q#"id", ReflexivePolytope},
    "triangulation" => {value, toString, List},
    "id" => {value, toString, ZZ}
    }

-- These are the cache fields that we write to a string via 'dump'
CYDataCache = {
    -- first entry: true means it must exist and be in the main hash table
    --   false: it might exist, and is in the cache table.
    "c2" => {value, toString, List},
    "intersectionNumbers" => {value, toString, List},
    "toricIntersectionNumbers" => {value, toString, List},
    "toricMoriConeCap" => {value, toString, List}
    }

setCYIntersectionRing = (X, R) -> (
    -- X is a CalabiYauInToric
    -- R is a polynomial ring, or null (if not, an error is raised).
    n := hh^(1,1) X;
    if R =!= null then (
        if not instance(R, PolynomialRing) or numgens R != n then 
            error ("expected polynomial ring with "|n|" variables");
        X.cache.PicardRing = R;
        )
    else (
        a := getSymbol "a";
        X.cache.PicardRing = ZZ[a_1..a_n];
        );
    )

calabiYau = method(Options => {ID => null, Ring => null, PicardRing => null})
-- TODO, BUG!! The triang needs to indices in the Q rays.
calabiYau(CYPolytope, List) := CalabiYauInToric => opts -> (Q, triang) -> (
    error "use ReflexivePolytope, not CYPolytope...";
    X := new CalabiYauInToric from {
        symbol cache => new CacheTable,
        "polytopeData" => Q,
        "triangulation" => triang,
        "id" => if opts.ID === null then 0 else opts.ID;
        };
    setCYIntersectionRing(X, opts#Ring);
    X
    )
calabiYau(ReflexivePolytope, List) := CalabiYauInToric => opts -> (Q, triang) -> (
    optRing := if opts#Ring =!= null and opts#PicardRing =!= null then
        error "PicardRing and Ring are synonomous, can't provide both!";
   optsRing := if opts#PicardRing =!= null then opts#PicardRing else opts#Ring;
    X := new CalabiYauInToric from {
        symbol cache => new CacheTable,
        "polytopeData" => Q,
        "triangulation" => triang,
        "id" => if opts.ID === null then 0 else opts.ID
        };
    setCYIntersectionRing(X, optsRing);
    X
    )

-- calabiYau(Q, T): T a Triangulation on the rays of Q (raysMatrix Q, or a matrix with the same
-- columns).  X stores the list max T (as the List version does), and keeps a Triangulation on
-- raysMatrix Q as triangulation X.
calabiYau(ReflexivePolytope, Triangulation) := CalabiYauInToric => opts -> (Q, T) -> (
    A := raysMatrix Q;
    if matrix T =!= A and entries matrix T =!= entries A then
        error "calabiYau: expected a triangulation of the rays of Q (in the order of rays Q)";
    X := calabiYau(Q, max T, opts);
    X.cache#"triangulation" = if matrix T === A then T else triangulation(A, max T);
    X
    )

cyData = method(Options => options calabiYau)
cyData(CYPolytope, List) := opts -> (Q, triang) -> calabiYau(Q, triang, opts)

picardRing = method()
picardRing CalabiYauInToric := X -> X.cache.PicardRing

cyData(String, Function) :=
calabiYau(String, Function) := CalabiYauInToric => opts -> (str, F) -> (
    -- F is a function which takes an id of a ReflexivePolytope and returns the ReflexivePolytope
    -- The string is the value taken from a CY database .
    L := lines str;
    if L#0 != "CYData" then error("string is not in proper format: "|L#0);
    fields := hashTable for i from 1 to #L-1 list getKeyPair L#i;
    -- First get the main elements (these are required!):
    polytopeid := value fields#"polytopeData";
    required := for field in CYDataFields list (
        k := field#0;
        if k === "polytopeData" then (
            "polytopeData" => F polytopeid
            )
        else (
            readFcn := field#1#0;
            if fields#?k then k => readFcn fields#k else error("expected key "|k)
        ));
    X := new CalabiYauInToric from prepend(symbol cache => new CacheTable, required);
    -- now read in the cache values (including "id" value, if any)
    for field in CYDataCache do (
        k := field#0;
        readFcn := field#1#0;
        if fields#?k then X.cache#k = readFcn fields#k;
        );
    setCYIntersectionRing(X, opts#Ring);
    X
    )

dump CalabiYauInToric := String => {} >> opts -> X -> (
    s1 := "CYData\n";
    strs := for field in CYDataFields list (
        k := field#0;
        writerFunction := field#1#1;
        if not X#?k then error("expected key: "|k#0);
        "  " | k | ":" | writerFunction(X#k) | "\n"
        );
    strs2 := for field in CYDataCache list (
        k := field#0;
        writerFunction := field#1#1;
        if not X.cache#?k then continue;
        "  " | k | ":" | writerFunction(X.cache#k) | "\n"
        );
    strs = join({s1}, strs, strs2);
    concatenate strs
    )

makeCY = method(Options => options calabiYau)
makeCY ReflexivePolytope := CalabiYauInToric => opts -> Q -> calabiYau(Q, findOneFRST Q, opts)

makeCY CYPolytope := CalabiYauInToric => opts -> Q -> (
    error "makeCY CYPolytope: use ReflexivePolytope instead";
    P2 := polytope Q;
    (LP,tri) := regularStarTriangulation(dim P2-2,P2);
    if rays Q =!= LP then error "I have a lattice point mismatch";
    cyData(Q, tri, opts)
    )    

makeCY(List, List) := CalabiYauInToric =>  opts -> (pts, triangulation) -> (
    error "is anyone using me?  This function is messed up...";
    -- We keep the translation around?
    Q := ReflexivePolytope pts; -- TODO: is this correct?  Don't we want to grab the vertices??
    -- now we need the translation from old vertices to new.
    H := hashTable for i from 0 to #rays Q - 1 list (rays Q)#i => i;
    mapping := hashTable for i from 0 to #pts-1 list (
        p := pts#i;
        if all(p,a -> a == 0) then continue; -- leave out the origin
        if H#?p then i => H#p else 
            error("lattice point found which is likely interior to a facet: "|(toString p))
        );
    tri := sort for t in triangulation list (
        sort for t1 in drop(t,1) list mapping#t1
        );
    Q.cache#"vertex translation" = mapping;
    calabiYau(Q, tri, opts)
    )


normalToricVariety CalabiYauInToric := opts -> X -> (
    if not X.cache.?NormalToricVariety then X.cache.NormalToricVariety = (
        Q := X#"polytopeData";
        T := X#"triangulation";
        GLSM := transpose matrix degrees Q;
        -- the class map must include any torsion in the class group (see classMapFromGLSM)
        normalToricVariety(rays Q, T, opts, WeilToClass => classMapFromGLSM(rays Q, GLSM))
        );
    X.cache.NormalToricVariety
    )

rays CalabiYauInToric :=  List => {} >> o -> X -> rays cyPolytope X
max CalabiYauInToric := X -> X#"triangulation"

-- triangulation X: the fan of X's toric variety, as a Triangulation on raysMatrix Q (Q = the
-- polytope of X; no origin), cached in X.cache.  (All CalabiYauInToric's are Batyrev ones for now.)
triangulation CalabiYauInToric := Triangulation => opts -> X -> (
    if opts.Homogenize =!= null then error "Homogenize flag is not used in this method";
    if not X.cache#?"triangulation" then
        X.cache#"triangulation" = triangulation(raysMatrix X#"polytopeData", max X);
    X.cache#"triangulation"
    )

cyPolytope CalabiYauInToric := opts -> X -> X#"polytopeData"
reflexivePolytope CalabiYauInToric := opts -> X -> X#"polytopeData"
dim CalabiYauInToric := X -> dim ambient X - 1
polytope CalabiYauInToric := X -> polytope cyPolytope X
polytope(CalabiYauInToric, String) := (X, which) -> polytope(cyPolytope X, which)
basisIndices CalabiYauInToric := List => X -> basisIndices cyPolytope X
degrees CalabiYauInToric := List => X -> degrees cyPolytope X

ambient CalabiYauInToric := X -> normalToricVariety X

label = method()
label CYPolytope := Q -> Q#"id"
label ReflexivePolytope := Q -> Q#"id"
label CalabiYauInToric := X -> (label reflexivePolytope X, X#"id")

hh(Sequence, CalabiYauInToric) := (pq, X) -> hh^pq reflexivePolytope X

isFavorable CalabiYauInToric := Boolean => X -> isFavorable reflexivePolytope X

abstractVariety CalabiYauInToric := opts -> X -> (
    -- Store this with X.
    V := ambient X;
    aX := completeIntersection(V, {-toricDivisor V});
    abstractVariety(aX, base())
    )
abstractVariety(CalabiYauInToric, AbstractVariety) := opts -> (X, pt) -> (
    -- Store this with X?
    -- Check: pt is of dimension zero?
    V := ambient X;
    aX := completeIntersection(V, {-toricDivisor V});
    abstractVariety(aX, pt)
    )

-- restrictTriangulation: returns a List of
--   {2-face indices, 
--    all indices of points in in this 2-face, 
--    the triangles in this 2-face, 
--    genus of this face}
-- TODO: need also a function which returns just: triangles, genus information.

restrictTriangulation CalabiYauInToric := List => (X) -> (
    -- given X, we use its annotated faces and its triangulation, to write down the triangulations of the 2-faces
    -- of the corresponding reflexive polytope in the N lattice side.
    Q := reflexivePolytope X;
    F := annotatedFaces Q;
    twofaces := for x in F list if x#0 =!= 2 then continue else {x#1, x#2, x#4};
    T := max X; -- triangulation
    for t2 in twofaces list (
        a := set t2#1; -- these are the indices we want.
        atri := sort unique for t in T list (
            b := sort toList(a * set t);
            if #b == 3 then b else continue
            );
        {t2#0, t2#1, atri, t2#2}
        )
    )

restrictTriangulation(ZZ, CalabiYauInToric) := List => (d, X) -> (
    -- given X, we use its annotated faces and its triangulation, to
    -- write down the triangulations of the dim d-faces of the
    -- corresponding reflexive polytope in the N lattice side.
    Q := reflexivePolytope X;
    F := annotatedFaces Q;
    dfaces := for x in F list if x#0 =!= d then continue else x#2;
    T := max X; -- triangulation
    sort unique flatten for td in dfaces list (
        a := set td; -- these are the indices we want.
        atri := sort unique for t in T list (
            b := sort toList(a * set t);
            if #b == d+1 then b else continue
            );
        atri
        )
    )

lineBundle(CalabiYauInToric, List) := (X, deg) -> (
    if not all(deg, x -> instance(x, ZZ)) or #deg =!= degreeLength ring ambient X
    then error("expected multidegree of length "|degreeLength ring ambient X);
    new LineBundle from {
        symbol cache => new CacheTable,
        symbol variety => X,
        symbol degree => deg
        }
    )

degree LineBundle := L -> L.degree
variety LineBundle := L -> L.variety

installMethod(symbol _, OO, CalabiYauInToric, LineBundle => 
     (OO,X) -> lineBundle(X, (degree 1_(ring ambient X)))
     )

LineBundle Sequence := (L, deg) -> (
    lineBundle(variety L, degree L + toList deg)
    )

equations CalabiYauInToric := List => X -> (
    if not X.cache.?Equations then X.cache.Equations = (
        V := ambient X;
        {random(degree(-toricDivisor V), ring V)} -- TODO: (1) allow tuned equations, (2) do the random call more efficiently.
        );
    X.cache.Equations
    )

toricMoriCone = method()
toricMoriConeCap = method()

setToricMoriConeCap = method()
setToricMoriConeCap(CalabiYauInToric, List) := List => (Y, Xs) -> (
    -- does nothing if Y is not favorable
    -- Xs are all of the CY3's equivalent to Y (including Y), but NO others.
    --myNTFE := restrictTriangulation Y;
    --myXs := select(Xs, X0 -> restrictTriangulation X0 === myNTFE);
    if not isFavorable Y then null
    else
        Y.cache#"toricMoriConeCap" = sort entries transpose rays dualCone posHull matrix{for X in Xs list rays dualCone toricMoriCone X}
    )
setToricMoriConeCap CalabiYauInToric := List => Y -> (
    -- Xs are all of the CY3's equivalent to Y (including Y), possibly includes others too?
    if not isFavorable Y then return null;
    Q := cyPolytope Y;
    Xs := findAllCYs(Q, NTFE => false, Automorphisms => false);
    myNTFE := restrictTriangulation Y;
    myXs := select(Xs, X0 -> restrictTriangulation X0 === myNTFE);
    Y.cache#"toricMoriConeCap" = sort entries transpose rays dualCone posHull matrix{for X in myXs list rays dualCone toricMoriCone X};
    )
    
toricMoriConeCap CalabiYauInToric := List => Y -> (
    if not isFavorable Y then return null;
    if not Y.cache#?"toricMoriConeCap" then setToricMoriConeCap Y;
    Y.cache#"toricMoriConeCap"
    )

-- Scratch code for restrictTriangulation/automorphisms moved to ScratchCalabiYauInToric.m2
