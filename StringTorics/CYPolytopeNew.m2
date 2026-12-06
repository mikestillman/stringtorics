CYPolytopeNew = new Type of HashTable
CYPolytopeNew.synonym = "reflexive polytope"
CYPolytopeNew.GlobalAssignHook = globalAssignFunction
CYPolytopeNew.GlobalReleaseHook = globalReleaseFunction
expression CYPolytopeNew := X -> if hasAttribute (X, ReverseDictionary) 
    then expression getAttribute (X, ReverseDictionary) else 
    (describe X)#0
describe CYPolytopeNew := X -> Describe (expression CYPolytopeNew) (
    expression X#"vertices")
net CYPolytopeNew := X -> net expression X

-- The following type contains the data for a (usually reflexive) lattice polytope Q.
-- Assumptions about this lattice polytope:
-- 1. dim Q = ambientDimension Q (i.e. Q is full dimensional).  Should we remove this?
-- 2. Q contains the origin in its interior
-- 3. Q usually is reflexive, or has only one interior point, and/or has Fine interior = origin.
-- 4. Data: a list of vertices (list of list of integers)
-- 5. Stashed data: label, hyperplane equations
--    and
--   lattice points, face dimensions, annotated faces, automorphisms
-- 6. if dim Q == 3 and Q is reflexive, then there may be further fields (glsm, favorable, h11, h21, basisIndices, ...)
CYPolytopeNew = new Type of HashTable

CYPolytopeNewFields = {
    "vertices" => {value, toString, List},
    "id" => {value, toString, ZZ} -- MES TODO: move this to cache?
    }

-- These are the cache fields that we write to a string via 'dump'
CYPolytopeNewCache = {
    -- these fields may or may not exist in a specific CYPolytope object.
    "latticePoints" => {value, toString, List},
    "faceDimensions" => {value, toString, List},
    "favorable" => {value, toString, Boolean},
    "h11" => {value, toString, ZZ},
    "h21" => {value, toString, ZZ},
    "basisIndices" => {value, toString, List}, -- is this only valid for Batyrev CY's?
    "glsm" => {value, toString, List},
    "annotatedFaces" => {value, toString, List},
    "automorphisms" => {value, toString, List},
    "autPermutations" => {value, toString, List},
    "allFRVTs" => {value, toString, Boolean},
    "allFRSTs" => {value, toString, Boolean},
    "ptriangulations" => {value, toString, List},
    "vtriangulations" => {value, toString, List}  -- simplicial fans which are not induced by the polytope
    }

cyPolytopeNew = method(Options => {
        ID => null
        })

isReflexive CYPolytopeNew := Boolean => {} >> opts -> Q -> isReflexive polytope Q

isWellDefined CYPolytopeNew := Boolean => Q -> isReflexive Q -- TODO: this is no longer correct.
  -- For instance, we allow canonical polytopes potentially.

-- `cyPolytopeNew` Polyhedron: create a CYPolytopeNew object from a Polyhedra Polyhedron object
cyPolytopeNew Polyhedron := CYPolytopeNew => opts -> P2 -> (
    if not isReflexive P2 then error "expected a reflexive polytope";  -- POLYHEDRA call
    verts := vertices P2;  -- POLYHEDRA call
    (vertsZZ, err) := trap lift(verts, ZZ);
    if err =!= null then error err;
    Q := new CYPolytopeNew from {
        symbol cache => new CacheTable,
        "vertices" => entries transpose vertsZZ,
        "id" => if opts.ID === null then 0 else opts.ID
        };
    Q.cache#"N polytope" = P2;
    Q
    )

-- REVIEW
dump CYPolytopeNew := String => {} >> opts -> (Q) -> (
    s1 := "ReflexiveData\n";
    strs := for field in CYPolytopeNewFields list (
        k := field#0;
        writerFunction := field#1#1;
        if not Q#?k then error("expected key: "|k#0);
        "  " | k | ":" | writerFunction(Q#k) | "\n"
        );
    strs2 := for field in CYPolytopeNewCache list (
        k := field#0;
        writerFunction := field#1#1;
        if not Q.cache#?k then continue;
        "  " | k | ":" | writerFunction(Q.cache#k) | "\n"
        );
    strs = join({s1}, strs, strs2);
    concatenate strs
    )

-- REVIEW
--getKeyPair = method()
getKeyPair String := Sequence => str -> (
    str1 := replace("^ *", "", str);
    result := separate(" *: *", str1); -- separate at colon, ignoring white space around colon.
    if #result != 2 then error("expected a key and a value for "|str);
    toSequence result
    )

-- REVIEW
cyPolytopeNew String := CYPolytopeNew => opts -> str -> (
    L := lines str;
    if L#0 != "ReflexiveData" then error ("string is not in proper format, received: "|L#0);
    fields := hashTable for i from 1 to #L-1 list getKeyPair L#i;
    -- First get the main elements (these are required!):
    required := for field in CYPolytopeNewFields list (
        k := field#0;
        readFcn := field#1#0;
        if fields#?k then k => readFcn fields#k else error("expected key "|k)
        );
    Q1 := new CYPolytopeNew from prepend(symbol cache => new CacheTable, required);
    -- now read in the cache values (including "id" value, if any)
    for field in CYPolytopeNewCache do (
        k := field#0;
        readFcn := field#1#0;
        if fields#?k then Q1.cache#k = readFcn fields#k;
        );
    --TODO: allow ID as optional argument here?  If so, add it to required...
    --if opts.ID =!= null then Q1.cache#"id" = opts.ID; -- just for compatibility with other constructors...
    Q1
    )

-- REVIEW
cyPolytopeNew List := CYPolytopeNew => opts -> vertices -> (
    P2 := convexHull transpose matrix vertices;
    cyPolytopeNew(P2, opts)
    )
-- REVIEW
cyPolytopeNew Matrix := CYPolytopeNew => opts -> vertices -> (
    P2 := convexHull vertices;
    cyPolytopeNew(P2, opts)
    )

-- cyPolytope: Deprecated
-- cyPolytope = method(Options => options cyPolytopeNew)
-- cyPolytope List := CYPolytopeNew => opts -> vertices -> (
--     return cyPolytopeNew(vertices, opts);
--     -- error "calling cyPolytope List";
--     -- cyPolytope(transpose matrix vertices, opts)
--     )
-- cyPolytope Matrix := CYPolytopeNew => opts -> vertices -> (
--     return cyPolytopeNew(vertices, opts);
--     -- error "calling cyPolytope Matrix";
--     -- P2 := convexHull vertices;
--     -- cyPolytope(P2, opts)
--     )
-- cyPolytope KSEntry := opts -> tope -> cyPolytopeNew(tope, opts)
-- cyPolytope String := opts -> str -> cyPolytopeNew(str, opts)

-- REVIEW
cyPolytopeNew KSEntry := CYPolytopeNew => opts -> tope -> (
    -- KSEntry is a Kreuzer-Skarke polytope entry, returned from
    --   CYPolytopeNewsDB functions.
    P1 := convexHull matrix tope;
    P2 := polar P1;
    cyPolytopeNew(P2, opts, ID => label tope)
    )

-- REVIEW
vertices CYPolytopeNew := Q -> Q#"vertices"

halfspaces CYPolytopeNew := Q -> (
    -- TODO: if this lies on an affine space, place those into here too?
    -- But a current restriction/assumption is that Q has full dimension.
    Q.cache#"halfspaces" ??= (
        (A,b) := halfspaces polytope Q;
        (AZZ, err1) := trap lift(A, ZZ);
        (bZZ, err2) := trap lift(b, ZZ);
        if AZZ === null then error err1;
        if bZZ === null then error err2;
        (AZZ, bZZ)
        )
    )

latticePoints CYPolytopeNew := Matrix => Q -> (
    Q.cache#"latticePoints" ??= (
        (AZZ, bZZ) := halfspaces Q;
        normalizLatticePoints(AZZ, bZZ)
        )
    )

-- latticePointListNew = method()
-- latticePointListNew CYPolytopeNew := Q -> (
--     lp := latticePoints Q;
--     P := polytope Q;
--     L := entries transpose lp;
--     return for p in L list minimalFace(P, p);
--     elapsedTime L1 := sort for i from 0 to #L-1 list (
--         f := minimalFace(P, L#i);
--         {dim(P,f), L#i, f}
--         );
--     --L1 := sort for i from 0 to #L-1 list {faceDim(P,minimalFace(P,L#i)),L#i};
--     L2 := L1/(x -> x#1); -- select the actual lattice point
--     -- now set the hash tables:
--     -- lattice point => index
--     H0 := hashTable for i from 0 to #L2-1 list L2#i => i;
--     P.cache.TCILatticePointHash = H0;
--     -- face => interior lattice points
--     H1 := partition(x -> last x, L1); -- partition on minimal face
--     H2 := applyPairs(H1, (k,v) -> (k,v/(v1 -> H0#(v1#1))));
--     P.cache.TCIInteriorLatticeHash = H2;
--     L2
--     )


-- REVIEW
-- latticePoints CYPolytopeNew := Q -> (
--     if not Q.cache#?"latticePoints" then (
--         computeRaysAndDimensions Q;
--         );
--     Q.cache#"latticePoints"
--     )

-- REVIEW, make sure indices are correct!
--faceDimensions = method()
faceDimensions CYPolytopeNew := Q -> (
    if not Q.cache#?"latticePoints" then (
        computeRaysAndDimensions Q;
        );
    Q.cache#"faceDimensions"
    )

-- REVIEW
--faceDimension = method()
faceDimension(CYPolytopeNew, ZZ) := ZZ => (Q, indx) -> (
    LPdims := faceDimensions Q;
    if indx < 0 or indx >= #LPdims then
        error "index of lattice point out of range";
    LPdims#indx
    )

dim CYPolytopeNew := ZZ => Q -> rank matrix vertices Q

-- REVIEW
computeRaysAndDimensions = method(Options => { InteriorFacets => false }) -- (2026-11-30) no longer used by ReflexivePolytope
computeRaysAndDimensions CYPolytopeNew := opts -> Q -> (
    -- sets faceDimensions too,
    -- BUG: make sure points correspond to points
    --   also, really slow...
    P2 := polytope Q;
    (LP, LPdim) := latticePointsAndDimensions P2;
    Q.cache#"latticePoints" = LP;
    Q.cache#"faceDimensions" = LPdim;
    )

-- REVIEW
rays CYPolytopeNew := List => { InteriorFacets => false } >> opts -> (Q -> (
    if not Q.cache#?"latticePoints" then (
        computeRaysAndDimensions Q; -- this keeps lattice points sorted in increasing face dimension, *always*
        );
    LP := Q.cache#"latticePoints";
    LPdim := Q.cache#"faceDimensions";
    dimQ := LPdim#-1; -- this is the dimension of the face containing the origin.
    topdim := if opts.InteriorFacets then dimQ - 1 else dimQ - 2;
    topval := position(LPdim, a -> a > topdim);
    if topval === null then error "internal error: CYPolytopeNew is missing an interior vertex!";
    LP_{0..topval-1}
    --for i from 0 to #LP-1 list if LPdim#i <= topdim then LP#i else continue
    ))

-- REVIEW
polytope(CYPolytopeNew, String) := Polyhedron => (Q, which) -> (
    if not Q.cache#?"N polytope" then (
        Q.cache#"N polytope" = convexHull transpose matrix vertices Q;
        );
    P2 := Q.cache#"N polytope";
    if which === "N" then (
        P2
        )
    else if which === "M" then (
        if not Q.cache#?"M polytope" then (
            Q.cache#"M polytope" = polar P2;
            );
        Q.cache#"M polytope"
        )
    else
      error "expected second argument to be either \"M\" or \"N\""
    )
-- REVIEW
polytope CYPolytopeNew := Polyhedron => Q -> polytope(Q, "N")

-- REVIEW
polar CYPolytopeNew := CYPolytopeNew => Q -> cyPolytopeNew polytope(Q, "M")

-- REVIEW
annotatedFaces CYPolytopeNew := Q -> (
    if not Q.cache#?"annotatedFaces" then (
        -- note: annotatedFaces uses the list of lattice points of P2, but that is the same as
        -- the list of lattice points of Q
        P2 := polytope(Q, "N");
        Q.cache#"annotatedFaces" = annotatedFaces P2;
        );
    Q.cache#"annotatedFaces"
    )

-- REVIEW
--findTwoFaceInteriorDivisors = method()
findTwoFaceInteriorDivisors CYPolytopeNew := List => Q -> (
    -- returns a list of:
    -- {i, {g, ind}}
    -- {i:nonfavorable divisor index, {g:genus of 2-face, ind:index of 2-face in annotatedFaces Q}}
    A := annotatedFaces Q;
    on1skeleton := set sort unique flatten for x in A list if x#0 <= 1 then x#2 else continue;
    A2 := positions(A, x -> x#0 == 2 and x#3 > 0 and x#4 > 0);
    flatten for a in A2 list (
        thisface := A#a; -- note thisface#2 is the list of all lattice point indices on this face.
                          --      thisface#4 is the genus of this face.
        nonfavs := sort toList(set thisface#2 - on1skeleton);
        for x in nonfavs list {x, {thisface#4, a}}
        )
    )

-- REVIEW
findSuitableSetNew = (setstotry, Z) -> (
    for g in setstotry do if abs det(Z_g) == 1 then return g;
    null
    )

-- REVIEW
computeGLSMNew = Q -> (
    -- input: Q:CYPolytopeNew
    -- consequences: fields "glsm", "basisIndices", "toricBasisIndices" are set, if they have not been set yet.
    if Q.cache#?"glsm" then return;
    dimQ := dim Q;
    rayIndices := for i from 0 to #rays Q - 1 list if (faceDimensions Q)#i <= dimQ-2 then i else continue;
    raysToKeep := for i in rayIndices list (rays Q)#i;
    mLP := transpose matrix raysToKeep;
    D := transpose syz mLP; -- use LLL?
    -- D := transpose LLL syz M; -- which line should we use?
    nonfavsList := findTwoFaceInteriorDivisors Q;
    -- TODO: should nonfavsList be stashed into Q?
    nonfavs := for f in nonfavsList list f#0; -- list of indices of non-favorable divisors.
    rest := sort toList(set(0..numcols D-1) - set nonfavs);
    setstotry := for f in subsets(rest, numrows D - #nonfavs) list (f | nonfavs); -- really want to do these 1 by 1...?
    good := findSuitableSetNew(setstotry, D);
    if good === null then error "rats: cannot find basis set including all the non-favorables";
    H := hashTable nonfavsList;
    basind := flatten for i in good list if not H#?i then i else (
        g := H#i#0; -- genus of the 2-face
        for j from 0 to g list (i,j)
        );
    GLSM := (D_good)^-1 * D;
    Q.cache#"basisIndices" = basind;
    Q.cache#"toricBasisIndices" = good;
    Q.cache#"glsm" = entries transpose GLSM;
    )

-- REVIEW
degrees CYPolytopeNew := List => Q -> (
    if not Q.cache#?"glsm" then computeGLSMNew Q;
    Q.cache#"glsm"
    )

-- REVIEW
--basisIndices = method()
basisIndices CYPolytopeNew := List => Q -> (
    if not Q.cache#?"basisIndices" then computeGLSMNew Q;
    Q.cache#"basisIndices"
    )

-- REVIEW
isFavorable CYPolytopeNew := Boolean => Q -> (
    if not Q.cache#?"favorable" then computeH11H21New Q;
    Q.cache#"favorable"
    )

-- REVIEW
computeH11H21New = Q -> (
    if Q#?"h11" then return;
    if dim Q =!= 4 then
        error "Hodge numbers for a CYPolytopeNew are only implemented currently for dim=4";
    -- input: a 4D reflexive polytope
    -- consequences: h11, h21, favorable are all set in Q.cache
    A := annotatedFaces Q; -- polytope on N side.
    A0 := for x in A list if x#0 == 0 then drop(x,1) else continue; -- annotatedFaces(0, P);
    A1 := for x in A list if x#0 == 1 then drop(x,1) else continue; -- annotatedFaces(1, P);
    A2 := for x in A list if x#0 == 2 then drop(x,1) else continue; -- annotatedFaces(2, P);
    A3 := for x in A list if x#0 == 3 then drop(x,1) else continue; -- annotatedFaces(3, P);
    npM := A/(x -> x#4)//sum + 1;
    npN := A/(x -> x#3)//sum; -- origin is included in the dim 4 face.
    -- points in facets (on M side) -- this is part of h21
    -- points in facets (on N side) -- this is part of h11
    facetInteriorsM := A0/(v -> v#3)//sum;
    facetInteriorsN := A3/(v -> v#2)//sum;
    -- points interior to 2-faces (times their genus) (on M-side)
    -- points interior to 2-faces (times their genus) (on N-side)
    twoFacesM := A1/(v -> v#2 * v#3)//sum;
    twoFacesN := A2/(v -> v#2 * v#3)//sum;
    -- now set the h11, h21.
    h11 := npN - 5 - facetInteriorsN + twoFacesN;
    h21 := npM - 5 - facetInteriorsM + twoFacesM;
    Q.cache#"h11" = h11;
    Q.cache#"h21" = h21;
    Q.cache#"favorable" = (twoFacesN == 0);
    )

-- REVIEW
hh(Sequence, CYPolytopeNew) := (pq, Q) -> (
    computeH11H21New Q;
    (p,q) := pq;
    if p > q then (p, q) = (q, p);
    if p == 0 then (
        if q == 3 or q == 0 then 1 else 0
        )
    else if p == 1 then (
        if q == 1 then Q.cache#"h11"
        else if q == 2 then Q.cache#"h21"
        else 0
        )
    else if p == 2 then (
        if q == 2 then Q.cache#"h11" else 0
        )
    else if p == 3 then (
        if q == 3 then 1
        else 0
        )
    )

------------------------------------
-- Isomorphisms and automorphisms --
------------------------------------
-- The heavy lifting (such as it is) is in MyPolyhedra.m2
-- REVIEW
isomorphisms(CYPolytopeNew, CYPolytopeNew) := (P, Q) -> (
    isomorphisms(polytope P, polytope Q, annotatedFaces P, annotatedFaces Q)
    )

-- REVIEW
computeAutomorphismsNew = Q -> (
    -- Q is a CYPolytopeNew
    -- this functions sets "automorphisms" and "autPermutations" in Q.cache, if needed.
    -- We are setting both versions at once.
    -- This could be slower, if so, we should change that.
    if Q.cache#?"automorphisms" then return;
    Q.cache#"automorphisms" = (
        P := polytope(Q, "N");
        auts := isomorphisms(Q, Q);
        G := sort for x in auts list entries x;
        G
        );
    Q.cache#"autPermutations" = (
        raysQ := rays Q;
        raysMatrices := for v in rays Q list transpose matrix {v};
        raysHash := hashTable for i from 0 to #raysMatrices - 1 list raysMatrices#i => i;
        for g in G list (
            m := matrix g;
            for v in raysMatrices list raysHash#(m * v)
            )
        ); 
    )

-- REVIEW
automorphisms CYPolytopeNew := {} >> opts -> Q -> (
    computeAutomorphismsNew Q;
    Q.cache#"automorphisms"
    )
--automorphismsAsPermutations = method()
-- REVIEW
automorphismsAsPermutations CYPolytopeNew := {} >> opts -> Q -> (
    computeAutomorphismsNew Q;
    Q.cache#"autPermutations"
    )

-------------------------------
-- Triangulations -------------
-- Both point configurations --
-- and vector configurations --
-------------------------------
-- REVIEW
-- (was isTriangulationOfPolytope; renamed when that was removed from ReflexivePolytopes.m2)
isTriangulationOfPolytopeNew = method()
isTriangulationOfPolytopeNew(CYPolytopeNew, List) := Boolean => (Q, T) -> (
    -- important assumption: T *is* a triangulation of the vector configuration given
    -- by `rays Q`.
    -- I could imagine this being slow, but so far it seems ok
    facetsQ := for x in annotatedFaces Q list if x#0 =!= dim Q - 1 then continue else set x#2;
    for t in T do (
        if any(facetsQ, f -> isSubset(t, f)) then continue else return false;
        );
    true
    )
-- REVIEW
isTriangulationOfPolytopeNew(CYPolytopeNew, Triangulation) := (Q, T) -> isTriangulationOfPolytopeNew(Q, max T)

-- local function
-- REVIEW
computeFRVTsNew = Q -> (
    -- sets "ptriangulations", "vtriangulations" (these are the ones that are *not* in ptriangulations.
    -- also sets "allPtriangulations", "allVtriangulations"
    -- maybe: FRSTs, FRVTs
    --  where FRSTs are the fine regular star triangulations, that is, the triangulations of the
    --   point set given by the rays of Q.
    --  FRVTs: fine regular vector triangulations, that are not in the above list.
    -- If we have computed all triangulations, we also set allFRVTs to true.  If we have computed some,
    --  but are not sure if we have them all,we set it to false.  Not set at all: means we have not
    --  computed triangulations yet.
    if Q.cache#?"allFRVTs" and Q.cache#"allFRVTs" then return;
    -- these are currently all FINE, REGULAR triangulations.  TODO question: should we include non-fine
    -- triangulations too?
    -- TODO: maybe have a max number we stash?
    vtris := findAllSimplicialFans(transpose matrix rays Q);
    H := partition(t -> isTriangulationOfPolytopeNew(Q,t), vtris, {true, false});
    Q.cache#"vtriangulations" = sort for t in H#false list t; -- might be zero of these
    if not Q.cache#?"allFRSTs" then (
        Q.cache#"ptriangulations" = sort for t in H#true list t; -- there had better be at least one here.
        Q.cache#"allFRSTs" = true;
        ); -- TODO possibly: check that what is there is the same as what we have just computed?
    Q.cache#"allFRVTs" = true; -- currently, we have not coded the partial computation of these fans..
    )

-- REVIEW
computeFRSTsNew = Q -> (
    if Q.cache#?"allFRSTs" and Q.cache#"allFRSTs" then return;
    Ts := findAllFRSTs transpose matrix rays Q;
    Q.cache#"ptriangulations" = Ts;
    Q.cache#"allFRSTs" = true;
    );

-- REVIEW
findAllFRSTs CYPolytopeNew := List => Q -> (
    if not Q.cache#?"allFRSTs" then computeFRSTsNew Q;
    Q.cache#"ptriangulations"
    )

-- REVIEW
findAllFRVTsNew = method()
findAllFRVTsNew CYPolytopeNew := List => Q -> (
    if not Q.cache#?"allFRVTs" then computeFRVTsNew Q;
    Q.cache#"vtriangulations"
    )

-- TODO: this can't always be right??  It knows nothing about the
-- order of rays, and which rays, we are using.
--findOneFRST = method()
-- REVIEW
findOneFRST CYPolytopeNew := Q -> (
    -- TODO: this is NOT correct if any rays interior to facets 
    last regularStarTriangulation polytope Q -- the 'last' removes the list of vertices
    )

--restrictTriangulation = method()
-- REVIEW
restrictTriangulation(ZZ, CYPolytopeNew, List) := List => (d, Q, tri) -> (
    -- given Q, we use its annotated faces and the given triangulation, to
    -- write down the triangulation of the dim d-faces of the
    -- corresponding reflexive polytope in the N lattice side.
    -- (as a list of lists of d+1 elements)
    F := annotatedFaces Q;
    dfaces := for x in F list if x#0 =!= d then continue else x#2;
    sort unique flatten for td in dfaces list (
        a := set td; -- these are the indices we want.
        atri := sort unique for t in tri list (
            b := sort toList(a * set t);
            if #b == d+1 then b else continue
            );
        atri
        )
    )

-- This one is messed up:
-- findOneFRVT = method() -- this might return a FRST?
-- findOneFRVT CYPolytopeNew := List => Q -> (
--     -- returns one FRVT (or maybe FRST).
--     A := transpose matrix rays Q;
--     topcomRegularFineTriangulation(A, Homogenize => false)
--     )


--normalizeByAutomorphisms = method()
-- REVIEW
normalizeByAutomorphisms(List, List) := (gPerms, T) -> (
    -- gPerms should be a list of permutations of 0..#rays-1, for a CYPolytoe Q.
    -- T should be a list of list of integer indices into the rays of Q.
    first sort for g in gPerms list (
        sort for t in T list sort g_t
        )
    )


-- TODO to get this running:
--  1. calabiYau needs to accept a CYPolytopeNew.
--  2. restrictTriangulation needs to work on (Q, tri).
--  3. rename `restrictTriangulation CalabiYauInToric`.   This gives more data, useful for intersection rings...
--  4. CalabiYauInToric needs: better way to get toricMoriConeCap
-- This function creates all the Batyrev CY's, not those coming from FRVTs
-- this function needs:
--   calabiYau(CYPolytopeNew, ...)
--   normalizeByAutomorphisms: doesn't use CYPolytope, so is fine as is.
--   restrictTriangulation
--partitionFRSTsByDFaceEquivalence = method(Options => {Automorphisms => true})
-- REVIEW
partitionFRSTsByDFaceEquivalence(ZZ, CYPolytopeNew) := HashTable => opts -> (d, Q) -> (
    Ts := findAllFRSTs Q;
    gPerms := if opts.Automorphisms then 
                 automorphismsAsPermutations Q
              else 
                 {splice{0..#rays Q - 1}}; -- only the identity permutation
    f := if d < dim Q then 
             (tri -> normalizeByAutomorphisms(gPerms, restrictTriangulation(d, Q, tri)))
         else 
             (tri -> normalizeByAutomorphisms(gPerms, tri));
    partition(f, Ts)
    )

-- TODO: working on this.  Use partitionFRSTsByDFaceEquivalence above to help here.
--makeCYs = method(Options => {Ring => null, PicardRing => null, NTFE => true, Automorphisms => true, Limit => infinity}) -- opts.Ring same as opts.PicardRing: ZZ[h11 variables].
--findAllCYs = method(Options => options makeCYs)
-- REVIEW
makeCYs CYPolytopeNew :=
findAllCYs CYPolytopeNew := List => opts -> Q -> (
    if opts#PicardRing =!= null and opts#Ring =!= null then error "can't set both PicardRing, Ring, they are synonyms!";
    optsRing := if opts#PicardRing =!= null then opts#PicardRing else opts#Ring;
    
    RZ := if optsRing === null then (
        a := getSymbol "a";
        h11 := hh^(1,1) Q;
        ZZ[a_1 .. a_h11]
        )
    else (
        optsRing
        );
    H := partitionFRSTsByDFaceEquivalence(dim Q - 2, Q);
    count := 0;
    Xs := for k in sort keys H list (
        -- TODO: this is perhaps a good place to compute toricMoriConeCap...
        X := calabiYau(Q, H#k#0, Ring => RZ, ID => count); -- take the first one
        count = count+1;
        X);
    Xs
    )

-- REMOVE
-- findAllFRVTsNew CYPolytopeNew := List => Q -> (
--   cQ := chirotope(transpose matrix rays Q, Homogenize => false);
--   "foo-topcomfoo.in" << toString cQ << endl << close;
--   ctris := for L in lines get ("!chiro2finetriangs <foo-topcomfoo.in") list (
--       matches := regex("\\{\\{[0-9,\\{\\}]*", L);
--       if matches === null or #matches != 1 then error "my logic is wrong";
--       value substring(matches_0, L)
--       );
--   ctris)

-- REMOVE
-- findAllFRVTsNew CYPolytope := List => Q -> (
--     alltris := topcomAllTriangulations(transpose matrix rays Q, ConnectedToRegular => false, Fine => true, Homogenize => false, RegularOnly => false);
--     -- now we need to choose the ones that are regular...
--     -- this seems to be a good way to do it.
--     select(alltris, t -> isProjective normalToricVariety(rays Q, t))
--     )

-- Old generateTriangulations via bistellar flips moved to ScratchCYPolytopeNews.m2

-- REVIEW
--computeBasics = method()
computeBasics CYPolytopeNew := Q -> (
    computeRaysAndDimensions Q;
    annotatedFaces Q; -- compute annotated faces
    computeGLSMNew Q;
    computeH11H21New Q;
    computeAutomorphismsNew Q;
    computeFRSTsNew Q; -- not FRVTs yet, that takes too long? TODO: which should be here?
    )

end--

restart
needsPackage "StringTorics"
CYPolytopeNew
topes = kreuzerSkarke 3;
A = matrix topes_40
P1 = convexHull A
P2 = polar P1
elapsedTime Q = cyPolytopeNew(P2, ID => 40); -- .26 seconds. now .03 sec (as it doesn't get faces or lattice points...)
elapsedTime netList annotatedFaces Q
vertices Q
transpose matrix vertices Q
polytope(Q, "M")
polar Q
latticePoints Q
dump Q
cyPolytopeNew oo
peek oo.cache
peek Q.cache
cyPolytopeNew topes_55
